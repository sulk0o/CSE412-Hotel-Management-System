CREATE TABLE room_type (
    room_type_id SERIAL PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    base_price NUMERIC(10,2) NOT NULL CHECK (base_price >= 0),
    capacity INTEGER NOT NULL CHECK (capacity > 0),
    description VARCHAR(255)
);

CREATE TABLE guest (
    guest_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20)
);

CREATE TABLE staff (
    staff_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    role VARCHAR(20) NOT NULL
        CHECK (role IN ('staff', 'admin'))
);

CREATE TABLE room (
    room_id SERIAL PRIMARY KEY,
    room_number VARCHAR(10) NOT NULL UNIQUE,
    floor INTEGER NOT NULL CHECK (floor >= 0),
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('available', 'occupied', 'maintenance')),
    room_type_id INTEGER NOT NULL,

    CONSTRAINT fk_room_type
        FOREIGN KEY (room_type_id)
        REFERENCES room_type(room_type_id)
);

CREATE TABLE reservation (
    reservation_id SERIAL PRIMARY KEY,
    guest_id INTEGER NOT NULL,
    room_id INTEGER NOT NULL,
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    num_guests INTEGER NOT NULL CHECK (num_guests > 0),
    status VARCHAR(20) NOT NULL
        CHECK (
            status IN (
                'pending',
                'confirmed',
                'cancelled',
                'checked_in',
                'completed'
            )
        ),
    booked_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_reservation_guest
        FOREIGN KEY (guest_id)
        REFERENCES guest(guest_id),

    CONSTRAINT fk_reservation_room
        FOREIGN KEY (room_id)
        REFERENCES room(room_id),

    CONSTRAINT chk_reservation_dates
        CHECK (check_out_date > check_in_date)
);

CREATE TABLE payment (
    payment_id SERIAL PRIMARY KEY,
    reservation_id INTEGER NOT NULL,
    amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    payment_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    method VARCHAR(30) NOT NULL,
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('pending', 'paid', 'failed', 'refunded')),

    CONSTRAINT fk_payment_reservation
        FOREIGN KEY (reservation_id)
        REFERENCES reservation(reservation_id)
);

CREATE TABLE maintenance_request (
    request_id SERIAL PRIMARY KEY,
    room_id INTEGER NOT NULL,
    staff_id INTEGER,
    description VARCHAR(255) NOT NULL,
    request_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    priority VARCHAR(10) NOT NULL
        CHECK (priority IN ('low', 'medium', 'high')),
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('open', 'in_progress', 'completed')),
    completed_at TIMESTAMP,

    CONSTRAINT fk_maintenance_room
        FOREIGN KEY (room_id)
        REFERENCES room(room_id),

    CONSTRAINT fk_maintenance_staff
        FOREIGN KEY (staff_id)
        REFERENCES staff(staff_id)
        ON DELETE SET NULL,

    CONSTRAINT chk_completed_at
        CHECK (
            completed_at IS NULL
            OR completed_at >= request_date
        )
);

