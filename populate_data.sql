BEGIN;

INSERT INTO room_type (room_type_id, type_name, base_price, capacity, description) VALUES
(1, 'Standard', 99.00, 2, 'Queen bed, Wi-Fi and desk'),
(2, 'Deluxe', 149.00, 3, 'King bed, mini fridge and city view'),
(3, 'Suite', 249.00, 4, 'Separate living area and kitchenette'),
(4, 'Family', 189.00, 5, 'Two beds and extra space for families');

INSERT INTO guest (guest_id, name, email, phone) VALUES
(1, 'Maya Thompson', 'maya.thompson@example.com', '480-555-0101'),
(2, 'Noah Patel', 'noah.patel@example.com', '480-555-0102'),
(3, 'Olivia Chen', 'olivia.chen@example.com', '480-555-0103'),
(4, 'Liam Garcia', 'liam.garcia@example.com', '480-555-0104'),
(5, 'Ava Williams', 'ava.williams@example.com', '480-555-0105'),
(6, 'Ethan Brown', 'ethan.brown@example.com', '480-555-0106'),
(7, 'Sophia Nguyen', 'sophia.nguyen@example.com', '480-555-0107'),
(8, 'Lucas Martin', 'lucas.martin@example.com', '480-555-0108'),
(9, 'Isabella Davis', 'isabella.davis@example.com', '480-555-0109'),
(10, 'James Wilson', 'james.wilson@example.com', '480-555-0110'),
(11, 'Amelia Rivera', 'amelia.rivera@example.com', '480-555-0111'),
(12, 'Benjamin Lee', 'benjamin.lee@example.com', '480-555-0112'),
(13, 'Charlotte Anderson', 'charlotte.anderson@example.com', '480-555-0113'),
(14, 'Henry Kim', 'henry.kim@example.com', '480-555-0114'),
(15, 'Harper Johnson', 'harper.johnson@example.com', '480-555-0115'),
(16, 'Daniel Moore', 'daniel.moore@example.com', '480-555-0116'),
(17, 'Evelyn Rodriguez', 'evelyn.rodriguez@example.com', '480-555-0117'),
(18, 'Alexander Scott', 'alexander.scott@example.com', '480-555-0118'),
(19, 'Grace Park', 'grace.park@example.com', '480-555-0119'),
(20, 'Samuel Lewis', 'samuel.lewis@example.com', '480-555-0120');

INSERT INTO staff (staff_id, name, email, role) VALUES
(1, 'Jordan Miller', 'jordan.miller@example.com', 'admin'),
(2, 'Taylor Brooks', 'taylor.brooks@example.com', 'staff'),
(3, 'Morgan Reed', 'morgan.reed@example.com', 'staff'),
(4, 'Casey Flores', 'casey.flores@example.com', 'staff'),
(5, 'Riley Adams', 'riley.adams@example.com', 'admin'),
(6, 'Alex Turner', 'alex.turner@example.com', 'staff');

INSERT INTO room (room_id, room_number, floor, status, room_type_id) VALUES
(1, '101', 1, 'available', 1),
(2, '102', 1, 'occupied', 1),
(3, '103', 1, 'available', 1),
(4, '104', 1, 'maintenance', 1),
(5, '105', 1, 'available', 2),
(6, '106', 1, 'occupied', 2),
(7, '107', 1, 'available', 2),
(8, '108', 1, 'available', 4),
(9, '201', 2, 'available', 1),
(10, '202', 2, 'occupied', 2),
(11, '203', 2, 'available', 2),
(12, '204', 2, 'maintenance', 2),
(13, '205', 2, 'available', 3),
(14, '206', 2, 'occupied', 3),
(15, '207', 2, 'available', 4),
(16, '208', 2, 'available', 4),
(17, '301', 3, 'available', 1),
(18, '302', 3, 'occupied', 2),
(19, '303', 3, 'available', 3),
(20, '304', 3, 'available', 4);

INSERT INTO reservation
    (reservation_id, guest_id, room_id, check_in_date, check_out_date,
     num_guests, status, booked_at)
SELECT n,
       ((n - 1) % 20) + 1,
       CASE
           WHEN n BETWEEN 16 AND 20 THEN (ARRAY[2,6,10,14,18])[n-15]
           ELSE (ARRAY[1,3,5,7,8,9,11,13,15,16,17,19,20])[((n-1)%13)+1]
       END,
       CASE
           WHEN n <= 10 THEN DATE '2026-09-01' + (n * 3)
           WHEN n <= 15 THEN DATE '2026-10-01' + ((n - 11) * 4)
           WHEN n <= 20 THEN DATE '2026-11-05'
           WHEN n <= 25 THEN DATE '2026-11-15' + ((n - 21) * 3)
           ELSE DATE '2026-12-05' + ((n - 26) * 3)
       END AS check_in_date,
       CASE
           WHEN n <= 10 THEN DATE '2026-09-01' + (n * 3) + 2
           WHEN n <= 15 THEN DATE '2026-10-01' + ((n - 11) * 4) + 3
           WHEN n <= 20 THEN DATE '2026-11-09'
           WHEN n <= 25 THEN DATE '2026-11-15' + ((n - 21) * 3) + 2
           ELSE DATE '2026-12-05' + ((n - 26) * 3) + 3
       END AS check_out_date,
       CASE WHEN n BETWEEN 16 AND 20 THEN 2 ELSE 1 END AS num_guests,
       CASE
           WHEN n <= 10 THEN 'completed'
           WHEN n <= 15 THEN 'cancelled'
           WHEN n <= 20 THEN 'checked_in'
           WHEN n <= 25 THEN 'confirmed'
           ELSE 'pending'
       END AS status,
       TIMESTAMP '2026-08-01 09:00:00' + (n * INTERVAL '2 days') AS booked_at
