--Запрос 1: вывести услуги и их характеристик для тех услуг цена котрых меньше чем самый дешевый номер в отеле
SELECT name, price FROM services s 
WHERE s.price < ALL  (
SELECT base_price FROM room_types
);

--Запрос 2: вывести данные сотрудников у которых нету ни одной задачи
SELECT s.staff_id, first_name, last_name, role FROM staff s 
WHERE NOT EXISTS (
SELECT 1 FROM housekeeping h WHERE s.staff_id = h.staff_id 
)
ORDER BY s.staff_id;
--запрос 3: вывести всех гостей которые реально реализовали свои брони
SELECT guest_id, first_name, last_name, email FROM guests g 
WHERE EXISTS (
SELECT 1 
FROM bookings b WHERE g.guest_id = b.guest_id AND b.status IN ('checked_in','checked_out','confirmed')
);
--запрос 4: вывести всех горничных с их общим количеством задач, а также с количеством выполненных задач
WITH cleaning as(
SELECT * FROM staff WHERE role = 'Горничная'
),
tasks_done AS (
SELECT staff_id, count(*) AS done FROM housekeeping h WHERE h.status = 'Завершено' GROUP BY h.staff_id 
),
tasks as(
SELECT staff_id, count(*) AS quant FROM housekeeping h  GROUP BY h.staff_id
)
SELECT first_name, last_name,  quant, done FROM cleaning c left JOIN tasks t ON c.staff_id = t.staff_id left JOIN tasks_done ON c.staff_id = tasks_done.staff_id;

--запрос 5: вывести все брони у которых статус подтвержден и средняя стоимость выше среденей стоимости по бронированиям
WITH avg_p as(
SELECT avg(total_price) AS avg_price FROM bookings b WHERE b.status = 'confirmed'
)
SELECT booking_id, guest_id, total_price, (SELECT avg(total_price) FROM bookings b WHERE status = 'confirmed') AS avg_price FROM bookings WHERE (status = 'confirmed') AND (total_price > (select avg_price FROM avg_p));