/* ============================================================
Day 05 - INNER JOIN
Database : FinPractice (synthetic fintech database, SQL Server)
Topics   : Joining two tables, table aliases, JOIN combined with GROUP BY
Context  : Each ticket is written as a request from a business stakeholder.
Assumptions: "Completed" transactions are treated as successful payments;
string filters are case-insensitive (default SQL Server collation).
============================================================ */

USE FinPractice;
GO

-- ------------------------------------------------------------
-- Q05-01 | Requester: Customer Support | New
-- Business question: Give me every account with its owner: account_id, the owner's full_name
-- and the account_type, ordered by account_id.
-- Check: does the row count match SELECT COUNT(*) FROM accounts?
-- Expected: Rows returned = 196 | full_name in the first row = Hala Youssef | full_name in the
-- last row = Dina Badr
-- ------------------------------------------------------------
SELECT
    a.account_id,
    c.full_name,
    a.account_type
FROM accounts AS a
INNER JOIN customers AS c ON a.customer_id = c.customer_id
ORDER BY a.account_id ASC;

SELECT COUNT(*) AS account_count FROM accounts;
-- Validation: SELECT COUNT(*) FROM accounts = 196, matches the join row count (every account has a customer).

-- ------------------------------------------------------------
-- Q05-02 | Requester: Merchant Operations | New
-- Business question: How many transactions are linked to a merchant that exists in our merchant
-- directory? (Transactions such as deposits have no merchant and are not wanted here.)
-- Check: does it match SELECT COUNT(merchant_id) FROM transactions?
-- Expected: Transactions with a merchant = 1658
-- ------------------------------------------------------------
SELECT
    COUNT(t.txn_id) AS n
FROM transactions AS t
INNER JOIN merchants AS m ON t.merchant_id = m.merchant_id;

SELECT COUNT(merchant_id) AS merchant_txn_count FROM transactions;
-- Validation: SELECT COUNT(merchant_id) FROM transactions = 1658, matches the join result.

-- ------------------------------------------------------------
-- Q05-03 | Requester: Risk | New
-- Business question: Which city has the most Frozen accounts? Show city and number of Frozen
-- accounts, biggest first (ties alphabetical by city).
-- Expected: Rows returned = 8 | Top city = Riyadh | Its Frozen accounts = 5
-- ------------------------------------------------------------
SELECT
    c.city,
    COUNT(a.account_id) AS n
FROM customers AS c
INNER JOIN accounts AS a ON c.customer_id = a.customer_id
WHERE a.status = 'Frozen'
GROUP BY c.city
ORDER BY n DESC, c.city ASC;

-- ------------------------------------------------------------
-- Q05-04 | Requester: Regional Sales Lead | New
-- Business question: List the accounts of customers who live in Dubai: account_id, full_name,
-- balance. Highest balance first, ties by account_id.
-- Expected: Rows returned = 36 | account_id in the first row = 1057 | balance in the first row
-- = 58648.91
-- ------------------------------------------------------------
SELECT
    a.account_id,
    c.full_name,
    a.balance
FROM accounts AS a
INNER JOIN customers AS c ON a.customer_id = c.customer_id
WHERE c.city = 'Dubai'
ORDER BY a.balance DESC, a.account_id ASC;

-- ------------------------------------------------------------
-- Q05-05 | Requester: Head of Lending | New
-- Business question: How many loans have been taken by customers in the Premium segment, and
-- what is the largest principal among them?
-- Expected: Loans = 29 | Largest principal = 362087.41
-- ------------------------------------------------------------
SELECT
    COUNT(l.loan_id) AS n,
    MAX(l.principal) AS largest_principal
FROM loans AS l
INNER JOIN customers AS c ON l.customer_id = c.customer_id
WHERE c.segment = 'Premium';

-- ------------------------------------------------------------
-- Q05-06 | Requester: Travel Partnerships | New
-- Business question: For merchants in the Travel category, how many completed transactions did
-- they process and what was the total amount (2 decimals)?
-- Expected: Transactions = 132 | Total amount = 36183.39
-- ------------------------------------------------------------
SELECT
    COUNT(t.txn_id) AS transactions,
    CAST(ROUND(SUM(t.amount), 2) AS DECIMAL(12, 2)) AS total_amount
FROM transactions AS t
INNER JOIN merchants AS m ON t.merchant_id = m.merchant_id
WHERE m.category = 'Travel'
  AND t.status = 'Completed';

-- ------------------------------------------------------------
-- Q05-07 | Requester: Finance | New
-- Business question: Which merchant category earned the most from completed transactions? Show
-- category and total (2 decimals), biggest first.
-- Expected: Categories = 9 | Top category = Groceries | Its total = 63315.99
-- ------------------------------------------------------------
SELECT
    m.category,
    CAST(ROUND(SUM(t.amount), 2) AS DECIMAL(12, 2)) AS total
