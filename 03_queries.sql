-- Books by a given author
SELECT b.book_id, b.title, b.published_year, a.author_name
FROM books b
JOIN book_authors ba ON b.book_id=ba.book_id
JOIN authors a ON ba.author_id=a.author_id
WHERE a.author_name='J. K. Rowling';

-- Members with overdue books
SELECT m.member_id, m.full_name, m.email, b.title, br.borrow_date,
       br.due_date, CURRENT_DATE-br.due_date AS days_overdue
FROM members m
JOIN borrowings br ON m.member_id=br.member_id
JOIN books b ON br.book_id=b.book_id
WHERE br.return_date IS NULL AND br.due_date<CURRENT_DATE
ORDER BY br.due_date;

-- Top three most borrowed books
SELECT b.book_id, b.title, COUNT(br.borrowing_id) AS borrow_count
FROM books b JOIN borrowings br ON b.book_id=br.book_id
GROUP BY b.book_id,b.title
ORDER BY borrow_count DESC,b.title
LIMIT 3;

-- Members who have never borrowed anything
SELECT m.member_id,m.full_name,m.email
FROM members m LEFT JOIN borrowings br ON m.member_id=br.member_id
WHERE br.borrowing_id IS NULL;

-- CRUD examples
INSERT INTO members (full_name,email) VALUES ('Suman Paul','suman@example.com');
SELECT * FROM books ORDER BY book_id;
UPDATE members SET email='amit_new@example.com' WHERE member_id=1;
-- Delete only a member with no borrowing records; otherwise FK blocks deletion.
-- DELETE FROM members WHERE member_id=6;
