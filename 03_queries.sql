-- 03_queries.sql
-- Ровно 10 аналитических запросов по предметной области «Библиотека».

-- 1. Найти пять выдач за выбранный период и отсортировать по дате.
SELECT loan_id, loan_date, due_date, status
FROM loans
WHERE loan_date BETWEEN DATE '2026-01-01' AND DATE '2026-06-30'
ORDER BY loan_date DESC
LIMIT 5;

-- 2. Найти уникальные названия книг по фрагменту названия в выбранных жанрах.
SELECT DISTINCT title, genre
FROM books
WHERE (title ILIKE '%анна%' OR title ILIKE '%война%')
  AND genre IN ('Роман', 'Исторический роман');

-- 3. Показать книги без описания и обозначить заполненность описания.
SELECT title, description,
       CASE WHEN description IS NULL THEN 'Описание отсутствует'
            ELSE 'Описание заполнено' END AS description_status
FROM books
WHERE description IS NULL OR description IS NOT NULL
ORDER BY title;

-- 4. Вывести выдачи с именами читателей, названиями книг и авторами (4 таблицы).
SELECT l.loan_id,
       r.first_name || ' ' || r.last_name AS reader_name,
       b.title AS book_title,
       a.first_name || ' ' || a.last_name AS author_name,
       l.loan_date, l.status
FROM loans l
INNER JOIN readers r ON r.reader_id = l.reader_id
INNER JOIN books b ON b.book_id = l.book_id
INNER JOIN book_authors ba ON ba.book_id = b.book_id
INNER JOIN authors a ON a.author_id = ba.author_id
ORDER BY l.loan_id
LIMIT 15;

-- 5. Найти читателей, которые ещё не брали книги.
SELECT r.reader_id, r.first_name, r.last_name, r.email
FROM readers r
LEFT JOIN loans l ON l.reader_id = r.reader_id
WHERE l.loan_id IS NULL;

-- 6. Для каждого читателя посчитать число выдач и среднюю длительность выдачи в днях.
SELECT r.reader_id,
       r.first_name || ' ' || r.last_name AS reader_name,
       COUNT(l.loan_id) AS loans_count,
       COALESCE(ROUND(AVG(COALESCE(l.return_date, CURRENT_DATE) - l.loan_date), 1), 0) AS avg_loan_days
FROM readers r
LEFT JOIN loans l ON l.reader_id = r.reader_id
GROUP BY r.reader_id, r.first_name, r.last_name
ORDER BY loans_count DESC, reader_name;

-- 7. Показать читателей, у которых две или более выдачи.
SELECT r.reader_id, r.first_name, r.last_name, COUNT(l.loan_id) AS loans_count
FROM readers r
JOIN loans l ON l.reader_id = r.reader_id
GROUP BY r.reader_id, r.first_name, r.last_name
HAVING COUNT(l.loan_id) >= 2
ORDER BY loans_count DESC;

-- 8. Найти книги, у которых количество экземпляров выше среднего по каталогу.
SELECT title, total_copies
FROM books
WHERE total_copies > (SELECT AVG(total_copies) FROM books)
ORDER BY total_copies DESC;

-- 9. С помощью CTE посчитать количество выдач по жанрам и вывести наиболее популярные.
WITH genre_loans AS (
    SELECT b.genre, COUNT(l.loan_id) AS loans_count
    FROM books b
    LEFT JOIN loans l ON l.book_id = b.book_id
    GROUP BY b.genre
)
SELECT genre, loans_count
FROM genre_loans
WHERE loans_count = (SELECT MAX(loans_count) FROM genre_loans)
   OR loans_count > 0
ORDER BY loans_count DESC, genre;

-- 10. Пронумеровать книги по количеству экземпляров внутри каждого жанра.
SELECT title, genre, total_copies,
       ROW_NUMBER() OVER (PARTITION BY genre ORDER BY total_copies DESC, title) AS copies_rank
FROM books
ORDER BY genre, copies_rank;
