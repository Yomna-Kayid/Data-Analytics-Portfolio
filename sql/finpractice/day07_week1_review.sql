/* ============================================================
Day 07 - Week 1 Review (Mixed Tickets, Days 1-6)
Database : FinPractice (synthetic fintech database, SQL Server)
Topics   : Filtering, aggregation, NULL handling, INNER / LEFT joins, anti-joins, multi-table joins
Context  : Each ticket is written as a request from a business stakeholder.
Assumptions: "Completed" transactions are treated as successful payments;
             string filters are case-insensitive (default SQL Server collation).
============================================================ */

USE FinPractice;
GO

-- ------------------------------------------------------------
-- Q07-01 | Requester: Marketing | New
-- Business question: Which customer city brought in the most completed Deposit money? Show city
-- and total (2 decimals), biggest first.
-- Expected: Cities = 8 | Top city = Cairo | Its total = 153529.96
-- ------------------------------------------------------------
-- INNER JOIN instead of LEFT JOIN: filtering t in WHERE removes NULL rows anyway.
SELECT c.city,
       CAST(ROUND(SUM(t.amount), 2) AS DECIMAL(12, 2)) AS Total
FROM customers AS c
INNER JOIN accounts AS a
    ON c.customer_id = a.customer_id
INNER JOIN transactions AS t
    ON a.account_id = t.account_id
WHERE t.status = 'Completed'
  AND t.txn_type = 'Deposit'
GROUP BY c.city
ORDER BY Total DESC;

-- ------------------------------------------------------------
-- Q07-02 | Requester: Wealth Management | New
-- Business question: Our private-banking program is for customers whose accounts add up to more
-- than 60,000 in total balance. Which customers qualify? Show customer_id and their combined
-- balance (2 decimals), biggest first.
-- Expected: Qualifying customers = 6 | customer_id in the first row = 88 | Their combined
-- balance = 88133.49
-- ------------------------------------------------------------
SELECT c.customer_id,
       CAST(ROUND(SUM(a.balance), 2) AS DECIMAL(12, 2)) AS Total
FROM customers AS c
LEFT JOIN accounts AS a
    ON c.customer_id = a.customer_id
GROUP BY c.customer_id
HAVING SUM(a.balance) > 60000
ORDER BY Total DESC, c.customer_id;

-- ------------------------------------------------------------
-- Q07-03 | Requester: Fraud | New
-- Business question: Which channel has the most Failed transactions, and how many?
-- Expected: Channel = Mobile | Failures = 84
-- ------------------------------------------------------------
SELECT t.channel,
       COUNT(t.txn_id) AS Failures
FROM transactions AS t
WHERE t.status = 'Failed'
GROUP BY t.channel
ORDER BY Failures DESC, t.channel;

-- ------------------------------------------------------------
-- Q07-04 | Requester: Collections | New
-- Business question: What is the average principal of Defaulted loans per product (2 decimals)?
-- Alphabetical by product. I need the first product and its average.
-- Expected: Products = 4 | First product = Auto | Its average principal = 42205.86
-- ------------------------------------------------------------
SELECT l.product,
       CAST(ROUND(AVG(l.principal), 2) AS DECIMAL(12, 2)) AS [average principal]
FROM loans AS l
WHERE l.status = 'Defaulted'
GROUP BY l.product
ORDER BY l.product ASC;

-- ------------------------------------------------------------
-- Q07-05 | Requester: Compliance | New
-- Business question: How many customers who have no email on file hold at least one account?
-- Expected: Customers = 25
-- ------------------------------------------------------------
SELECT COUNT(DISTINCT c.customer_id) AS n
FROM customers AS c
INNER JOIN accounts AS a
    ON c.customer_id = a.customer_id
WHERE c.email IS NULL;

-- ------------------------------------------------------------
-- Q07-06 | Requester: Merchant Operations | New
-- Business question: Which Dining merchants processed at least 20 completed transactions? Show
-- name and count, busiest first (ties alphabetical).
-- Expected: Merchants = 4 | Busiest merchant = Shawarma Lane | Its transactions = 49
-- ------------------------------------------------------------
-- INNER JOIN instead of LEFT JOIN: filtering t.status in WHERE removes NULL rows anyway.
SELECT m.merchant_name,
       COUNT(t.txn_id) AS transactions
FROM merchants AS m
INNER JOIN transactions AS t
    ON m.merchant_id = t.merchant_id
WHERE m.category = 'Dining'
  AND t.status = 'Completed'
GROUP BY m.merchant_name
HAVING COUNT(t.txn_id) >= 20
ORDER BY transactions DESC;

-- ------------------------------------------------------------
-- Q07-07 | Requester: Risk | New
-- Business question: Which customer segment has the most Rejected loan applications, and how
-- many?
-- Expected: Segment = Retail | Rejected applications = 33
-- ------------------------------------------------------------
-- INNER JOIN instead of LEFT JOIN: filtering l.decision in WHERE removes NULL rows anyway.
SELECT c.segment,
       COUNT(l.app_id) AS [Rejected applications]
FROM customers AS c
INNER JOIN loan_applications AS l
    ON c.customer_id = l.customer_id
