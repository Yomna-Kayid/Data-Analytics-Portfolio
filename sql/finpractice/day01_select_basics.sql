/* ============================================================
Day 01 - SELECT Basics
Database : FinPractice (synthetic fintech database, SQL Server)
Topics   : SELECT, DISTINCT, aliases, computed columns, string concatenation
Context  : Each ticket is written as a request from a business stakeholder.
Assumptions: "Completed" transactions are treated as successful payments;
             string filters are case-insensitive (default SQL Server collation).
============================================================ */

USE FinPractice;
GO

-- ------------------------------------------------------------
-- Q01-01 | Requester: Marketing | New
-- Business question: We are localizing our email campaigns. Which cities do our customers live
-- in? One row per city, alphabetical, no repeats.
-- Check: does the row count match SELECT COUNT(DISTINCT city) FROM customers?
-- Expected: Number of distinct cities = 8 | Last city alphabetically = Riyadh
-- ------------------------------------------------------------
SELECT DISTINCT city
FROM customers
ORDER BY city ASC;

-- ------------------------------------------------------------
-- Q01-02 | Requester: Product Analytics | New
-- Business question: For the branch locator we need a display label per branch: the branch
-- name, then ' - ' (a dash with a space on each side), then the city, e.g. Cairo Downtown -
-- Cairo. Return branch_id and the label (call it label), ordered by branch_id.
-- Expected: Rows returned = 8 | Label for branch_id 4 = Dubai Marina - Dubai | Label in the
-- last row = Doha West Bay - Doha
-- ------------------------------------------------------------
SELECT branch_id,
       branch_name + ' - ' + city AS label
FROM branches
ORDER BY branch_id ASC;

-- ------------------------------------------------------------
-- Q01-03 | Requester: Finance | New
-- Business question: Treasury wants the yearly interest per loan: principal x interest_rate /
-- 100, rounded to 2 decimals and called yearly_interest. Return loan_id, principal,
-- interest_rate and yearly_interest, ordered by loan_id.
-- Check: does the row count match SELECT COUNT(*) FROM loans?
-- Expected: Rows returned = 140 | yearly_interest in the first row = 1456.72 | yearly_interest
-- in the last row = 54.75
-- ------------------------------------------------------------
SELECT loan_id,
       principal,
       interest_rate,
       ROUND(principal * interest_rate / 100, 2) AS yearly_interest
FROM loans
ORDER BY loan_id ASC;

-- ------------------------------------------------------------
-- Q01-04 | Requester: Risk | New
-- Business question: Which combinations of account type and account status exist in our book?
-- One row per combination, ordered by type and then status.
-- Expected: Number of combinations = 8 | account_type in the first row = Business | status in
-- the first row = Active
-- ------------------------------------------------------------
SELECT DISTINCT account_type,
                status
FROM accounts
ORDER BY account_type ASC,
         status ASC;

-- ------------------------------------------------------------
-- Q01-05 | Requester: Merchant Operations | New
-- Business question: List the merchant categories we work with: one row per category,
-- alphabetical, no repeats.
-- Expected: Number of categories = 9 | First category alphabetically = Dining | Last category
-- alphabetically = Utilities
-- ------------------------------------------------------------
SELECT DISTINCT category
FROM merchants
ORDER BY category ASC;

-- ------------------------------------------------------------
-- Q01-06 | Requester: Compliance | New
-- Business question: For the KYC mailing we need each customer's name in capital letters under
-- the column name name_upper. Return customer_id, name_upper and city, ordered by customer_id.
-- Expected: Rows returned = 150 | name_upper for customer_id 25 = REEM KAMEL | city in the last
-- row = Abu Dhabi
-- ------------------------------------------------------------
SELECT customer_id,
       UPPER(full_name) AS name_upper,
       city
FROM customers
ORDER BY customer_id ASC;

-- ------------------------------------------------------------
-- Q01-07 | Requester: Treasury | New
-- Business question: Planning needs the monthly principal portion of every loan: principal
-- divided by term_months, rounded to 2 decimals, named monthly_principal. Return loan_id and
-- monthly_principal, ordered by loan_id.
-- Expected: Rows returned = 140 | monthly_principal of the 5th loan = 164.38 |
-- monthly_principal in the last row = 269.18
-- ------------------------------------------------------------
SELECT loan_id,
       ROUND(principal / term_months, 2) AS monthly_principal
FROM loans
ORDER BY loan_id ASC;

-- ------------------------------------------------------------
-- Q01-08 | Requester: Partnerships | New
-- Business question: In which countries are our merchants located? One row per country,
-- alphabetical, no repeats.
-- Expected: Number of countries = 5 | First country alphabetically = Egypt | Last country
-- alphabetically = USA
-- ------------------------------------------------------------
SELECT DISTINCT country
FROM merchants
ORDER BY country ASC;

-- ------------------------------------------------------------
-- Q01-09 | Requester: Customer Support | New
-- Business question: Support agents want a one-line summary per account like Account 1001
-- (Checking): the word Account, a space, the account id, a space, then the account type in
-- brackets. Name it summary and order by account_id.
-- Expected: Rows returned = 196 | summary in the first row = Account 1001 (Savings) | summary
-- in the last row = Account 1196 (Savings)
-- ------------------------------------------------------------
SELECT account_id,
       CONCAT('Account ', account_id, ' (', account_type, ')') AS summary
FROM accounts
ORDER BY account_id ASC;

-- ------------------------------------------------------------
-- Q01-10 | Requester: Branch Network | New
-- Business question: Give me the branch footprint: one row per country and city where we have a
-- branch, ordered by country and then city.
-- Expected: Rows returned = 8 | city in the first row = Alexandria | country in the last row =
-- UAE
-- ------------------------------------------------------------
SELECT DISTINCT country,
                city
FROM branches
ORDER BY country ASC,
         city ASC;
