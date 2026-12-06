"""Delete reservations using the Phase 2 database schema."""

from flask import (
    Blueprint,
    redirect,
    render_template,
    request,
    url_for
)
from psycopg2 import errors

from db import get_db
from routes.manage import load_reservation, sync_room_status

delete_bp = Blueprint("delete", __name__)


PAYMENTS_ERROR = (
    "The database rejected this delete: the reservation still has "
    "payment records that reference it "
    "(FOREIGN KEY constraint fk_payment_reservation). "
    "Tick the box below to delete its payment records too."
)


# ---------------------------------------------------------------
# Helper functions
# ---------------------------------------------------------------

def load_payments(cursor, reservation_id):
    """Fetch every payment record linked to a reservation."""

    cursor.execute(
        """
        SELECT
            payment_id,
            amount,
            payment_date,
            method,
            status

        FROM payment

        WHERE reservation_id = %s

        ORDER BY payment_id
        """,
        (reservation_id,)
    )

    return cursor.fetchall()


def delete_payments(cursor, reservation_id):
    """Delete a reservation's payments and return how many were removed."""

    cursor.execute(
        """
        DELETE FROM payment
        WHERE reservation_id = %s
        """,
        (reservation_id,)
    )

    return cursor.rowcount


def delete_reservation_row(cursor, reservation_id):
    """Delete one reservation row."""

    # payment.reservation_id references this row with no ON DELETE
    # rule, so PostgreSQL rejects this statement while any payment
    # still points at the reservation.

    cursor.execute(
        """
        DELETE FROM reservation
        WHERE reservation_id = %s
        """,
        (reservation_id,)
    )


# ---------------------------------------------------------------
# Delete Reservation (DELETE)
# ---------------------------------------------------------------

@delete_bp.route(
    "/reservations/<int:reservation_id>/delete",
    methods=["GET", "POST"]
)
def delete_reservation(reservation_id):

    error = None

    if request.method == "POST":

        delete_payments_too = request.form.get("delete_payments") == "yes"

        try:

            # One transaction: get_db() commits at the end, or rolls
            # back every statement if any exception is raised.

            with get_db() as connection:

                with connection.cursor() as cursor:

                    # Step 1: load (and lock) the reservation.

                    reservation = load_reservation(
                        cursor, reservation_id, lock=True
                    )

                    if reservation is None:
                        return redirect(url_for("manage.manage"))

                    # Step 2: delete the child payment rows first,
                    # but only when the user asked for it.

                    payments_deleted = 0

                    if delete_payments_too:

                        payments_deleted = delete_payments(
                            cursor, reservation_id
                        )

                    # Step 3: DELETE the reservation. If payments are
                    # still linked, the foreign key rejects it here.

                    delete_reservation_row(cursor, reservation_id)

                    # Step 4: a checked-in guest's room is occupied,
                    # so free it now that the reservation is gone.

                    room_status = sync_room_status(
                        cursor,
                        reservation["room_id"],
                        reservation["status"],
                        "deleted"
                    )

            room_note = ""

            if room_status:
                room_note = (
                    f"Room {reservation['room_number']} "
                    f"is now {room_status}."
                )

            return redirect(
                url_for(
                    "manage.manage",
                    deleted=reservation_id,
                    payments=payments_deleted or None,
                    room_note=room_note or None
                )
            )

        except errors.ForeignKeyViolation as exc:

            # The database's FOREIGN KEY constraint rejected the
            # delete, and the whole transaction was rolled back.

            if exc.diag.constraint_name == "fk_payment_reservation":
                error = PAYMENTS_ERROR
            else:
                error = "The database rejected this delete."

    # GET, or POST with an error: show the confirmation page.

    with get_db() as connection:

        with connection.cursor() as cursor:

            reservation = load_reservation(cursor, reservation_id)

            payments = load_payments(cursor, reservation_id)

    if reservation is None:
        return redirect(url_for("manage.manage"))

    return render_template(
        "reservation_delete.html",
        reservation=reservation,
        payments=payments,
        error=error
    )
