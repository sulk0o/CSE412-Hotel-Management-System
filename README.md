# CSE412 Hotel Management System

A database-driven web application developed for
CSE 412 Database Management Project Phase 03.

The application uses Flask and PostgreSQL and
builds upon the hotel database developed in Phase 2.

## Technology Stack

- Python
- Flask
- PostgreSQL
- psycopg2
- HTML
- CSS
- Jinja2

## Current Features

- Hotel management dashboard
- Live database statistics
- Reservation records
- Search by guest name
- Search by room number
- Search by reservation ID
- Filter reservations by status
- Multi-table JOIN queries
- Create new reservations (INSERT)
- Update reservation status and guest count (UPDATE)
- Delete reservations and their payment records (DELETE)

## Insert / Update Feature

The Manage Reservations page lists every
reservation, newest first, with an Update
button on each row.

### New Reservation (INSERT)

Choose a guest, room, dates, number of guests,
and a status of pending or confirmed.
The reservation is saved in one transaction,
and it is rejected when:

- The room is under maintenance
- The number of guests is more than the room type's capacity
- The room already has an active (pending, confirmed,
  or checked-in) reservation for overlapping dates
- The check-out date is not after the check-in date.
  The app does not check this itself: the database's
  `chk_reservation_dates` CHECK constraint rejects the row.

### Update Reservation (UPDATE)

Change a reservation's status or number of guests.
The room's status is kept in sync with the guest's stay:

- Changing a reservation to checked-in marks the room as occupied
- Changing a reservation from checked-in to any other status
  marks the room as available
- Rooms under maintenance are never changed

### Code

- `routes/manage.py` — blueprint `manage_bp`
- `templates/manage.html` — reservation list
- `templates/reservation_new.html` — insert form
- `templates/reservation_edit.html` — update form

## Delete Feature

Each row on the Manage Reservations page has
a Delete button. It opens a confirmation page
that shows the reservation, the room's status,
and every payment record linked to the reservation.

### Delete Reservation (DELETE)

The delete runs in one transaction:

- A reservation with no payment records is deleted directly
- The `payment` table references `reservation` through the
  `fk_payment_reservation` FOREIGN KEY, which has no
  `ON DELETE` rule. The app does not block the delete itself:
  if payment records still exist, the database rejects the
  `DELETE` and the app shows the reason
- Ticking "Also delete the linked payment record(s)" deletes
  the payment rows first and then the reservation. If either
  statement fails, both are rolled back
- Deleting a checked-in reservation marks the room as available
- Rooms under maintenance are never changed

### Code

- `routes/delete.py` — blueprint `delete_bp`
- `templates/reservation_delete.html` — confirmation page

## Database Tables

- room_type
- guest
- staff
- room
- reservation
- payment
- maintenance_request

## Local Setup

### 1. Install Dependencies

```bash
python -m pip install -r requirements.txt
```

### 2. Set Up PostgreSQL

Create a database named `hotel_management`
or use the existing Phase 2 database.

For a new empty database, execute:

1. schema.sql
2. populate_data.sql

Do not rerun these scripts against a database
that already contains the sample data.

### 3. Configure Database Connection

For Windows PowerShell:

```powershell
$env:DB_NAME = "hotel_management"
$env:DB_USER = "postgres"
$env:DB_PASSWORD = [System.Net.NetworkCredential]::new('', (Read-Host 'PostgreSQL password' -AsSecureString)).Password
```

Use your own PostgreSQL database name,
username, and password.

The default host is localhost and
the default port is 5432.

Never commit database passwords to GitHub.

### 4. Run the Application

```bash
python app.py
```

Open the following URL in a web browser:

http://127.0.0.1:5000

Feature pages:

| Page | URL |
| --- | --- |
| Reservation Search | http://127.0.0.1:5000/reservations |
| Manage Reservations | http://127.0.0.1:5000/manage |
| New Reservation | http://127.0.0.1:5000/reservations/new |
| Update a Reservation | http://127.0.0.1:5000/reservations/31/edit (replace 31 with a reservation ID) |
| Delete a Reservation | http://127.0.0.1:5000/reservations/31/delete (replace 31 with a reservation ID) |

## Collaboration

Each team member should create a separate
Git branch for their feature.

Use db.py for database connections.

Add new Flask blueprints in the routes folder.

Create HTML templates in the templates folder
and extend base.html for consistent styling.

Use parameterized SQL queries.

Test all features before merging into main.

## Course Information

CSE 412 - Database Management

Arizona State University

Fall 2026

Project Phase 03
