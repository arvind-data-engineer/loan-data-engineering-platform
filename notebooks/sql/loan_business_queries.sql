Add practical SQL scenarios covering loan analysis...



-- =====================================================
-- LOAN DATA ENGINEERING PLATFORM
-- Real-world SQL Business Scenarios
-- Author: Arvind Chauhan
-- =====================================================

-- 1. Total loan amount by customer

SELECT
    customer_id,
    COUNT(loan_id) AS total_loans,
    SUM(loan_amount) AS total_loan_amount
FROM loans
GROUP BY customer_id
ORDER BY total_loan_amount DESC;


-- 2. Customers having multiple active loans

SELECT
    customer_id,
    COUNT(*) AS active_loan_count
FROM loans
WHERE loan_status = 'ACTIVE'
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- 3. Second highest loan amount

WITH LoanRank AS (
    SELECT
        loan_id,
        customer_id,
        loan_amount,
        DENSE_RANK() OVER (
            ORDER BY loan_amount DESC
        ) AS loan_rank
    FROM loans
)
SELECT *
FROM LoanRank
WHERE loan_rank = 2;


-- 4. Latest loan application status

WITH LatestStatus AS (
    SELECT
        loan_id,
        application_status,
        updated_at,
        ROW_NUMBER() OVER (
            PARTITION BY loan_id
            ORDER BY updated_at DESC
        ) AS rn
    FROM loan_status_history
)
SELECT
    loan_id,
    application_status,
    updated_at
FROM LatestStatus
WHERE rn = 1;


-- 5. Monthly loan disbursement

SELECT
    YEAR(disbursement_date) AS disbursement_year,
    MONTH(disbursement_date) AS disbursement_month,
    COUNT(loan_id) AS total_loans,
    SUM(loan_amount) AS total_disbursed
FROM loans
WHERE loan_status = 'DISBURSED'
GROUP BY
    YEAR(disbursement_date),
    MONTH(disbursement_date)
ORDER BY
    disbursement_year,
    disbursement_month;


-- 6. Customers with overdue payments

SELECT
    customer_id,
    COUNT(*) AS overdue_installments,
    SUM(amount_due - amount_paid) AS outstanding_amount
FROM payments
WHERE payment_status = 'OVERDUE'
GROUP BY customer_id
HAVING SUM(amount_due - amount_paid) > 0;


-- 7. Identify duplicate transactions

WITH DuplicateCheck AS (
    SELECT
        transaction_id,
        customer_id,
        transaction_amount,
        transaction_date,
        ROW_NUMBER() OVER (
            PARTITION BY transaction_id
            ORDER BY transaction_date DESC
        ) AS rn
    FROM transactions
)
SELECT *
FROM DuplicateCheck
WHERE rn > 1;


-- 8. Loan payment reconciliation

SELECT
    l.loan_id,
    l.customer_id,
    l.loan_amount,
    COALESCE(SUM(
        CASE
            WHEN p.payment_status = 'SUCCESS'
            THEN p.amount_paid
            ELSE 0
        END
    ), 0) AS total_paid,
    l.loan_amount - COALESCE(SUM(
        CASE
            WHEN p.payment_status = 'SUCCESS'
            THEN p.amount_paid
            ELSE 0
        END
    ), 0) AS outstanding_amount
FROM loans l
LEFT JOIN payments p
    ON l.loan_id = p.loan_id
GROUP BY
    l.loan_id,
    l.customer_id,
    l.loan_amount;


-- 9. Retrieve current SCD Type 2 customer records

SELECT
    customer_id,
    customer_name,
    city,
    effective_start_date,
    effective_end_date,
    is_current
FROM dim_customer
WHERE is_current = 1;


-- 10. Calculate loan approval rate

SELECT
    COUNT(*) AS total_applications,
    SUM(
        CASE
            WHEN application_status = 'APPROVED'
            THEN 1 ELSE 0
        END
    ) AS approved_applications,
    CAST(
        100.0 * SUM(
            CASE
                WHEN application_status = 'APPROVED'
                THEN 1 ELSE 0
            END
        ) / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS approval_percentage
FROM loan_applications;

