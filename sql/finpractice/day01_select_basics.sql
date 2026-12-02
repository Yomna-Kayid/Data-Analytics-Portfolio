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
select distinct city
from dbo.customers
order by city asc

-- ------------------------------------------------------------
-- Q01-02 | Requester: Product Analytics | New
-- Business question: For the branch locator we need a display label per branch: the branch
-- name, then ' - ' (a dash with a space on each side), then the city, e.g. Cairo Downtown -
-- Cairo. Return branch_id and the label (call it label), ordered by branch_id.
-- Expected: Rows returned = 8 | Label for branch_id 4 = Dubai Marina - Dubai | Label in the
-- last row = Doha West Bay - Doha
-- ------------------------------------------------------------
select branch_name + ' - ' + city as label
from branches
order by branch_id;

-- ------------------------------------------------------------
-- Q01-03 | Requester: Finance | New
-- Business question: Treasury wants the yearly interest per loan: principal x interest_rate /
-- 100, rounded to 2 decimals and called yearly_interest. Return loan_id, principal,
-- interest_rate and yearly_interest, ordered by loan_id.
-- Check: does the row count match SELECT COUNT(*) FROM loans?
-- Expected: Rows returned = 140 | yearly_interest in the first row = 1456.72 | yearly_interest
-- in the last row = 54.75
-- ------------------------------------------------------------
select loan_id,
	principal,
	interest_rate,
	round(principal*interest_rate/100, 2) AS yearly_interest
from loans

-- ------------------------------------------------------------
-- Q01-04 | Requester: Risk | New
-- Business question: Which combinations of account type and account status exist in our book?
-- One row per combination, ordered by type and then status.
-- Expected: Number of combinations = 8 | account_type in the first row = Business | status in
-- the first row = Active
-- ------------------------------------------------------------
select distinct account_type, status
from accounts
order by account_type, status

-- ------------------------------------------------------------
-- Q01-05 | Requester: Merchant Operations | New
-- Business question: List the merchant categories we work with: one row per category,
-- alphabetical, no repeats.
-- Expected: Number of categories = 9 | First category alphabetically = Dining | Last category
-- alphabetically = Utilities
-- ------------------------------------------------------------
select distinct category
from merchants
order by category asc

-- ------------------------------------------------------------
-- Q01-06 | Requester: Compliance | New
-- Business question: For the KYC mailing we need each customer's name in capital letters under
-- the column name name_upper. Return customer_id, name_upper and city, ordered by customer_id.
-- Expected: Rows returned = 150 | name_upper for customer_id 25 = REEM KAMEL | city in the last
-- row = Abu Dhabi
-- ------------------------------------------------------------
select customer_id, upper(full_name) as name_upper, city
from customers
order by customer_id

-- ------------------------------------------------------------
-- Q01-07 | Requester: Treasury | New
-- Business question: Planning needs the monthly principal portion of every loan: principal
-- divided by term_months, rounded to 2 decimals, named monthly_principal. Return loan_id and
-- monthly_principal, ordered by loan_id.
-- Expected: Rows returned = 140 | monthly_principal of the 5th loan = 164.38 |
-- monthly_principal in the last row = 269.18
-- ------------------------------------------------------------
select loan_id,
	round(principal/term_months, 2) as monthly_principal
from loans
order by loan_id;

-- ------------------------------------------------------------
-- Q01-08 | Requester: Partnerships | New
-- Business question: In which countries are our merchants located? One row per country,
-- alphabetical, no repeats.
-- Expected: Number of countries = 5 | First country alphabetically = Egypt | Last country
-- alphabetically = USA
-- ------------------------------------------------------------
select distinct country
from merchants
order by country asc;

-- ------------------------------------------------------------
-- Q01-09 | Requester: Customer Support | New
-- Business question: Support agents want a one-line summary per account like Account 1001
-- (Checking): the word Account, a space, the account id, a space, then the account type in
-- brackets. Name it summary and order by account_id.
-- Expected: Rows returned = 196 | summary in the first row = Account 1001 (Savings) | summary
-- in the last row = Account 1196 (Savings)
-- ------------------------------------------------------------
select account_id,
concat('Account' , ' ', account_id , ' ' , '(' , account_type, ')') as summary
from accounts
order by account_id

-- ------------------------------------------------------------
-- Q01-10 | Requester: Branch Network | New
-- Business question: Give me the branch footprint: one row per country and city where we have a
-- branch, ordered by country and then city.
-- Expected: Rows returned = 8 | city in the first row = Alexandria | country in the last row =
-- UAE
-- ------------------------------------------------------------
select distinct country, city
from branches
order by country, city
