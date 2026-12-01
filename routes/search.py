"""Reservation search using the Phase 2 database schema."""

from flask import Blueprint, render_template, request
from db import get_db

search_bp = Blueprint("search", __name__)


STATUSES = (
    "pending",
    "confirmed",
    "cancelled",
    "checked_in",
    "completed"
)

@search_bp.get("/reservations")
def reservations():

    keyword = request.args.get("q", "").strip()
    status = request.args.get("status", "").strip()

    if status not in STATUSES:
        status = ""

    conditions = []
    params = []

    # Search by guest name, room number,
    # or exact reservation ID.

    if keyword:

        pattern = f"%{keyword}%"

        conditions.append(
            """
            (
                g.name ILIKE %s
                OR rm.room_number ILIKE %s
                OR CAST(r.reservation_id AS TEXT) = %s
            )
            """
        )

        params.extend([
            pattern,
            pattern,
            keyword
        ])

    # Filter by reservation status.

    if status:

        conditions.append("r.status = %s")
        params.append(status)

    # Join four database tables.

    sql = """
        SELECT
            r.reservation_id,
            g.name AS guest_name,
            rm.room_number,
            rt.type_name,
            r.check_in_date,
            r.check_out_date,
            r.num_guests,
            r.status

        FROM reservation AS r

        JOIN guest AS g
            ON r.guest_id = g.guest_id

        JOIN room AS rm
            ON r.room_id = rm.room_id

        JOIN room_type AS rt
            ON rm.room_type_id = rt.room_type_id
    """

    if conditions:

        sql += " WHERE " + " AND ".join(conditions)

    sql += " ORDER BY r.reservation_id"

    with get_db() as connection:

        with connection.cursor() as cursor:

            # Dashboard statistics.

            cursor.execute("""
                SELECT
                    (SELECT COUNT(*) FROM room)
                        AS rooms,

                    (SELECT COUNT(*) FROM guest)
                        AS guests,

                    (SELECT COUNT(*) FROM reservation)
                        AS reservations,

                    (SELECT COUNT(*) FROM maintenance_request)
                        AS maintenance
            """)

            counts = cursor.fetchone()

            # Execute reservation search.

            cursor.execute(sql, params)

            rows = cursor.fetchall()

    return render_template(
        "index.html",
        rows=rows,
        counts=counts,
        keyword=keyword,
        status=status,
        statuses=STATUSES
    )