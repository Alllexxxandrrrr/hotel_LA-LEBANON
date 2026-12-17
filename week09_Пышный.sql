-- 1. Удаляем роль, если она уже существует
DROP ROLE IF EXISTS hotel_receptionist;

-- 2. Создаём роль администратора ресепшена
CREATE ROLE hotel_receptionist;

-- 3. Даём право подключаться к базе данных
GRANT CONNECT ON DATABASE postgres TO hotel_receptionist;

-- 4. Даём право обращаться к объектам в схеме public
GRANT USAGE ON SCHEMA public TO hotel_receptionist;

-- 5. Разрешаем смотреть гостей, номера и услуги (справочники)
GRANT SELECT ON guests, rooms, services TO hotel_receptionist;

-- 6. Разрешаем вести бронирования (читать, добавлять, обновлять), но не удалять
GRANT SELECT, INSERT, UPDATE ON bookings TO hotel_receptionist;

-- 7. Разрешаем работать с задачами по отелю
GRANT SELECT, INSERT, UPDATE ON housekeeping TO hotel_receptionist;

-- 8. Отзываем права на изменение цен и услуг, а также удаление броней
REVOKE DELETE ON bookings FROM hotel_receptionist;
REVOKE INSERT, UPDATE, DELETE ON services FROM hotel_receptionist;

-- 9. ПРОВЕРКА РАБОТЫ РОЛИ:
SET ROLE hotel_receptionist;

-- Разрешённые действия: просмотр броней и обновление статуса брони
SELECT * FROM bookings LIMIT 3;
UPDATE bookings SET status = 'confirmed' WHERE booking_id = 1;

-- Запрещённые действия (при раскомментировании вернут ERROR: permission denied):
DELETE FROM bookings WHERE booking_id = 1;
UPDATE services SET price = 2500 WHERE service_id = 1;

-- Возвращаем исходные права
RESET ROLE;