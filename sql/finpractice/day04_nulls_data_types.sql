/* ============================================================
Day 04 - Data Types and NULL Handling
Database : FinPractice (synthetic fintech database, SQL Server)
Topics   : IS NULL, COALESCE, ISNULL, NULLIF, CAST, INFORMATION_SCHEMA
Context  : Each ticket is written as a request from a business stakeholder.
Assumptions: "Completed" transactions are treated as successful payments;
             string filters are case-insensitive (default SQL Server collation).
============================================================ */

USE FinPractice;
GO

-- ------------------------------------------------------------
-- Q04-01 | Requester: Marketing | New
-- Business question: Our email tool only works with addresses on file. How many customers have
-- no email address, and which is the lowest customer_id among them?
-- Expected: Customers without email = 26 | Lowest customer_id = 9
-- ------------------------------------------------------------
select customer_id
	from customers
where email is null
order by customer_id asc

-- ------------------------------------------------------------
-- Q04-02 | Requester: Data Governance | New
-- Business question: What percentage of customers has no phone number on file? Round to 2
-- decimals.
-- Check: does your number plus the percentage of customers WITH a phone add up to 100?
-- Expected: Percentage (2 decimals) = 8.67
-- ------------------------------------------------------------
-- Note: Reference solution used (new concept at the time). To re-solve independently in the review.
SELECT
	ROUND(100.0 * (COUNT(*) - COUNT(phone)) / COUNT(*), 2) AS pct_missing_phone
FROM dbo.customers;

-- ------------------------------------------------------------
-- Q04-03 | Requester: Customer Support | New
-- Business question: Support needs one contact value per customer: the email if there is one,
-- otherwise the phone, otherwise the text none. Return customer_id and the value as contact,
-- ordered by customer_id.
-- Expected: Rows returned = 150 | contact for the 3rd customer (customer_id 3) =
-- hassan.zaki3@mail.com | contact in the last row = dina.badr150@mail.com
-- ------------------------------------------------------------
select customer_id,
	Coalesce(email ,phone,'None') as contact
from customers
order by customer_id

-- ------------------------------------------------------------
-- Q04-04 | Requester: Risk | New
-- Business question: How many accounts were open on 30 June 2024? An account counts if it was
-- opened on or before that date and was not closed by then (never closed, or closed after that
-- date).
-- Expected: Accounts open on 2024-06-30 = 179
-- ------------------------------------------------------------
-- Note: Reference solution used (new concept at the time). To re-solve independently in the review.
SELECT COUNT(*) AS n
FROM dbo.accounts
WHERE opened_date <= '2024-06-30'
  AND ISNULL(closed_date, '9999-12-31') > '2024-06-30';

-- ------------------------------------------------------------
-- Q04-05 | Requester: Treasury | New
-- Business question: What is the average balance of accounts that actually hold money? Ignore
-- accounts with a zero balance. Round to 2 decimals.
-- Check: is your number higher than SELECT AVG(balance) FROM accounts?
-- Expected: Average balance (2 decimals) = 15863.42
-- ------------------------------------------------------------
select cast(round(avg(balance),2) as decimal (12,2)) as avg_balance
from accounts
where balance > 0
-- Validation: the result is higher than plain AVG(balance) = 13597.22, because zero balances are excluded by the WHERE clause.

-- ------------------------------------------------------------
-- Q04-06 | Requester: Fraud | New
-- Business question: How many transactions have no merchant attached, and how many different
-- transaction types does that group cover?
-- Expected: Transactions without merchant = 1342 | Different types = 4
-- ------------------------------------------------------------
select count(*) as n, count(distinct txn_type) as diff_type
from transactions
where merchant_id is null

-- ------------------------------------------------------------
-- Q04-07 | Requester: Compliance | New
-- Business question: We cannot reach some customers at all: no email and no phone. How many
-- such customers are there, and which is the lowest customer_id?
-- Expected: Unreachable customers = 4 | Lowest customer_id = 27
-- ------------------------------------------------------------
select count(*), min(customer_id)
from customers
where email is null
	and phone is null

-- Note: the reference solution lists the IDs instead (same result: 4 customers, lowest customer_id 27):
-- SELECT customer_id
-- FROM dbo.customers
-- WHERE email IS NULL AND phone IS NULL
-- ORDER BY customer_id;

-- ------------------------------------------------------------
-- Q04-08 | Requester: Collections | New
-- Business question: How many loan applications are still waiting for a decision date, and what
-- is their total requested amount (2 decimals)?
-- Expected: Applications = 35 | Total requested = 1567760.56
-- ------------------------------------------------------------
select count(app_id) as n,
	cast(round(sum(requested_amount),2) as decimal (12,2)) as Total_requested
from loan_applications
where decision_date is null

