
--Запрос 1: добавляем новую услугу в таблицу services
INSERT INTO services (
name, price, description
)
VALUES (
'Трансфер на вертолете', 25000, 'Индивидуальный трансфер из аэропорта на крышу отеля'
);
SELECT * FROM services; 
--Запрос 2: увеличиваем цену услуг которые стоят не более 2000 на 15%
UPDATE services
SET price = price*1.15 WHERE price <= 2000;
SELECT * FROM services;
--Запрос 3: удаляем все отмененные брони 
DELETE FROM bookings 
WHERE status = 'cancelled' AND check_in < '2025-01-01';
SELECT * FROM bookings b;
--Запрос 4: делаем два запроса в одной транзакции. Сначала меняем статус брони, а потом добавляем комнату на уборку в housekeeping
BEGIN TRANSACTION;
UPDATE BOOKINGS
SET status = 'checked_out'
WHERE booking_id = 1;
SELECT * FROM bookings b; 

SAVEPOINT transfer1; 

INSERT INTO housekeeping (
room_id, task_type, status
)
VALUES (
(SELECT room_id FROM bookings b WHERE b.booking_id = 1), 'уборка', 'ожидает'
);
SELECT * FROM housekeeping h ;

COMMIT;
--запрос 5: создает и выводит представление в которое попали сгрупированные данные из разных таблиц со статусами брони подтверждено или заехали
DROP VIEW IF EXISTS active_guests_view;
CREATE VIEW active_guests_view AS (
SELECT first_name, last_name, phone, r.room_number, check_in, check_out, b.status FROM bookings b inner JOIN  guests g ON b.guest_id = g.guest_id inner JOIN rooms r ON b.room_id = r.room_id where b.status IN ('confirmed','checked_in')
);
SELECT * FROM active_guests_view;

--запрос 6: создает представление которое выводит номер комнаты, тип задачи, статус задачи, дату задачи а также данные сотрудника который выполняет задачу
DROP VIEW IF EXISTS cleaning_schedule_view;
CREATE VIEW cleaning_schedule_view AS (
SELECT r.room_number, t.task_type,  t.status, t.scheduled_at, s.first_name, s.last_name, s.ROLE FROM rooms r right JOIN housekeeping t ON r.room_id = t.room_id LEFT JOIN staff s ON t.staff_id = s.staff_id
);
SELECT * FROM cleaning_schedule_view;

