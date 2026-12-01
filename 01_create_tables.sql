-- =====================================================
-- LIBRARY MANAGEMENT SYSTEM
-- PostgreSQL - Complete SQL Script
-- =====================================================

-- 1. CREATE TABLES
-- =====================================================

CREATE TABLE books (
    book_id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    isbn VARCHAR(20) UNIQUE,
    published_year INT CHECK (published_year IS NULL OR published_year > 0),
    total_copies INT NOT NULL DEFAULT 1 CHECK (total_copies >= 0),
    available_copies INT NOT NULL DEFAULT 1 CHECK (available_copies >= 0),
    CHECK (available_copies <= total_copies)
);

CREATE TABLE authors (
    author_id SERIAL PRIMARY KEY,
    author_name VARCHAR(150) NOT NULL
);

CREATE TABLE book_authors (
    book_id INT NOT NULL REFERENCES books(book_id) ON DELETE CASCADE,
    author_id INT NOT NULL REFERENCES authors(author_id) ON DELETE CASCADE,
    PRIMARY KEY (book_id, author_id)
);

CREATE TABLE members (
    member_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    join_date DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE borrowings (
    borrowing_id SERIAL PRIMARY KEY,
    book_id INT NOT NULL REFERENCES books(book_id),
    member_id INT NOT NULL REFERENCES members(member_id),
    borrow_date DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date DATE NOT NULL,
    return_date DATE,
    CHECK (due_date >= borrow_date),
    CHECK (return_date IS NULL OR return_date >= borrow_date)
);


-- 2. INSERT SAMPLE DATA
-- =====================================================

INSERT INTO books (title, isbn, published_year, total_copies, available_copies) VALUES
('The Alchemist','ISBN001',1988,5,5),
('Harry Potter and the Sorcerer''s Stone','ISBN002',1997,4,4),
('Atomic Habits','ISBN003',2018,6,6),
('The Hobbit','ISBN004',1937,3,3),
('Clean Code','ISBN005',2008,2,2),
('Rich Dad Poor Dad','ISBN006',1997,5,5);

INSERT INTO authors (author_name) VALUES
('Paulo Coelho'),
('J. K. Rowling'),
('James Clear'),
('J. R. R. Tolkien'),
('Robert C. Martin'),
('Robert T. Kiyosaki'),
('Sharon Lechter');

INSERT INTO book_authors (book_id, author_id) VALUES
(1,1),(2,2),(3,3),(4,4),(5,5),(6,6),(6,7);

INSERT INTO members (full_name, email, join_date) VALUES
('Amit Kumar','amit@example.com',CURRENT_DATE-120),
('Priya Sharma','priya@example.com',CURRENT_DATE-90),
('Rahul Das','rahul@example.com',CURRENT_DATE-60),
('Sneha Roy','sneha@example.com',CURRENT_DATE-30),
('Arjun Sen','arjun@example.com',CURRENT_DATE-10),
('Neha Gupta','neha@example.com',CURRENT_DATE);

INSERT INTO borrowings (book_id, member_id, borrow_date, due_date, return_date) VALUES
(1,1,CURRENT_DATE-20,CURRENT_DATE-10,NULL),
(2,2,CURRENT_DATE-15,CURRENT_DATE-5,NULL),
(3,3,CURRENT_DATE-10,CURRENT_DATE+5,NULL),
(4,4,CURRENT_DATE-30,CURRENT_DATE-20,CURRENT_DATE-15),
(5,1,CURRENT_DATE-25,CURRENT_DATE-15,CURRENT_DATE-12),
(1,2,CURRENT_DATE-7,CURRENT_DATE+7,NULL),
(3,4,CURRENT_DATE-15,CURRENT_DATE-5,NULL),
(2,3,CURRENT_DATE-12,CURRENT_DATE-2,CURRENT_DATE-1);


-- 3. REQUIRED SQL QUERIES
-- =====================================================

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
FROM books b
JOIN borrowings br ON b.book_id=br.book_id
GROUP BY b.book_id,b.title
ORDER BY borrow_count DESC,b.title
LIMIT 3;


-- Members who have never borrowed anything
SELECT m.member_id,m.full_name,m.email
FROM members m
LEFT JOIN borrowings br ON m.member_id=br.member_id
WHERE br.borrowing_id IS NULL;


-- 4. CRUD EXAMPLES
-- =====================================================

-- INSERT
INSERT INTO members (full_name,email)
VALUES ('Suman Paul','suman@example.com');

-- READ
SELECT * FROM books ORDER BY book_id;

-- UPDATE
UPDATE members
SET email='amit_new@example.com'
WHERE member_id=1;

-- DELETE example (commented because member has borrowing records)
-- DELETE FROM members WHERE member_id=6;


-- 5. BORROW TRANSACTION
-- =====================================================

DO $$
DECLARE
    v_book_id INT := 1;
    v_member_id INT := 1;
    v_updated_rows INT;
BEGIN
    UPDATE books
    SET available_copies=available_copies-1
    WHERE book_id=v_book_id AND available_copies>0;

    GET DIAGNOSTICS v_updated_rows = ROW_COUNT;

    IF v_updated_rows=0 THEN
        RAISE EXCEPTION 'Book unavailable or book ID invalid';
    END IF;

    INSERT INTO borrowings (book_id,member_id,borrow_date,due_date)
    VALUES (v_book_id,v_member_id,CURRENT_DATE,CURRENT_DATE+14);
END $$;


-- 6. RETURN TRANSACTION
-- =====================================================

DO $$
DECLARE
    v_borrowing_id INT := 1;
    v_book_id INT;
BEGIN
    UPDATE borrowings
    SET return_date=CURRENT_DATE
    WHERE borrowing_id=v_borrowing_id AND return_date IS NULL
    RETURNING book_id INTO v_book_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Borrowing record invalid or already returned';
    END IF;

    UPDATE books
    SET available_copies=available_copies+1
    WHERE book_id=v_book_id;
END $$;


-- 7. OPTIMIZATION: BASELINE
-- =====================================================

EXPLAIN ANALYZE
SELECT borrowing_id,book_id,member_id,due_date
FROM borrowings
WHERE return_date IS NULL AND due_date<CURRENT_DATE;


-- 8. CREATE PARTIAL INDEX
-- =====================================================

CREATE INDEX idx_borrowings_overdue
ON borrowings (due_date)
WHERE return_date IS NULL;

ANALYZE borrowings;


-- 9. OPTIMIZATION: AFTER INDEX
-- =====================================================

EXPLAIN ANALYZE
SELECT borrowing_id,book_id,member_id,due_date
FROM borrowings
WHERE return_date IS NULL AND due_date<CURRENT_DATE;


-- =====================================================
-- END OF LIBRARY MANAGEMENT SYSTEM SQL SCRIPT
-- =====================================================

SELECT * FROM books;

SELECT * FROM authors;

SELECT * FROM members;

SELECT * FROM borrowings;