-- ------------------------------------------------------------
-- Q04-09 | Requester: Audit | New
-- Business question: From the database catalog, tell me: the data type of transactions.amount,
-- its numeric precision, and the declared maximum length of customers.full_name.
-- Expected: Data type of amount = decimal | Numeric precision of amount = 12 | Max length of
-- full_name = 60
-- ------------------------------------------------------------
-- Note: Reference solution used. I first found these values in SSMS (Object Explorer > column properties); the INFORMATION_SCHEMA query below is the reference approach.
SELECT
  (SELECT DATA_TYPE FROM INFORMATION_SCHEMA.COLUMNS
   WHERE TABLE_NAME = 'transactions' AND COLUMN_NAME = 'amount')            AS data_type,
  (SELECT NUMERIC_PRECISION FROM INFORMATION_SCHEMA.COLUMNS
   WHERE TABLE_NAME = 'transactions' AND COLUMN_NAME = 'amount')            AS precision,
  (SELECT CHARACTER_MAXIMUM_LENGTH FROM INFORMATION_SCHEMA.COLUMNS
   WHERE TABLE_NAME = 'customers' AND COLUMN_NAME = 'full_name')            AS max_len;

-- ------------------------------------------------------------
-- Q04-10 | Requester: Finance | New
-- Business question: For a rough whole-units report, add up completed Purchase amounts after
-- dropping the cents from each amount (convert each amount to a whole number first, then add).
-- Expected: Total in whole units = 419787
-- ------------------------------------------------------------
-- Note: Reference solution used (new concept at the time). To re-solve independently in the review.
select sum(cast(amount AS INT)) AS whole_units
FROM dbo.transactions
WHERE txn_type = 'Purchase' AND status = 'Completed';

-- ------------------------------------------------------------
-- Q04-11 | Requester: Regional Sales Lead | Review of Day 3
-- Business question: Account-type scorecard for Active accounts: per account type show the
-- number of accounts (n_accounts), total balance (total_balance) and average balance
-- (avg_balance, 2 decimals). Highest total first.
-- Check: does the sum of total_balance equal SELECT SUM(balance) FROM accounts WHERE status =
-- 'Active'?
-- Expected: Number of types = 3 | Top account type = Checking | Its total_balance = 973842.14 |
-- Its avg_balance = 14982.19
-- ------------------------------------------------------------
select distinct account_type,
	count(account_id) as n_accounts,
	sum(balance) as total_balance,
  cast(round(avg(balance),2) as decimal (12,2)) as avg_balance
from accounts
where status = 'Active'
group by account_type
order by  total_balance desc

-- ------------------------------------------------------------
-- Q04-12 | Requester: Operations | Review of Day 3
-- Business question: Which channels handled more than 500 completed transactions? Show channel
-- and count, biggest first.
-- Expected: Rows returned = 2 | Top channel = Mobile | Its transactions = 1134
-- ------------------------------------------------------------
select channel,
	count(txn_id) as n
from transactions
where status = 'Completed'
group by channel
having count(txn_id) > 500
order by n desc

-- ------------------------------------------------------------
-- Q04-13 | Requester: Collections | Review of Day 2
-- Business question: List loans that are Defaulted or Active, with a term between 24 and 48
-- months (both included) and a principal above 10,000. Largest principal first, ties by
-- loan_id.
-- Expected: Rows returned = 37 | loan_id in the first row = 7090 | loan_id in the last row =
-- 7021
-- ------------------------------------------------------------
select loan_id, principal,term_months, status
from loans
where( status = 'Defaulted'or status = 'Active')
	and term_months between 24 and 48
	and principal > 10000
ORDER BY principal desc, loan_id

-- ------------------------------------------------------------
-- Q04-14 | Requester: Finance | Review of Day 1
-- Business question: For completed transactions above 1,000, show txn_id and the net amount
-- after a 1.5% fee (amount x 0.985, 2 decimals) as net_amount, ordered by txn_id.
-- Expected: Rows returned = 626 | net_amount in the first row = 1053.92 | net_amount in the
-- last row = 1029.98
-- ------------------------------------------------------------
select txn_id,
	cast(round(amount * 0.985, 2) as decimal (12,2)) as net_amount
from transactions
where status = 'Completed'
	and amount > 1000
order by txn_id

-- ------------------------------------------------------------
-- Q04-15 | Requester: Head of Lending | Review of Day 3
-- Business question: One row for the lending dashboard: how many loans, how many different
-- borrowers, the largest principal and the average interest rate (2 decimals).
-- Expected: Loans = 140 | Borrowers = 101 | Largest principal = 365440.7 | Average rate = 9.54
-- ------------------------------------------------------------
select count(loan_id) loans,
	count(distinct customer_id) Borrowers,
	max(principal) as largest_principal,
	cast(round(avg(interest_rate),2) as decimal (12,2)) as Avg_rate
from loans
