/* ============================================================
Day 06 - OUTER JOINs and Multi-Table Joins
Database : FinPractice (synthetic fintech database, SQL Server)
Topics   : LEFT / FULL JOIN, anti-join (IS NULL), joining 3 and 4 tables
Context  : Each ticket is written as a request from a business stakeholder.
Assumptions: "Completed" transactions are treated as successful payments;
string filters are case-insensitive (default SQL Server collation).
============================================================ */
USE FinPractice;

GO
-- ------------------------------------------------------------
-- Q06-01 | Requester: Customer Support | New
-- Business question: Which customers have no account at all? Return customer_id and full_name,
-- ordered by customer_id.
-- Expected: Customers without account = 9 | Lowest customer_id = 39
-- ------------------------------------------------------------
SELECT
    c.customer_id,
    c.full_name
FROM
    customers AS c
    LEFT JOIN accounts AS a ON c.customer_id = a.customer_id
WHERE
    a.account_id IS NULL
ORDER BY
    c.customer_id
    -- ------------------------------------------------------------
    -- Q06-02 | Requester: Head of Lending | New
    -- Business question: Which customers have never taken a loan? Return customer_id and full_name,
    -- ordered by customer_id.
    -- Expected: Customers without loan = 49 | Lowest customer_id = 1
    -- ------------------------------------------------------------
SELECT
    c.customer_id,
    c.full_name
FROM
    customers AS c
    LEFT JOIN loans AS l ON c.customer_id = l.customer_id
WHERE
    l.loan_id IS NULL
ORDER BY
    c.customer_id
    -- ------------------------------------------------------------
    -- Q06-03 | Requester: Data Quality | New
    -- Business question: For a data-completeness check, list every customer with each of their
    -- accounts (customers without accounts must still appear once, with an empty account). How many
    -- rows does that list have?
    -- Check: is it at least SELECT COUNT(*) FROM customers?
    -- Expected: Rows returned = 205
    -- ------------------------------------------------------------
SELECT
    c.customer_id,
    a.account_id
FROM
    customers AS c
    LEFT JOIN accounts AS a ON c.customer_id = a.customer_id
    -- ------------------------------------------------------------
    -- Q06-04 | Requester: Regional Sales Lead | New
    -- Business question: How many completed transactions were made by customers who live in Doha?
    -- (Transactions belong to accounts, accounts belong to customers.)
    -- Expected: Transactions = 304
    -- ------------------------------------------------------------
SELECT
    COUNT(*) AS N
FROM
    transactions AS t
    LEFT JOIN accounts AS a ON t.account_id = a.account_id
    LEFT JOIN customers AS c ON a.customer_id = c.customer_id
WHERE
    t.status = 'Completed'
    AND c.city = 'Doha'
    -- ------------------------------------------------------------
    -- Q06-05 | Requester: Finance | New
    -- Business question: Which country (of the branch a customer belongs to) generated the most
    -- completed Purchase volume? Show country and total (2 decimals), biggest first.
    -- Expected: Countries = 4 | Top country = Egypt | Its total = 141336.77
    -- ------------------------------------------------------------
SELECT
    b.country,
    CAST(ROUND(SUM(t.amount), 2) AS DECIMAL(12, 2)) AS total
FROM
    branches AS b
    INNER JOIN customers AS c ON b.branch_id = c.branch_id
    INNER JOIN accounts AS a ON c.customer_id = a.customer_id
    INNER JOIN transactions AS t ON a.account_id = t.account_id
WHERE
    t.status = 'Completed'
    AND txn_type = 'Purchase'
GROUP BY
    b.country
ORDER BY
    total DESC
    -- ------------------------------------------------------------
    -- Q06-06 | Requester: Merchant Operations | New
    -- Business question: Which merchants have had no Pending transaction above 600? Return the
    -- merchant list ordered by merchant_id.
    -- Expected: Merchants = 18 | Lowest merchant_id = 1
    -- ------------------------------------------------------------
SELECT
    m.merchant_id,
    m.merchant_name
FROM
    merchants AS m
    LEFT JOIN transactions AS t ON m.merchant_id = t.merchant_id
    AND t.status = 'Pending'
    AND t.amount > 600
WHERE
    t.txn_id IS NULL
ORDER BY
    m.merchant_id
    -- ------------------------------------------------------------
    -- Q06-07 | Requester: Branch Network | New
    -- Business question: Which branch serves the fewest customers? Show every branch with its
    -- number of customers (branches without customers must show 0), fewest first, ties alphabetical
    -- by branch name.
    -- Expected: Branches = 8 | Branch with fewest customers = Alexandria Corniche | Its customers =
    -- 13
    -- ------------------------------------------------------------
SELECT
    b.branch_name,
    COUNT(c.customer_id) AS n