FROM generate_series(1, 30) AS n;

INSERT INTO payment
    (payment_id, reservation_id, amount, payment_date, method, status)
SELECT n,
       n,
       CASE WHEN n <= 10 THEN 198.00
            WHEN n <= 15 THEN 99.00
            WHEN n <= 20 THEN 298.00
            ELSE 149.00 END,
       TIMESTAMP '2026-09-01 12:00:00' + (n * INTERVAL '2 days'),
       CASE WHEN n % 3 = 0 THEN 'debit_card'
            WHEN n % 3 = 1 THEN 'credit_card'
            ELSE 'cash' END,
       CASE WHEN n <= 10 THEN 'paid'
            WHEN n <= 15 THEN 'refunded'
            WHEN n <= 20 THEN 'paid'
            ELSE 'pending' END
FROM generate_series(1, 25) AS n;

INSERT INTO maintenance_request
    (request_id, room_id, staff_id, description, request_date,
     priority, status, completed_at) VALUES
(1, 4, 2, 'Air conditioner not cooling', '2026-11-02 10:00', 'high', 'in_progress', NULL),
(2, 12, 3, 'Bathroom plumbing leak', '2026-11-03 08:30', 'high', 'open', NULL),
(3, 1, 4, 'Replace bedside lamp', '2026-09-12 11:00', 'low', 'completed', '2026-09-12 15:30'),
(4, 5, 6, 'Television remote not working', '2026-10-04 09:15', 'low', 'completed', '2026-10-04 10:20'),
(5, 7, 2, 'Inspect noisy ceiling fan', '2026-11-01 13:00', 'medium', 'in_progress', NULL),
(6, 9, 3, 'Shower drain draining slowly', '2026-10-17 14:15', 'medium', 'completed', '2026-10-18 10:00'),
(7, 11, NULL, 'Inspect damaged closet door', '2026-11-06 16:00', 'medium', 'open', NULL),
(8, 13, 4, 'Replace worn door lock battery', '2026-10-23 08:00', 'high', 'completed', '2026-10-23 09:00'),
(9, 17, 6, 'Repair loose desk drawer', '2026-11-05 12:00', 'low', 'open', NULL),
(10, 20, 2, 'Test intermittent Wi-Fi connection', '2026-10-28 17:00', 'medium', 'completed', '2026-10-29 11:00');

SELECT setval(pg_get_serial_sequence('room_type', 'room_type_id'), 4, true);
SELECT setval(pg_get_serial_sequence('guest', 'guest_id'), 20, true);
SELECT setval(pg_get_serial_sequence('staff', 'staff_id'), 6, true);
SELECT setval(pg_get_serial_sequence('room', 'room_id'), 20, true);
SELECT setval(pg_get_serial_sequence('reservation', 'reservation_id'), 30, true);
SELECT setval(pg_get_serial_sequence('payment', 'payment_id'), 25, true);
SELECT setval(pg_get_serial_sequence('maintenance_request', 'request_id'), 10, true);

COMMIT;

SELECT 'room_type' AS table_name, COUNT(*) AS rows FROM room_type
UNION ALL SELECT 'guest', COUNT(*) FROM guest
UNION ALL SELECT 'staff', COUNT(*) FROM staff
UNION ALL SELECT 'room', COUNT(*) FROM room
UNION ALL SELECT 'reservation', COUNT(*) FROM reservation
UNION ALL SELECT 'payment', COUNT(*) FROM payment
UNION ALL SELECT 'maintenance_request', COUNT(*) FROM maintenance_request;

SELECT * FROM room_type ORDER BY room_type_id;
SELECT * FROM guest ORDER BY guest_id LIMIT 10;
SELECT * FROM room ORDER BY room_id LIMIT 10;
SELECT * FROM reservation ORDER BY reservation_id LIMIT 10;
SELECT * FROM payment ORDER BY payment_id LIMIT 10;
SELECT * FROM maintenance_request ORDER BY request_id;

SELECT r.reservation_id, g.name AS guest_name, rm.room_number,
       r.check_in_date, r.check_out_date, r.status
FROM reservation r
JOIN guest g ON g.guest_id = r.guest_id
JOIN room rm ON rm.room_id = r.room_id
ORDER BY r.reservation_id LIMIT 15;