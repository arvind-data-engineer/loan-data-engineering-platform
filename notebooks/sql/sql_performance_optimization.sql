
-- =====================================================
-- SQL PERFORMANCE OPTIMIZATION
-- Loan Data Engineering Platform
-- =====================================================

-- 1. Analyze loan records by customer
SELECT
    customer_id,
    COUNT(*) AS loan_count,
    SUM(loan_amount) AS total_loan_amount
FROM loans
GROUP BY customer_id;


-- 2. Avoid SELECT * in production queries
SELECT
    loan_id,
    customer_id,
    loan_amount,
    loan_status
FROM loans
WHERE loan_status = 'ACTIVE';


-- 3. SARGable date filtering
-- Allows better use of an index on disbursement_date.
SELECT
    loan_id,
    customer_id,
    loan_amount,
    disbursement_date
FROM loans
WHERE disbursement_date >= '2026-01-01'
  AND disbursement_date <  '2027-01-01';


-- 4. Identify expensive duplicate groups
SELECT
    transaction_id,
    COUNT(*) AS duplicate_count
FROM transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;


-- 5. Create a supporting index
-- Run after checking existing indexes and workload.
CREATE NONCLUSTERED INDEX IX_Loans_Customer_Status
ON loans (customer_id, loan_status)
INCLUDE (loan_amount);


-- 6. Inspect the execution plan
-- Enable Actual Execution Plan in SQL Server Management Studio
-- before executing the query below.

SELECT
    customer_id,
    SUM(loan_amount) AS total_amount
FROM loans
WHERE loan_status = 'ACTIVE'
GROUP BY customer_id;


-- 7. Update statistics
UPDATE STATISTICS loans;
