-- 04_checks.sql
-- Демонстрация CRUD, ROLLBACK, COMMIT и проверки ограничений.

-- Состояние до тестовых операций.
SELECT * FROM readers WHERE email = 'test.reader@example.test';

-- INSERT, UPDATE и DELETE внутри транзакции. ROLLBACK отменит все изменения.
BEGIN;
INSERT INTO readers (first_name, last_name, email, phone)
VALUES ('Тест', 'Тестов', 'test.reader@example.test', NULL);

UPDATE readers
SET phone = '+7-700-000-00-00'
WHERE email = 'test.reader@example.test';

DELETE FROM readers
WHERE email = 'test.reader@example.test';

ROLLBACK;

-- Состояние после ROLLBACK: строка отсутствует.
SELECT * FROM readers WHERE email = 'test.reader@example.test';

-- Отдельная допустимая операция с COMMIT.
BEGIN;
UPDATE readers
SET is_active = TRUE
WHERE reader_id = 6;
COMMIT;

SELECT reader_id, first_name, last_name, is_active
FROM readers
WHERE reader_id = 6;

-- Ожидаемые ошибки. Запускать отдельно, раскомментировав по одной команде.
-- Проверка CHECK: отрицательное количество экземпляров запрещено.
-- INSERT INTO books (title, genre, total_copies) VALUES ('Ошибочная книга', 'Тест', -1);

-- Проверка FK: читателя с таким идентификатором нет.
-- INSERT INTO loans (reader_id, book_id, loan_date, due_date)
-- VALUES (99999, 1, CURRENT_DATE, CURRENT_DATE + 14);
