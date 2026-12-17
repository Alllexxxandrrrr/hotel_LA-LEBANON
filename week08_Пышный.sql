-----
--процедура: указываем бронь которая закончилась и надо поставить на уборку комнату из этой брони
DROP PROCEDURE IF EXISTS proc_cleaningroom(INT, INT);
CREATE PROCEDURE proc_cleaningroom(p_booking_id int , p_staff_id int  DEFAULT null)
LANGUAGE plpgsql
AS $$
DECLARE v_room_id int;
BEGIN
	UPDATE bookings b
	SET status = 'checked_out'
	WHERE b.booking_id = p_booking_id
	RETURNING room_id INTO v_room_id;
	IF v_room_id IS NOT NULL THEN
	INSERT INTO housekeeping(room_id, staff_id, task_type,status, scheduled_at)
	VALUES (v_room_id, p_staff_id, 'Уборка', 'Ожидает', CURRENT_DATE);
    END IF;
END;
$$;

--проверка процедуры

BEGIN;
-- Состояние ДО процедуры
SELECT 'ДО' AS stage, booking_id, room_id, status
FROM bookings
WHERE booking_id = 2;

CALL proc_cleaningroom(2,1);

-- Состояние ПОСЛЕ процедуры
SELECT 'ПОСЛЕ' AS stage, booking_id, room_id, status
FROM bookings
WHERE booking_id = 2;
ROLLBACK;

-----
--Функия: подсчитывает сколько всего уборок было выполнено(или назначено) для номера
DROP function IF EXISTS func_countclean(int);
CREATE FUNCTION func_countclean(p_room_id int )
RETURNS int
LANGUAGE plpgsql
AS $$
DECLARE count_cleaning int;
BEGIN
	SELECT count(*)
	INTO count_cleaning 
	FROM housekeeping
	WHERE room_id = p_room_id
	AND task_type = 'Уборка';
	RETURN count_cleaning;
END;
$$;
--проверка функции
SELECT func_countclean(1);
-----

--триггер: если при изменении статуса задачи в housekeeping на 'завершено' мы одновременно не меняем completed_at, то автоматом подставляется текущая дата и время

--тригерная функция
DROP function IF EXISTS fn_change_comp_at();
CREATE FUNCTION fn_change_comp_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	IF NEW.status = 'Завершено' and NEW.completed_at IS NULL THEN
	new.completed_at := now();
	end if;
	RETURN new;
END;
$$;

--сам триггер
DROP TRIGGER if EXISTS change_comp_at ON housekeeping;
CREATE TRIGGER change_comp_at
before update OF status ON housekeeping
FOR EACH ROW
EXECUTE FUNCTION fn_change_comp_at();

--проверка триггера
BEGIN;
UPDATE housekeeping h 
SET status = 'Завершено'
WHERE task_id = 4;
SELECT * FROM housekeeping h WHERE task_id = 4;
ROLLBACK;

----

--индекс

DROP INDEX IF EXISTS idx_housekeeping_staff_status;

CREATE INDEX idx_housekeeping_staff_status
ON housekeeping (staff_id, status);
