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
select a.account_id, c.full_name, a.account_type
from accounts as a
 inner join customers as c
 on a.customer_id = c.customer_id
 order by a.account_id;

 select count(*) from accounts
-- Validation: SELECT COUNT(*) FROM accounts = 196, matches the join row count (every account has a customer).

-- ------------------------------------------------------------
-- Q05-02 | Requester: Merchant Operations | New
-- Business question: How many transactions are linked to a merchant that exists in our merchant
-- directory? (Transactions such as deposits have no merchant and are not wanted here.)
-- Check: does it match SELECT COUNT(merchant_id) FROM transactions?
-- Expected: Transactions with a merchant = 1658
-- ------------------------------------------------------------
 select
  count(t.txn_id) as n
from transactions as t
inner join merchants as m
on t.merchant_id = m.merchant_id
where t.merchant_id is not null;
SELECT COUNT(merchant_id) FROM transactions
-- Validation: SELECT COUNT(merchant_id) FROM transactions = 1658, matches the join result.

-- ------------------------------------------------------------
-- Q05-03 | Requester: Risk | New
-- Business question: Which city has the most Frozen accounts? Show city and number of Frozen
-- accounts, biggest first (ties alphabetical by city).
-- Expected: Rows returned = 8 | Top city = Riyadh | Its Frozen accounts = 5
-- ------------------------------------------------------------
select c.city,
	count(a.account_id) as n
from customers as c
	inner join accounts as a
	on c.customer_id = a.customer_id
 where status = 'Frozen'
 group by c.city
order by n desc, c.city asc

-- ------------------------------------------------------------
-- Q05-04 | Requester: Regional Sales Lead | New
-- Business question: List the accounts of customers who live in Dubai: account_id, full_name,
-- balance. Highest balance first, ties by account_id.
-- Expected: Rows returned = 36 | account_id in the first row = 1057 | balance in the first row
-- = 58648.91
-- ------------------------------------------------------------
select a.account_id,
	c.full_name,
	a.balance
from accounts AS a
inner join customers as c
on a.customer_id = c.customer_id
where c.city = 'Dubai'
order by a.balance desc, a.account_id

-- ------------------------------------------------------------
-- Q05-05 | Requester: Head of Lending | New
-- Business question: How many loans have been taken by customers in the Premium segment, and
-- what is the largest principal among them?
-- Expected: Loans = 29 | Largest principal = 362087.41
-- ------------------------------------------------------------
select count(l.loan_id) as n,max(l.principal) as largerst_principal
from loans AS l
	inner join customers as c
	on l.customer_id = c.customer_id
where c.segment = 'Premium'

-- ------------------------------------------------------------
-- Q05-06 | Requester: Travel Partnerships | New
-- Business question: For merchants in the Travel category, how many completed transactions did
-- they process and what was the total amount (2 decimals)?
-- Expected: Transactions = 132 | Total amount = 36183.39
-- ------------------------------------------------------------
select count(t.txn_id) as transactions, cast(round(sum(t.amount), 2) as decimal (12,2)) as total_amount
 from transactions as t
 inner join merchants as m
 on t.merchant_id = m.merchant_id
where m.category = 'Travel'
	and t.status = 'Completed'

-- ------------------------------------------------------------
-- Q05-07 | Requester: Finance | New
-- Business question: Which merchant category earned the most from completed transactions? Show
-- category and total (2 decimals), biggest first.
-- Expected: Categories = 9 | Top category = Groceries | Its total = 63315.99
-- ------------------------------------------------------------
select m.category,
cast(round(sum(t.amount), 2) as decimal (12,2)) as total
from merchants as m
	inner join transactions as t
	on m.merchant_id = t.merchant_id
where t.status = 'Completed'
group by m.category
order by total desc

