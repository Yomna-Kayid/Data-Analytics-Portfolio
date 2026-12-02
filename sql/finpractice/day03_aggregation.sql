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
select channel,
	count(txn_id) as txn_count,
	sum(amount) as total_amount,
	cast(round(avg(amount), 2) AS DECIMAL(12,2)) as avg_amount
from transactions
where status = 'completed'
group by channel
order by sum(amount)  desc

-- ------------------------------------------------------------
-- Q03-02 | Requester: Product Analytics | New
-- Business question: For the transaction health dashboard I need one row with four numbers,
-- considering completed transactions only: how many transactions, how many different accounts
-- made them, the largest amount and the average amount (2 decimals).
-- Expected: Transactions = 2675 | Accounts = 196 | Largest amount = 4988.6 | Average amount =
-- 797.82
-- ------------------------------------------------------------
select count(txn_id) total_transactions,
	count(distinct account_id) total_accounts,
	max(amount) as largest_amount,
	cast(round(avg(amount), 2) as decimal(12,2)) as avg_amount
from transactions
where status = 'completed'

-- ------------------------------------------------------------
-- Q03-03 | Requester: Risk | New
-- Business question: Give me a concentration view of the account book: for every account type
-- and status combination show the number of accounts and the total balance (2 decimals), but
-- only for combinations with more than 10 accounts. Largest total balance first.
-- Expected: Rows returned = 5 | account_type in the first row = Checking | status in the first
-- row = Active | total_balance in the first row = 973842.14
-- ------------------------------------------------------------
select account_type, status,
count(*) as n_accounts,
	cast(round(sum(balance), 2)as decimal(12,2)) as total_balance
from accounts
group by account_type, status
having count(*) > 10
order by  total_balance  desc

-- ------------------------------------------------------------
-- Q03-04 | Requester: Marketing | New
-- Business question: Which cities have a customer base large enough for a local event? List
-- cities with more than 16 customers, with the number of customers, biggest first (ties
-- alphabetical).
-- Expected: Number of cities = 5 | Top city = Dubai | Its customers = 31
-- ------------------------------------------------------------
select count(*) n_customers,
	city
from customers
group by city
having count(*) > 16
order by n_customers desc, city asc

-- ------------------------------------------------------------
-- Q03-05 | Requester: Treasury | New
-- Business question: What is the average interest rate we charge per loan product (2 decimals)?
-- Highest average on top.
-- Expected: Number of products = 4 | Top product = Personal | Its average rate = 12.92
-- ------------------------------------------------------------
select round(avg(interest_rate), 2)as average_rate,
	product
from loans
group by product
order by average_rate desc

-- ------------------------------------------------------------
-- Q03-06 | Requester: Collections | New
-- Business question: For defaulted loans only, show per product the number of loans and the
-- total principal at risk (2 decimals). Keep only products with at least 5 defaulted loans.
-- Largest exposure first.
-- Expected: Rows returned = 3 | Top product = Auto | Its exposure = 253235.14
-- ------------------------------------------------------------
select product,
	count(loan_id) as n_loans,
	round(sum(principal),2) as total_principal
from loans
where status = 'Defaulted'
group by product
having count(loan_id) >= 5
order by total_principal desc

-- ------------------------------------------------------------
-- Q03-07 | Requester: Fraud | New
-- Business question: How many failed transactions did we have per transaction type? Most
-- failures first; ties alphabetical by type.
-- Expected: Rows returned = 5 | Top type = Purchase | Its failures = 88
-- ------------------------------------------------------------
select distinct txn_type,
	count(txn_id) as failed_txn
from transactions
where status = 'Failed'
group by txn_type
order by  failed_txn desc, txn_type asc

