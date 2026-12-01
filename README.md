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

Insert, update, and delete features will be
integrated as team members complete their parts.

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
