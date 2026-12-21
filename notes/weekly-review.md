# Weekly Review

A short log of what I learned, built, struggled with and will improve each week.

---

## Week 1: SQL Fundamentals (Days 1-7)

**Period:** [start date] to [end date]
**Focus:** T-SQL basics on two datasets: Chinook (framed as a payments platform) and FinPractice (synthetic fintech data).

### What I learned

- **Filtering and sorting:** `WHERE`, `IN`, `BETWEEN`, `LIKE`, `TOP`, `OFFSET ... FETCH`. Pagination and `TOP` need a tie-breaker column in `ORDER BY`, otherwise the result is not deterministic.
- **Aggregation:** `GROUP BY` and `HAVING`, and the difference between filtering rows (`WHERE`) and filtering groups (`HAVING`). The logical processing order (FROM, WHERE, GROUP BY, HAVING, SELECT, ORDER BY) explains why an alias works in `ORDER BY` but not in `WHERE`.
- **NULL handling:** three-valued logic, `IS NULL`, `COALESCE` versus `ISNULL`, `NULLIF`, and why `NOT IN` with a NULL returns zero rows.
- **Data types:** `CAST` truncates a decimal when converting to `INT`, `TRY_CAST` is safe for dirty text data, and integer division needs `60000.0` instead of `60000`.
- **Joins:** `INNER`, `LEFT`, `RIGHT` and `FULL` joins, anti-joins (`LEFT JOIN ... IS NULL`), and self joins.
- **Join pitfalls:** a filter on the right table in `WHERE` turns a `LEFT JOIN` into an `INNER JOIN`; fan-out inflates sums (for example `SUM(Invoice.Total)` after joining invoice lines), so I use `COUNT(DISTINCT ...)` or sum at line level and then reconcile to the ledger total.

### What I built

- **Chinook:** 7 daily files (about 100 tickets) in [`sql/chinook/`](../sql/chinook/), from basic SELECT to a mixed review day.
- **FinPractice:** 7 daily files (about 100 tickets) in [`sql/finpractice/`](../sql/finpractice/).
- Every ticket has the requester, the business question, my query, an expected result and, where relevant, a validation query or an assumption.
- Repository structure with READMEs for the portfolio, the SQL folder and each dataset.

### What I struggled with

- **New concepts on Day 4:** I used the reference solution for five FinPractice tickets (percentage of missing values, open-ended date ranges, `INFORMATION_SCHEMA`, integer conversion, and a review ticket on the same idea). They are marked in the files and I plan to re-solve them without help.
- **Small mistakes that change results:** a wrong divisor (`6000.0` instead of `60000.0`), an unquoted date (`> 2023-01-01` is arithmetic, not a date), a wrong sort direction, and a missing condition in a ticket. I now compare my query with the ticket line by line before moving on.
- **Outer joins:** deciding whether a condition belongs in `ON` or in `WHERE`, and rewriting a `LEFT JOIN` as a `RIGHT JOIN` (swap the table order).
- **Review tickets:** modified versions of earlier questions were harder than new ones until I started opening my old solution and changing only the difference.
- **Consistency:** mixed upper and lower case, missing semicolons, inconsistent aliases and column names.

### What I will improve next week

- Re-solve the five reference-solution tickets from scratch and update the files.
- Run one style pass over all files: uppercase keywords, semicolons, proper column-name casing, no spaces in aliases.
- Add a tie-breaker to every `TOP` and `OFFSET` query and a validation query to every report-style ticket.
- Learn subqueries and CTEs and refactor repeated expressions (for example the VAT formula in Chinook Day 1).
- Start the Excel workbook (`lookup_practice.xlsx`) and document it in `excel/notes/`.

---

<!--
## Week N: Title (Days X-Y)

**Period:** 
**Focus:** 

### What I learned
-

### What I built
-

### What I struggled with
-

### What I will improve next week
-
-->
