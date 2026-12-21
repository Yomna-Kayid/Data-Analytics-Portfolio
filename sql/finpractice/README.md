# FinPractice: Fintech SQL Tickets

A progression of T-SQL tickets on a synthetic fintech database. Each ticket is written as a request from a business stakeholder (Marketing, Finance, Risk, Compliance, Collections, Audit), so the work is about answering a business question and checking the result, not only about syntax.

## Dataset

**FinPractice** is a synthetic training database for SQL Server. All data is made up. No real customer or company data.

| Table | Rows | Business meaning |
|-------|------|------------------|
| `customers` | 150 | Customer profiles (city, segment, sign-up date, email and phone, which can be NULL) |
| `accounts` | 196 | Customer accounts (type, status, balance, opened and closed dates) |
| `transactions` | 3,000 | Payments, deposits, transfers and withdrawals (channel, status, amount, merchant) |
| `merchants` | 30 | Merchants (category, country) |
| `loans` | 140 | Loans (product, principal, interest rate, term, status) |
| `loan_applications` | 200 | Loan applications and decisions |
| `branches` | 8 | Branches (city, country) |

## Setup

1. Run [`setup/finpractice_setup.sql`](setup/finpractice_setup.sql) in SSMS. It drops and recreates only the `FinPractice` database, so other databases are not affected.
2. Check that the row counts printed at the end match the table above.
3. Run `USE FinPractice;` and open a day file.

The data is synthetic (randomly generated for practice). Running the script again resets the database to its original state, which is what the expected results in this folder are based on.

## Progress

| Day | Topic | File | Tickets | Status |
|-----|-------|------|---------|--------|
| 01 | SELECT basics, DISTINCT, aliases, string building | [`day01_select_basics.sql`](day01_select_basics.sql) | 10 | Done |
| 02 | Filtering and sorting: WHERE, IN, BETWEEN, LIKE, TOP, OFFSET-FETCH | [`day02_filtering_sorting.sql`](day02_filtering_sorting.sql) | 15 | Done |
| 03 | Aggregation: GROUP BY, HAVING | [`day03_aggregation.sql`](day03_aggregation.sql) | 15 | Done |
| 04 | Data types and NULL handling: COALESCE, ISNULL, CAST | [`day04_nulls_data_types.sql`](day04_nulls_data_types.sql) | 15 | Done |
| 05 | INNER JOIN with aggregation | [`day05_inner_joins.sql`](day05_inner_joins.sql) | 15 | Done |
| 06 | OUTER JOINs, anti-joins, multi-table joins | [`day06_outer_joins.sql`](day06_outer_joins.sql) | 15 | Done |
| 07 | Week 1 review: mixed tickets from days 1-6 | [`day07_week1_review.sql`](day07_week1_review.sql) | 15 | Done |
| 08+ | Subqueries, CTEs, window functions | Planned | | Planned |

From Day 2 onward, five tickets in each day are review tickets: modified versions of earlier questions (a different table, column or condition).

## How Each Ticket Is Documented

```
-- Q05-03 | Requester: Risk | New
-- Business question: <the request as written by the stakeholder>
-- Check: <how to validate the result, when the ticket gives one>
-- Expected: <row counts and key values the result must match>
<my query>
```

I run every query in SSMS and compare it with the expected values before committing. Where a ticket suggests a check (for example a row count against the source table), I run that check too.

## Skills Shown

- Filtering, sorting and pagination (WHERE, IN, BETWEEN, LIKE, TOP, OFFSET-FETCH)
- Aggregation with GROUP BY and HAVING, including the difference between WHERE and HAVING
- NULL handling: IS NULL, COALESCE, ISNULL, and counting with COUNT(*) versus COUNT(column)
- Data types: CAST and rounding for money values, INFORMATION_SCHEMA lookups
- INNER JOIN between two tables with aliases, and joining before aggregating