-- ------------------------------------------------------------
-- Q05-08 | Requester: Wealth Management | New
-- Business question: Who are our three richest account holders by single-account balance?
-- Return the owner's name and balance, highest first (ties by account_id).
-- Expected: Name in the first row = Ali Rashid | Name in the third row = Reem Farouk | Balance
-- in the first row = 59870.75
-- ------------------------------------------------------------
select top 3 c.full_name,
	a.balance
from customers as c
inner join accounts as a
on c.customer_id = a.customer_id
order by a.balance desc,account_id

-- ------------------------------------------------------------
-- Q05-09 | Requester: Compliance | New
-- Business question: How many Approved loan applications came from customers living in Cairo,
-- and what is their total requested amount (2 decimals)?
-- Expected: Applications = 16 | Total requested = 643271.39
-- ------------------------------------------------------------
select count(l.app_id) as applications,
cast(round(sum(l.requested_amount),2) as decimal (12,2)) as total_requested
from loan_applications AS l
	inner join customers as c
	on l.customer_id = c.customer_id
where c.city = 'Cairo'
	and l.decision = 'Approved'

-- ------------------------------------------------------------
-- Q05-10 | Requester: Retention | New
-- Business question: How many different customers have taken at least one loan?
-- Check: is your number smaller than SELECT COUNT(*) FROM loans?
-- Expected: Customers with a loan = 101
-- ------------------------------------------------------------
select count(distinct c.customer_id) as Customers_with_loan
from customers as c
	inner join loans as l
	on c.customer_id = l.customer_id
where l.loan_id is not null

-- ------------------------------------------------------------
-- Q05-11 | Requester: Compliance | Review of Day 4
-- Business question: How many customers have no phone number on file, and which is the lowest
-- customer_id among them?
-- Expected: Customers without phone = 13 | Lowest customer_id = 16
-- ------------------------------------------------------------
select customer_id
from customers
where phone is null
order by customer_id asc

-- ------------------------------------------------------------
-- Q05-12 | Requester: Customer Support | Review of Day 4
-- Business question: Give me one contact value per customer: the phone if there is one,
-- otherwise the email, otherwise none. Return customer_id and contact, ordered by customer_id.
-- Expected: Rows returned = 150 | contact for customer_id 3 = +974387364453 | contact in the
-- last row = +20588755444
-- ------------------------------------------------------------
select customer_id,
	coalesce(phone, email, 'none') as contact
from customers
order by customer_id
--Rows returned/150,contact for customer_id 3/+974387364453,contact in the last row/+20588755444

-- ------------------------------------------------------------
-- Q05-13 | Requester: Credit Risk | Review of Day 3
-- Business question: For each loan status show the number of loans and the average principal (2
-- decimals), ordered alphabetically by status. Give the average for the first status.
-- Expected: Rows returned = 3 | First status = Active | Its avg_principal = 26851.52
-- ------------------------------------------------------------
select status,
	count(loan_id) loans_numbers,
	cast(round(avg(principal), 2) as decimal (12,2)) as avg_principal
from loans
group by status
order by status asc

-- ------------------------------------------------------------
-- Q05-14 | Requester: Risk | Review of Day 2
-- Business question: Which Closed or Frozen accounts still hold money (balance above 0)? Order
-- by account_id.
-- Expected: Rows returned = 21 | account_id in the first row = 1018
-- ------------------------------------------------------------
select account_id
from accounts
where status in ('Frozen ', 'Closed')
	and balance > 0

-- ------------------------------------------------------------
-- Q05-15 | Requester: Lending Operations | Review of Day 4
-- Business question: What percentage of loan applications has no decision date yet? Round to 2
-- decimals.
-- Expected: Percentage (2 decimals) = 17.5
-- ------------------------------------------------------------
-- Note: Reference solution used (new concept at the time). To re-solve independently in the review.
SELECT ROUND(100.0 * (COUNT(*) - COUNT(decision_date)) / COUNT(*), 2) AS pct_open
FROM loan_applications;
