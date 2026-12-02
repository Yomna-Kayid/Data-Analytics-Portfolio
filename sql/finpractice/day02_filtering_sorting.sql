/* ============================================================
Day 02 - Filtering and Sorting
Database : FinPractice (synthetic fintech database, SQL Server)
Topics   : WHERE, IN, BETWEEN, LIKE, ORDER BY, TOP, OFFSET...FETCH
Context  : Each ticket is written as a request from a business stakeholder.
Assumptions: "Completed" transactions are treated as successful payments;
             string filters are case-insensitive (default SQL Server collation).
============================================================ */

USE FinPractice;
GO

-- ------------------------------------------------------------
-- Q02-01 | Requester: Customer Support | New
-- Business question: A regional campaign targets customers who live in Cairo or Giza. List them
-- ordered by customer_id (lowest first).
-- Expected: Rows returned = 35 | customer_id in the first row = 1 | customer_id in the last row
-- = 141
-- ------------------------------------------------------------
select customer_id
from customers
where city = 'Cairo'
   or city = 'Giza'
order by customer_id asc

-- ------------------------------------------------------------
-- Q02-02 | Requester: Finance | New
-- Business question: For an audit sample I need mid-sized transactions (amount from 100 to 200,
-- both ends included) that did not fail. Highest amount first. The list must come out in the
-- same order every time, even when amounts tie.
-- Expected: Rows returned = 277 | txn_id in the first row = 50705 | txn_id in the last row =
-- 50408
-- ------------------------------------------------------------
select txn_id
from transactions
where amount between 100 and 200
	and status != 'Failed'
order by amount desc

-- ------------------------------------------------------------
-- Q02-03 | Requester: Fraud | New
-- Business question: Show me the 5 largest completed transactions (by amount). If two amounts
-- tie, the smaller txn_id comes first. Return txn_id and amount.
-- Expected: Rows returned = 5 | txn_id in the first row = 51385 | amount in the last row =
-- 4925.18
-- ------------------------------------------------------------
select top 5 txn_id, amount
from transactions
where status = 'Completed'
order by amount desc, txn_id asc

-- ------------------------------------------------------------
-- Q02-04 | Requester: Marketing | New
-- Business question: We want to greet customers whose full name starts with the letter A. How
-- many are there, and what is the first one by customer_id?
-- Expected: Rows returned = 15 | customer_id in the first row = 21
-- ------------------------------------------------------------
select customer_id, full_name
from customers
where full_name like 'A%'

-- ------------------------------------------------------------
-- Q02-05 | Requester: Compliance | New
-- Business question: The customer review screen shows 15 customers per page, ordered by
-- signup_date (oldest first) and then customer_id. Return page 3 (rows 31 to 45) with
-- customer_id and signup_date.
-- Expected: Rows returned = 15 | customer_id in the first row = 77 | customer_id in the last
-- row = 83
-- ------------------------------------------------------------
select customer_id, signup_date
from customers
order by signup_date ASC, customer_id
OFFSET 30 rows
FETCH NEXT 15 ROWS ONLY

-- ------------------------------------------------------------
-- Q02-06 | Requester: Risk | New
-- Business question: List accounts that are not Active and are of type Savings or Business.
-- Order by account_id.
-- Expected: Rows returned = 21 | account_id in the first row = 1008 | account_id in the last
-- row = 1189
-- ------------------------------------------------------------
select account_id
from accounts
where status <>'Active'
	and (
	account_type = 'Savings'
	or account_type = 'Business'
	)
order by account_id

-- ------------------------------------------------------------
-- Q02-07 | Requester: Operations | New
-- Business question: Digital channels review: completed Purchase or Transfer transactions made
-- on Mobile or Web with an amount above 2000. Highest amount first, ties by txn_id.
-- Expected: Rows returned = 89 | txn_id in the first row = 52401 | txn_id in the last row =
-- 51431
-- ------------------------------------------------------------
select txn_id
from transactions
where status = 'Completed'
		and (txn_type = 'Purchase'
		or txn_type = 'Transfer')
		and (channel = 'Mobile'
		or channel = 'web')
		and amount > 2000
 order by amount desc, txn_id

