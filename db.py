"""Shared PostgreSQL connection helper for all application features."""

import os
from contextlib import contextmanager

import psycopg2
from psycopg2.extras import RealDictCursor

@contextmanager
def get_db():
    """Open, commit, roll back, and close a database connection."""

    connection = psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5432"),
        dbname=os.getenv("DB_NAME", "hotel_management"),
        user=os.getenv("DB_USER", "postgres"),
        password=os.getenv("DB_PASSWORD"),
        cursor_factory=RealDictCursor,
    )

    try:
        yield connection
        connection.commit()

    except Exception:
        connection.rollback()
        raise

    finally:
        connection.close()