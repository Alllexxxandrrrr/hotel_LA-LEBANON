--1. ЗАПРОС: показать имя, фамилию гостя для каждой брони
SELECT booking_id, first_name, last_name FROM guests INNER JOIN bookings ON guests.guest_id  = bookings.guest_id;

--2. ЗАПРОС:вывести для каждой комнаты ее брони
--добавляем вторую бронь на комнату 101
INSERT INTO BOOKINGS (guest_id, room_id, check_in, check_out, status, total_price) 
VALUES (2, 1, '2026-11-01', '2026-11-05', 'confirmed', 24000.00);
--добавляем комнату которую никто никогда не бронировал
INSERT INTO ROOMS (room_type_id, room_number, floor, status) 
VALUES (1, '999', 9, 'available');
SELECT room_number, booking_id FROM rooms r LEFT JOIN bookings b ON r.room_id = b.room_id ORDER BY r.room_number, b.booking_id  ;
--удаляем данные которые добавляли
DELETE FROM bookings 
WHERE room_id = 1 AND check_in = '2026-11-01';
DELETE FROM rooms 
WHERE room_number = '999';

--3. ЗАПРОС:список сотрудников у которых вообще не было задач
SELECT s.staff_id, first_name, last_name, task_id FROM housekeeping h RIGHT JOIN staff s ON h.staff_id = s.staff_id WHERE task_id IS NULL;

--4. ЗАПРОС: вывести гостя, номер его брони и сумму платежа
SELECT first_name, last_name, b.booking_id, amount FROM guests g FULL JOIN bookings b ON g.guest_id = b.guest_id FULL JOIN payments p ON b.booking_id = p.booking_id;

--5. ЗАПРОС: вывести гостей, которые есть в системе но они ни разу ничего не бронировали
SELECT guest_id FROM guests EXCEPT SELECT guest_id FROM bookings;

--6. ЗАПРОС: вывести единым списком номера телефонов гостей и сотрудников
SELECT g.first_name, g.last_name, phone FROM guests g UNION SELECT first_name, last_name, phone FROM staff;

--7. ЗАПРОС: вывести имена сотрудников которые являлись гостями нашего отеля
SELECT first_name, last_name FROM staff INTERSECT SELECT first_name, last_name FROM guests g ;