-- ------------------------------------------------------------
-- Q02-08 | Requester: Treasury | New
-- Business question: Which merchants operate in the UAE or KSA and are not in the Fuel
-- category? Alphabetical by merchant name.
-- Expected: Rows returned = 13 | merchant_name in the first row = Al Shifa Pharmacy |
-- merchant_name in the last row = WellLife Clinic
-- ------------------------------------------------------------
select merchant_id, merchant_name
from merchants
where (country = 'UAE'
	OR country = 'KSA')
	AND category <> 'Fuel'
 ORDER BY merchant_name ASC

-- ------------------------------------------------------------
-- Q02-09 | Requester: Collections | New
-- Business question: Loans that were issued with a term of 12 or 24 months, an interest rate
-- between 8 and 12 (both included) and are not yet Paid. Largest principal first, ties by
-- loan_id.
-- Expected: Rows returned = 11 | loan_id in the first row = 7129 | loan_id in the last row =
-- 7066
-- ------------------------------------------------------------
SELECT loan_id
from loans
where (term_months = 12
	or term_months = 24)
	and interest_rate between 8 and 12
	and status <> 'Paid'
 order by principal desc,loan_id

-- ------------------------------------------------------------
-- Q02-10 | Requester: Customer Support | New
-- Business question: Find customers whose full name ends with Hassan or Mansour and who do not
-- live in Cairo. Order by customer_id.
-- Expected: Rows returned = 12 | customer_id in the first row = 2 | customer_id in the last row
-- = 127
-- ------------------------------------------------------------
 select customer_id
 from customers
 where (full_name like '%Hassan'
	or full_name like '%Mansour')
 and city <> 'Cairo'
 order by customer_id

-- ------------------------------------------------------------
-- Q02-11 | Requester: Branch Network | Review of Day 1
-- Business question: Our field team plans visits by city. Which cities have a branch? One row
-- per city, alphabetical, no repeats.
-- Expected: Number of cities = 8 | Last city alphabetically = Riyadh
-- ------------------------------------------------------------
select distinct city
from branches
order by city asc

-- ------------------------------------------------------------
-- Q02-12 | Requester: Treasury | Review of Day 1
-- Business question: Treasury also wants the monthly interest per loan: principal x
-- interest_rate / 1200, rounded to 2 decimals as monthly_interest. Return loan_id and
-- monthly_interest, ordered by loan_id.
-- Expected: Rows returned = 140 | monthly_interest on the 3rd row = 11.48 | monthly_interest in
-- the last row = 4.56
-- ------------------------------------------------------------
select loan_id, cast(round(principal* interest_rate/1200, 2) AS DECIMAL(12,2)) as monthly_interest
from loans
order by loan_id

-- ------------------------------------------------------------
-- Q02-13 | Requester: Partnerships | Review of Day 1
-- Business question: For the merchant app we need a label per merchant: category, then ' / '
-- (slash with a space on each side), then the merchant name, e.g. Dining / Urban Bites. Return
-- merchant_id and label, ordered by merchant_id.
-- Expected: Rows returned = 30 | label for merchant_id 7 = Electronics / Circuit Point | label
-- in the last row = Entertainment / PlayZone
-- ------------------------------------------------------------
select merchant_id,
	concat(category , ' / ' , merchant_name) as label
	from merchants
	order by merchant_id

-- ------------------------------------------------------------
-- Q02-14 | Requester: Credit Risk | Review of Day 1
-- Business question: Which combinations of loan product and loan status exist? One row per
-- combination, ordered by product and then status.
-- Expected: Number of combinations = 12 | product in the first row = Auto | status in the last
-- row = Paid
-- ------------------------------------------------------------
select distinct product, status
from loans
order by product, status

-- ------------------------------------------------------------
-- Q02-15 | Requester: Compliance | Review of Day 1
-- Business question: For the mailing we need each customer's name in lower case as name_lower.
-- Return customer_id, name_lower and city, ordered by customer_id.
-- Expected: Rows returned = 150 | name_lower for customer_id 30 = youssef fawzy | city in the
-- last row = Abu Dhabi
-- ------------------------------------------------------------
select customer_id,
lower(full_name) as name_lower,
city
from customers
order by customer_id