WHERE l.decision = 'Rejected'
GROUP BY c.segment
ORDER BY COUNT(l.app_id) DESC;

-- ------------------------------------------------------------
-- Q07-08 | Requester: Treasury | New
-- Business question: How much money sits in Frozen accounts per branch country (2 decimals)?
-- Biggest first. I need the top country and its total.
-- Expected: Top country = Qatar | Its total = 123221.38
-- ------------------------------------------------------------
-- INNER JOIN instead of LEFT JOIN: filtering a.status in WHERE removes NULL rows anyway.
SELECT b.country,
       CAST(ROUND(SUM(a.balance), 2) AS DECIMAL(12, 2)) AS total
FROM branches AS b
INNER JOIN customers AS c
    ON b.branch_id = c.branch_id
INNER JOIN accounts AS a
    ON c.customer_id = a.customer_id
WHERE a.status = 'Frozen'
GROUP BY b.country
ORDER BY total DESC;

-- ------------------------------------------------------------
-- Q07-09 | Requester: Retention | New
-- Business question: How many customers have never made a completed Deposit (including
-- customers with no accounts)?
-- Expected: Customers = 25
-- ------------------------------------------------------------
-- Uses NOT EXISTS (anti-join pattern, ahead of Day 8).
SELECT COUNT(c.customer_id) AS n
FROM customers AS c
WHERE NOT EXISTS (
    SELECT *
    FROM accounts AS a
    INNER JOIN transactions AS t
        ON a.account_id = t.account_id
    WHERE a.customer_id = c.customer_id
      AND t.status = 'Completed'
      AND t.txn_type = 'Deposit'
);

-- ------------------------------------------------------------
-- Q07-10 | Requester: Private Banking | New
-- Business question: How many Premium customers living in the Gulf cities (Dubai, Abu Dhabi,
-- Riyadh, Jeddah, Doha) hold a loan with a principal of at least 20,000?
-- Expected: Customers = 5
-- ------------------------------------------------------------
-- INNER JOIN instead of LEFT JOIN: filtering l.principal in WHERE removes NULL rows anyway.
SELECT COUNT(DISTINCT c.customer_id) AS n
FROM customers AS c
INNER JOIN loans AS l
    ON c.customer_id = l.customer_id
WHERE c.city IN ('Dubai', 'Abu Dhabi', 'Riyadh', 'Jeddah', 'Doha')
  AND c.segment = 'Premium'
  AND l.principal >= 20000;

-- ------------------------------------------------------------
-- Q07-11 | Requester: Operations | Review of Day 6
-- Business question: How many accounts have never had a Pending transaction?
-- Expected: Accounts = 90
-- ------------------------------------------------------------
SELECT COUNT(a.account_id) AS n
FROM accounts AS a
LEFT JOIN transactions AS t
    ON a.account_id = t.account_id
   AND t.status = 'Pending'
WHERE t.txn_id IS NULL;

-- ------------------------------------------------------------
-- Q07-12 | Requester: Wealth Management | Review of Day 5
-- Business question: For Savings accounts owned by customers living in Jeddah, how many
-- accounts are there and what is their total balance (2 decimals)?
-- Expected: Accounts = 11 | Total balance = 226132.44
-- ------------------------------------------------------------
SELECT COUNT(a.account_id) AS accounts,
       CAST(ROUND(SUM(a.balance), 2) AS DECIMAL(12, 2)) AS total
FROM accounts AS a
INNER JOIN customers AS c
    ON a.customer_id = c.customer_id
WHERE c.city = 'Jeddah'
  AND a.account_type = 'Savings';

-- ------------------------------------------------------------
-- Q07-13 | Requester: Finance | Review of Day 3
-- Business question: For each account status show the number of accounts and the total balance
-- (2 decimals), ordered alphabetically by status. Give the total balance for the first status.
-- Expected: Rows returned = 3 | First status = Active | Its total_balance = 2333676.77
-- ------------------------------------------------------------
SELECT status,
       COUNT(account_id) AS N,
       CAST(ROUND(SUM(balance), 2) AS DECIMAL(12, 2)) AS total
FROM accounts
GROUP BY status
ORDER BY status ASC;

-- ------------------------------------------------------------
-- Q07-14 | Requester: Data Governance | Review of Day 4
-- Business question: Which city has the most customers with no email on file? Show city and
-- number, biggest first (ties alphabetical).
-- Expected: Top city = Cairo | Customers without email = 6
-- ------------------------------------------------------------
SELECT city,
       COUNT(customer_id) AS n
FROM customers
WHERE email IS NULL
GROUP BY city
ORDER BY n DESC, city ASC;

-- ------------------------------------------------------------
-- Q07-15 | Requester: Marketing | Review of Day 2
-- Business question: Which customers have a name starting with M or N and are not in the Retail
-- segment? Order by customer_id.
-- Expected: Rows returned = 6 | customer_id in the first row = 12 | customer_id in the last row
-- = 132
-- ------------------------------------------------------------
SELECT customer_id,
       full_name
FROM customers
WHERE (full_name LIKE 'M%'
   OR full_name LIKE 'N%')
  AND segment <> 'Retail'
ORDER BY customer_id;
