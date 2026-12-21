/* ============================================================
Day 03 - Aggregation
Database : FinPractice (synthetic fintech database, SQL Server)
Topics   : COUNT / SUM / AVG / MIN / MAX, GROUP BY, HAVING
Context  : Each ticket is written as a request from a business stakeholder.
Assumptions: "Completed" transactions are treated as successful payments;
string filters are case-insensitive (default SQL Server collation).
============================================================ */

USE FinPractice;
GO

-- ------------------------------------------------------------
-- Q03-01 | Requester: Regional Sales Lead | New
-- Business question: I need a channel scorecard for the board deck: for each channel, using
-- completed transactions only, show how many transactions there were (txn_count), the total
-- amount (total_amount) and the average amount (avg_amount, 2 decimals). Best-performing
-- channel (highest total) on top. The BI tool reads your column names directly, so name them
-- cleanly.
-- Check: does the sum of total_amount equal SELECT SUM(amount) FROM transactions WHERE status =
-- 'Completed'?
-- Expected: Number of channels = 4 | Top channel = Mobile | Its total_amount = 773360.28 | Its
-- avg_amount = 681.98
-- ------------------------------------------------------------
SELECT
    channel,
    COUNT(txn_id) AS txn_count,
    SUM(amount) AS total_amount,
    CAST(ROUND(AVG(amount), 2) AS DECIMAL(12, 2)) AS avg_amount
FROM transactions
WHERE status = 'Completed'
GROUP BY channel
ORDER BY total_amount DESC;

-- ------------------------------------------------------------
-- Q03-02 | Requester: Product Analytics | New
-- Business question: For the transaction health dashboard I need one row with four numbers,
-- considering completed transactions only: how many transactions, how many different accounts
-- made them, the largest amount and the average amount (2 decimals).
-- Expected: Transactions = 2675 | Accounts = 196 | Largest amount = 4988.6 | Average amount =
-- 797.82
-- ------------------------------------------------------------
SELECT
    COUNT(txn_id) AS total_transactions,
    COUNT(DISTINCT account_id) AS total_accounts,
    MAX(amount) AS largest_amount,
    CAST(ROUND(AVG(amount), 2) AS DECIMAL(12, 2)) AS avg_amount
FROM transactions
WHERE status = 'Completed';

-- ------------------------------------------------------------
-- Q03-03 | Requester: Risk | New
-- Business question: Give me a concentration view of the account book: for every account type
-- and status combination show the number of accounts and the total balance (2 decimals), but
-- only for combinations with more than 10 accounts. Largest total balance first.
-- Expected: Rows returned = 5 | account_type in the first row = Checking | status in the first
-- row = Active | total_balance in the first row = 973842.14
-- ------------------------------------------------------------
SELECT
    account_type,
    status,
    COUNT(*) AS n_accounts,
    CAST(ROUND(SUM(balance), 2) AS DECIMAL(12, 2)) AS total_balance
FROM accounts
GROUP BY account_type, status
HAVING COUNT(*) > 10
ORDER BY total_balance DESC;

-- ------------------------------------------------------------
-- Q03-04 | Requester: Marketing | New
-- Business question: Which cities have a customer base large enough for a local event? List
-- cities with more than 16 customers, with the number of customers, biggest first (ties
-- alphabetical).
-- Expected: Number of cities = 5 | Top city = Dubai | Its customers = 31
-- ------------------------------------------------------------
SELECT
    city,
    COUNT(*) AS n_customers
FROM customers
GROUP BY city
HAVING COUNT(*) > 16
ORDER BY n_customers DESC, city ASC;

-- ------------------------------------------------------------
-- Q03-05 | Requester: Treasury | New
-- Business question: What is the average interest rate we charge per loan product (2 decimals)?
-- Highest average on top.
-- Expected: Number of products = 4 | Top product = Personal | Its average rate = 12.92
-- ------------------------------------------------------------
SELECT
    product,
    CAST(ROUND(AVG(interest_rate), 2) AS DECIMAL(12, 2)) AS average_rate
FROM loans
GROUP BY product
ORDER BY average_rate DESC;

-- ------------------------------------------------------------
-- Q03-06 | Requester: Collections | New
-- Business question: For defaulted loans only, show per product the number of loans and the
-- total principal at risk (2 decimals). Keep only products with at least 5 defaulted loans.
-- Largest exposure first.
-- Expected: Rows returned = 3 | Top product = Auto | Its exposure = 253235.14
-- ------------------------------------------------------------
SELECT
    product,
    COUNT(loan_id) AS n_loans,
    CAST(ROUND(SUM(principal), 2) AS DECIMAL(12, 2)) AS total_principal
FROM loans
WHERE status = 'Defaulted'
GROUP BY product
HAVING COUNT(loan_id) >= 5
ORDER BY total_principal DESC;

