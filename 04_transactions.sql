-- Borrow a book safely (PostgreSQL DO block).
-- Change book/member IDs as needed.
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

-- Return a book safely: change borrowing ID as needed.
DO $$
DECLARE
    v_borrowing_id INT := 1;
    v_book_id INT;
    v_updated_rows INT;
BEGIN
    UPDATE borrowings
    SET return_date=CURRENT_DATE
    WHERE borrowing_id=v_borrowing_id AND return_date IS NULL
    RETURNING book_id INTO v_book_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Borrowing record invalid or already returned';
    END IF;

    UPDATE books SET available_copies=available_copies+1
    WHERE book_id=v_book_id;
END $$;
