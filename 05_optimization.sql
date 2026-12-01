-- Run BEFORE creating the index to record baseline:
EXPLAIN ANALYZE
SELECT borrowing_id,book_id,member_id,due_date
FROM borrowings
WHERE return_date IS NULL AND due_date<CURRENT_DATE;

-- Partial index for open loans:
CREATE INDEX idx_borrowings_overdue
ON borrowings (due_date)
WHERE return_date IS NULL;

ANALYZE borrowings;

-- Run AFTER creating the index:
EXPLAIN ANALYZE
SELECT borrowing_id,book_id,member_id,due_date
FROM borrowings
WHERE return_date IS NULL AND due_date<CURRENT_DATE;

-- Note: with a small sample PostgreSQL may still choose a sequential scan.
-- Compare actual plans/times; do not claim improvement unless measured.