FROM merchants AS m
INNER JOIN transactions AS t ON m.merchant_id = t.merchant_id
WHERE t.status = 'Completed'
GROUP BY m.category
ORDER BY total DESC;

-- ------------------------------------------------------------
-- Q05-08 | Requester: Wealth Management | New
-- Business question: Who are our three richest account holders by single-account balance?
-- Return the owner's name and balance, highest first (ties by account_id).
-- Expected: Name in the first row = Ali Rashid | Name in the third row = Reem Farouk | Balance
-- in the first row = 59870.75
-- ------------------------------------------------------------
SELECT TOP 3
    c.full_name,
    a.balance
FROM customers AS c
INNER JOIN accounts AS a ON c.customer_id = a.customer_id
ORDER BY a.balance DESC, a.account_id ASC;

-- ------------------------------------------------------------
-- Q05-09 | Requester: Compliance | New
-- Business question: How many Approved loan applications came from customers living in Cairo,
-- and what is their total requested amount (2 decimals)?
-- Expected: Applications = 16 | Total requested = 643271.39
-- ------------------------------------------------------------
SELECT
    COUNT(la.app_id) AS applications,
    CAST(ROUND(SUM(la.requested_amount), 2) AS DECIMAL(12, 2)) AS total_requested
FROM loan_applications AS la
INNER JOIN customers AS c ON la.customer_id = c.customer_id
WHERE c.city = 'Cairo'
  AND la.decision = 'Approved';

-- ------------------------------------------------------------
-- Q05-10 | Requester: Retention | New
-- Business question: How many different customers have taken at least one loan?
-- Check: is your number smaller than SELECT COUNT(*) FROM loans?
-- Expected: Customers with a loan = 101
-- ------------------------------------------------------------
SELECT
    COUNT(DISTINCT c.customer_id) AS customers_with_loan
FROM customers AS c
INNER JOIN loans AS l ON c.customer_id = l.customer_id;

-- ------------------------------------------------------------
-- Q05-11 | Requester: Compliance | Review of Day 4
-- Business question: How many customers have no phone number on file, and which is the lowest
-- customer_id among them?
-- Expected: Customers without phone = 13 | Lowest customer_id = 16
-- ------------------------------------------------------------
SELECT
    customer_id
FROM customers
WHERE phone IS NULL
ORDER BY customer_id ASC;

-- ------------------------------------------------------------
-- Q05-12 | Requester: Customer Support | Review of Day 4
-- Business question: Give me one contact value per customer: the phone if there is one,
-- otherwise the email, otherwise none. Return customer_id and contact, ordered by customer_id.
-- Expected: Rows returned = 150 | contact for customer_id 3 = +974387364453 | contact in the
-- last row = +20588755444
-- ------------------------------------------------------------
SELECT
    customer_id,
    COALESCE(phone, email, 'none') AS contact
FROM customers
ORDER BY customer_id ASC;
-- Rows returned = 150 | contact for customer_id 3 = +974387364453 | contact in the last row = +20588755444

-- ------------------------------------------------------------
-- Q05-13 | Requester: Credit Risk | Review of Day 3
-- Business question: For each loan status show the number of loans and the average principal (2
-- decimals), ordered alphabetically by status. Give the average for the first status.
-- Expected: Rows returned = 3 | First status = Active | Its avg_principal = 26851.52
-- ------------------------------------------------------------
SELECT
    status,
    COUNT(loan_id) AS loans_numbers,
    CAST(ROUND(AVG(principal), 2) AS DECIMAL(12, 2)) AS avg_principal
FROM loans
GROUP BY status
ORDER BY status ASC;

-- ------------------------------------------------------------
-- Q05-14 | Requester: Risk | Review of Day 2
-- Business question: Which Closed or Frozen accounts still hold money (balance above 0)? Order
-- by account_id.
-- Expected: Rows returned = 21 | account_id in the first row = 1018
-- ------------------------------------------------------------
SELECT
    account_id
FROM accounts
WHERE status IN ('Frozen', 'Closed')
  AND balance > 0
ORDER BY account_id ASC;

-- ------------------------------------------------------------
-- Q05-15 | Requester: Lending Operations | Review of Day 4
-- Business question: What percentage of loan applications has no decision date yet? Round to 2
-- decimals.
-- Expected: Percentage (2 decimals) = 17.5
-- ------------------------------------------------------------
-- Note: Reference solution used (new concept at the time). To re-solve independently in the review.
SELECT
    CAST(ROUND(100.0 * (COUNT(*) - COUNT(decision_date)) / COUNT(*), 2) AS DECIMAL(5, 2)) AS pct_open
FROM loan_applications;
