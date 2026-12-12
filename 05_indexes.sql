-- 05_indexes.sql
-- Запускать в ОТДЕЛЬНОЙ тестовой базе после создания основной структуры.
-- Цель: сравнить планы до и после индекса на таблице из 10 000 строк.

DROP TABLE IF EXISTS loan_index_test;
CREATE TABLE loan_index_test (
    test_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reader_id INTEGER NOT NULL,
    book_id INTEGER NOT NULL,
    loan_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL
);

-- Генерация 10 000 строк; значения reader_id распределены по 500 читателям.
INSERT INTO loan_index_test (reader_id, book_id, loan_date, status)
SELECT (g % 500) + 1,
       (g % 100) + 1,
       DATE '2024-01-01' + (g % 1000),
       CASE WHEN g % 3 = 0 THEN 'возвращена' ELSE 'выдана' END
FROM generate_series(1, 10000) AS g;

ANALYZE loan_index_test;

-- ЭКСПЕРИМЕНТ ДО ИНДЕКСА: сохраните вывод EXPLAIN в evidence/plan_before.txt.
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM loan_index_test
WHERE reader_id = 237;

-- Создание дополнительного B-tree индекса.
CREATE INDEX idx_loan_index_test_reader_id
ON loan_index_test USING BTREE(reader_id);

ANALYZE loan_index_test;

-- ЭКСПЕРИМЕНТ ПОСЛЕ ИНДЕКСА: сохраните вывод EXPLAIN в evidence/plan_after.txt.
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM loan_index_test
WHERE reader_id = 237;

-- Для более надёжного сравнения повторите каждый EXPLAIN три раза
-- на неизменных данных и сравните медианы Execution Time.
-- PostgreSQL может выбрать Seq Scan, если считает его дешевле.