-- ------------------------------------------------------------
-- Q03-07 | Requester: Fraud | New
-- Business question: How many failed transactions did we have per transaction type? Most
-- failures first; ties alphabetical by type.
-- Expected: Rows returned = 5 | Top type = Purchase | Its failures = 88
-- ------------------------------------------------------------
SELECT
    txn_type,
    COUNT(txn_id) AS failed_txn
FROM transactions
WHERE status = 'Failed'
GROUP BY txn_type
ORDER BY failed_txn DESC, txn_type ASC;

-- ------------------------------------------------------------
-- Q03-08 | Requester: Operations | New
-- Business question: Merchant activity snapshot, based on completed Purchase transactions: the
-- smallest amount, the largest amount and how many different merchants were used. One row.
-- Expected: Smallest = 5.0 | Largest = 799.16 | Merchants used = 30
-- ------------------------------------------------------------
SELECT
    MIN(amount) AS smallest_amount,
    MAX(amount) AS largest_amount,
    COUNT(DISTINCT merchant_id) AS merchant_n
FROM transactions
WHERE status = 'Completed'
  AND txn_type = 'Purchase';

-- ------------------------------------------------------------
-- Q03-09 | Requester: Head of Lending | New
-- Business question: Application funnel: for each decision (Approved, Pending, Rejected) show
-- the number of applications and the average requested amount (2 decimals), ordered
-- alphabetically by decision.
-- Expected: Rows returned = 3 | avg_requested for Approved = 37209.13 | avg_requested for
-- Rejected = 35995.06
-- ------------------------------------------------------------
SELECT
    decision,
    COUNT(app_id) AS app_n,
    CAST(ROUND(AVG(requested_amount), 2) AS DECIMAL(12, 2)) AS avg_req_amount
FROM loan_applications
GROUP BY decision
ORDER BY decision ASC;

-- ------------------------------------------------------------
-- Q03-10 | Requester: Growth | New
-- Business question: In how many different cities do we have at least one Premium customer, and
-- what is the earliest signup date among Premium customers?
-- Expected: Cities = 7 | Earliest signup (YYYY-MM-DD) = 2021-01-20
-- ------------------------------------------------------------
SELECT
    COUNT(DISTINCT city) AS n_cities,
    MIN(signup_date) AS earliest_signup_date
FROM customers
WHERE segment = 'Premium';

-- ------------------------------------------------------------
-- Q03-11 | Requester: Finance | Review of Day 2
-- Business question: For a balance audit sample I need accounts holding between 5,000 and
-- 10,000 (both ends included) that are not Closed. Highest balance first, ties by account_id.
-- Expected: Rows returned = 32 | account_id in the first row = 1173 | account_id in the last
-- row = 1124
-- ------------------------------------------------------------
SELECT
    account_id,
    balance
FROM accounts
WHERE balance BETWEEN 5000 AND 10000
  AND status <> 'Closed'
ORDER BY balance DESC, account_id ASC;

-- ------------------------------------------------------------
-- Q03-12 | Requester: Fraud | Review of Day 2
-- Business question: Show me the 7 largest completed Deposit transactions. Ties: smaller txn_id
-- first. Give the txn_id of the first and the amount of the 7th.
-- Expected: txn_id in the first row = 51385 | amount in the 7th row = 4895.63
-- ------------------------------------------------------------
SELECT TOP 7
    txn_id,
    amount
FROM transactions
WHERE status = 'Completed'
  AND txn_type = 'Deposit'
ORDER BY amount DESC, txn_id ASC;

-- ------------------------------------------------------------
-- Q03-13 | Requester: Operations | Review of Day 1
-- Business question: Which combinations of transaction type and channel exist in our data? One
-- row per combination, ordered by type and then channel.
-- Expected: Number of combinations = 16 | channel in the first row = ATM | txn_type in the last
-- row = Withdrawal
-- ------------------------------------------------------------
SELECT DISTINCT
    txn_type,
    channel
FROM transactions
ORDER BY txn_type ASC, channel ASC;

-- ------------------------------------------------------------
-- Q03-14 | Requester: Treasury | Review of Day 2
-- Business question: Which merchants operate in Egypt or Qatar and are not in the Utilities or
-- Fuel categories? Alphabetical by merchant name.
-- Expected: Rows returned = 9 | merchant_name in the first row = Cairo Threads
-- ------------------------------------------------------------
SELECT
    merchant_name
FROM merchants
WHERE country IN ('Egypt', 'Qatar')
  AND category NOT IN ('Utilities', 'Fuel')
ORDER BY merchant_name ASC;

-- ------------------------------------------------------------
-- Q03-15 | Requester: Compliance | Review of Day 2
-- Business question: The account review screen shows 20 accounts per page ordered by
-- opened_date (oldest first) and then account_id. Return page 2 with account_id and
-- opened_date.
-- Expected: Rows returned = 20 | account_id in the first row = 1162 | account_id in the last
-- row = 1138
-- ------------------------------------------------------------
SELECT
    account_id,
    opened_date
FROM accounts
ORDER BY opened_date ASC, account_id ASC
OFFSET 20 ROWS
FETCH NEXT 20 ROWS ONLY;