-- ------------------------------------------------------------
-- Q03-08 | Requester: Operations | New
-- Business question: Merchant activity snapshot, based on completed Purchase transactions: the
-- smallest amount, the largest amount and how many different merchants were used. One row.
-- Expected: Smallest = 5.0 | Largest = 799.16 | Merchants used = 30
-- ------------------------------------------------------------
select
	min(amount) smallest_amount,
	max(amount) largest_amount,
	COUNT(DISTINCT merchant_id) as merchant_n
from transactions
where status = 'completed'
	and txn_type = 'Purchase'

-- ------------------------------------------------------------
-- Q03-09 | Requester: Head of Lending | New
-- Business question: Application funnel: for each decision (Approved, Pending, Rejected) show
-- the number of applications and the average requested amount (2 decimals), ordered
-- alphabetically by decision.
-- Expected: Rows returned = 3 | avg_requested for Approved = 37209.13 | avg_requested for
-- Rejected = 35995.06
-- ------------------------------------------------------------
select decision,
	count(app_id) as app_n,
	round(avg(requested_amount), 2) as avg_req_amount
from loan_applications
group by decision
order by decision asc

-- ------------------------------------------------------------
-- Q03-10 | Requester: Growth | New
-- Business question: In how many different cities do we have at least one Premium customer, and
-- what is the earliest signup date among Premium customers?
-- Expected: Cities = 7 | Earliest signup (YYYY-MM-DD) = 2021-01-20
-- ------------------------------------------------------------
select count(distinct city) as city,
		min(signup_date)
from customers
where segment = 'Premium'

-- ------------------------------------------------------------
-- Q03-11 | Requester: Finance | Review of Day 2
-- Business question: For a balance audit sample I need accounts holding between 5,000 and
-- 10,000 (both ends included) that are not Closed. Highest balance first, ties by account_id.
-- Expected: Rows returned = 32 | account_id in the first row = 1173 | account_id in the last
-- row = 1124
-- ------------------------------------------------------------
select account_id,
	balance
from accounts
where balance between 5000 and 10000
order by balance desc

-- ------------------------------------------------------------
-- Q03-12 | Requester: Fraud | Review of Day 2
-- Business question: Show me the 7 largest completed Deposit transactions. Ties: smaller txn_id
-- first. Give the txn_id of the first and the amount of the 7th.
-- Expected: txn_id in the first row = 51385 | amount in the 7th row = 4895.63
-- ------------------------------------------------------------
select top 7 txn_id,
	amount
from transactions
where status = 'completed'
	and txn_type = 'Deposit'
order by amount desc, txn_id asc

-- ------------------------------------------------------------
-- Q03-13 | Requester: Operations | Review of Day 1
-- Business question: Which combinations of transaction type and channel exist in our data? One
-- row per combination, ordered by type and then channel.
-- Expected: Number of combinations = 16 | channel in the first row = ATM | txn_type in the last
-- row = Withdrawal
-- ------------------------------------------------------------
select  distinct txn_type,channel
	from transactions
order by txn_type asc, channel

-- ------------------------------------------------------------
-- Q03-14 | Requester: Treasury | Review of Day 2
-- Business question: Which merchants operate in Egypt or Qatar and are not in the Utilities or
-- Fuel categories? Alphabetical by merchant name.
-- Expected: Rows returned = 9 | merchant_name in the first row = Cairo Threads
-- ------------------------------------------------------------
select merchant_name
from merchants
where country in ('Egypt', 'Qatar')
	and category not in ('Utilities', 'Fuel')
order by merchant_name asc

-- ------------------------------------------------------------
-- Q03-15 | Requester: Compliance | Review of Day 2
-- Business question: The account review screen shows 20 accounts per page ordered by
-- opened_date (oldest first) and then account_id. Return page 2 with account_id and
-- opened_date.
-- Expected: Rows returned = 20 | account_id in the first row = 1162 | account_id in the last
-- row = 1138
-- ------------------------------------------------------------
select
account_id, opened_date
from accounts
ORDER BY opened_date asc, customer_id
OFFSET 20 ROWS
FETCH NEXT 20 ROWS ONLY;
