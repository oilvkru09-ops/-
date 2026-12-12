CREATE OR REPLACE VIEW v_current_loans AS SELECT l.loan_id, r.first_name || ' ' || r.last_name AS reader_name, b.title, l.loan_date, l.due_date FROM loans l JOIN readers r ON r.reader_id=l.reader_id JOIN books b ON b.book_id=l.book_id WHERE l.return_date IS NULL;

SELECT * FROM v_current_loans ORDER BY loan_id;

CREATE OR REPLACE FUNCTION get_reader_loan_count(p_reader_id INTEGER) RETURNS INTEGER LANGUAGE SQL STABLE AS $$ SELECT COUNT(*)::INTEGER FROM loans WHERE reader_id=p_reader_id; $$;

SELECT reader_id, first_name, last_name, get_reader_loan_count(reader_id) AS loans_count FROM readers ORDER BY reader_id;
