-- Начинаем транзакцию для атомарного создания бронирования и занятия номера.
BEGIN;

-- Добавляем дополнительный проведённый платёж по существующему бронированию 1.
INSERT INTO payments (booking_id, amount, method, status, paid_at)
VALUES (1, 800.00, 'Карта', 'Проведен', CURRENT_TIMESTAMP);
select * from payments;

-- Обновляем телефон гостя с идентификатором 1 (Александр Иванов).
UPDATE guests
SET phone = '+79001234567'
WHERE guest_id = 1;
select * from guests;

-- Удаляем отменённые бронирования, только если по ним НЕТ платежей.
DELETE FROM bookings AS b
WHERE b.status = 'cancelled'
  AND NOT EXISTS (
      SELECT 1
      FROM payments AS p
      WHERE p.booking_id = b.booking_id
  );
select * from bookings;


-- Создаём бронирование для гостя 1 на свободный номер 1 (комната 101).
INSERT INTO bookings (guest_id, room_id, check_in, check_out, status, total_price)
VALUES (1, 1, DATE '2026-12-01', DATE '2026-12-03', 'confirmed', 6000.00);
select * from bookings;

-- Помечаем номер 1 занятым, только если он всё ещё доступен.
UPDATE rooms
SET status = 'occupied'
WHERE room_id = 1
  AND status = 'available';
select * from rooms;


-- Создаём представление с номерами комнат, типами и базовыми ценами.
CREATE VIEW mark_room_prices AS
SELECT
    r.room_number,
    rt.name AS room_type,
    rt.base_price
FROM rooms AS r
JOIN room_types AS rt
    ON rt.room_type_id = r.room_type_id;
select * from mark_room_prices;

-- Создаём представление с гостями, бронированиями и суммой проведённых платежей.
CREATE VIEW mark_booking_paid_totals AS
SELECT
    g.first_name,
    g.last_name,
    b.booking_id,
    COALESCE(
        SUM(CASE WHEN p.status = 'Проведен' THEN p.amount ELSE 0 END),
        0
    ) AS total_paid
FROM bookings AS b
JOIN guests AS g
    ON g.guest_id = b.guest_id
LEFT JOIN payments AS p
    ON p.booking_id = b.booking_id
GROUP BY g.guest_id, g.first_name, g.last_name, b.booking_id;
select * from mark_booking_paid_totals;

rollback;