FROM
    branches AS b
    LEFT JOIN customers AS c ON b.branch_id = c.branch_id
GROUP BY
    b.branch_name
ORDER BY
    n ASC,
    b.branch_name
    -- ------------------------------------------------------------
    -- Q06-08 | Requester: Reconciliation | New
    -- Business question: Reconcile customers and loans: put them side by side so that customers
    -- without loans and loans without a known customer are both kept. How many rows come out?
    -- Expected: Rows returned = 189
    -- ------------------------------------------------------------
SELECT
    c.customer_id,
    l.loan_id
FROM
    customers AS c
    LEFT JOIN loans AS l ON c.customer_id = l.customer_id
    --or
SELECT
    c.customer_id,
    l.loan_id
FROM
    customers AS c
    FULL OUTER JOIN loans AS l ON c.customer_id = l.customer_id
    -- ------------------------------------------------------------
    -- Q06-09 | Requester: Risk | New
    -- Business question: How many customers submitted a loan application but have no loan on
    -- record?
    -- Expected: Customers = 43
    -- ------------------------------------------------------------
SELECT
    COUNT(DISTINCT la.customer_id) AS n
FROM
    loan_applications AS la
    LEFT JOIN loans AS l ON la.customer_id = l.customer_id
WHERE
    l.loan_id IS NULL
    -- ------------------------------------------------------------
    -- Q06-10 | Requester: Operations | New
    -- Business question: How many accounts have never had a Failed transaction?
    -- Expected: Accounts = 78
    -- ------------------------------------------------------------
SELECT
    COUNT(*) AS n
FROM
    accounts AS a
    LEFT JOIN transactions AS t ON a.account_id = t.account_id
    AND t.status = 'Failed'
WHERE
    t.txn_id IS NULL
    -- ------------------------------------------------------------
    -- Q06-11 | Requester: Head of Lending | Review of Day 5
    -- Business question: Give me every loan with its borrower: loan_id, full_name and product,
    -- ordered by loan_id.
    -- Check: is the row count smaller than or equal to SELECT COUNT(*) FROM loans?
    -- Expected: Rows returned = 140 | full_name in the first row = Ali Kamel | full_name in the
    -- last row = Khaled Aziz
    -- ------------------------------------------------------------
SELECT
    l.loan_id,
    c.full_name,
    l.product
FROM
    loans AS l
    INNER JOIN customers AS c ON l.customer_id = c.customer_id
ORDER BY
    l.loan_id
    -- ------------------------------------------------------------
    -- Q06-12 | Requester: Regional Sales Lead | Review of Day 5
    -- Business question: List the accounts of customers who live in Riyadh: account_id, full_name,
    -- balance. Highest balance first, ties by account_id.
    -- Expected: Rows returned = 25 | account_id in the first row = 1078 | balance in the first row
    -- = 41146.66
    -- ------------------------------------------------------------
SELECT
    a.account_id,
    c.full_name,
    a.balance
FROM
    accounts AS a
    INNER JOIN customers AS c ON a.customer_id = c.customer_id
WHERE
    c.city = 'Riyadh'
ORDER BY
    a.balance DESC,
    a.account_id
    -- ------------------------------------------------------------
    -- Q06-13 | Requester: Marketing | Review of Day 4
    -- Business question: How many customers have a phone number on file but no email?
    -- Expected: Customers = 22
    -- ------------------------------------------------------------
SELECT
    COUNT(customer_id) AS n
FROM
    customers
WHERE
    phone IS NOT NULL
    AND email IS NULL
    -- ------------------------------------------------------------
    -- Q06-14 | Requester: Merchant Operations | Review of Day 3
    -- Business question: Which merchant categories have more than 2 merchants? Show category and
    -- number of merchants, biggest first, ties alphabetical.
    -- Expected: Rows returned = 8 | Top category = Dining | Its merchants = 4
    -- ------------------------------------------------------------
SELECT
    category,
    COUNT(merchant_id) AS n
FROM
    merchants
GROUP BY
    category
HAVING
    COUNT(merchant_id) > 2
ORDER BY
    n DESC,
    category
    -- ------------------------------------------------------------
    -- Q06-15 | Requester: Finance | Review of Day 5
    -- Business question: Which merchant country received the most completed transaction money? Show
    -- country and total (2 decimals), biggest first.
    -- Expected: Countries = 5 | Top country = UAE | Its total = 136766.39
    -- ------------------------------------------------------------
SELECT
    m.country,
    CAST(ROUND(SUM(t.amount), 2) AS DECIMAL(12, 2)) AS Total
FROM
    merchants AS m
    INNER JOIN transactions AS t ON m.merchant_id = t.merchant_id
WHERE
    t.status = 'Completed'
GROUP BY
    m.country
ORDER BY
    Total DESC
