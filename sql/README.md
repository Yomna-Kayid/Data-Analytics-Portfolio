# SQL

T-SQL (SQL Server) practice, written the way a BI Developer would answer a stakeholder request.

## Contents

| Folder | Dataset | Focus | Status |
|--------|---------|-------|--------|
| [`chinook/`](chinook/) | Chinook sample database, framed as a payments platform | Core T-SQL, from basic SELECT to window functions | Days 1-3 done, Day 4 in progress |
| [`finpractice/`](finpractice/) | FinPractice: a synthetic fintech database (customers, accounts, transactions, loans, merchants, branches) | Fintech-style tickets: filtering, aggregation, NULL handling, joins (later: CTEs, window functions) | Days 1-7 done |

## Conventions

**File names:** lowercase words separated by underscores. Daily practice uses `dayNN_topic.sql` (for example `day01_basic_select.sql`). Polished work gets a descriptive name without a day prefix (for example `budget_vs_actual_variance.sql`).

**File header:** every file starts with the day or title, the database, the topics covered and the assumptions.

**Each question contains:**
1. The ticket ID (for example `Q05-03`), the requester and the business question
2. The solution
3. An expected result or row count where it is useful
4. A short note on assumptions or interpretation of the result

**Code style:**
- Uppercase keywords, one clause per line, consistent indentation
- Explicit column lists. `SELECT *` only on tiny lookup tables during exploration
- Explicit `AS` for every alias
- Explicit JOIN types (`INNER JOIN`, `LEFT JOIN`) with table aliases
- NULL handling is stated, never left to chance

## Environment

SQL Server (Developer or Express) and SSMS. Setup instructions are in each dataset folder.

## Data

Chinook is a public sample database. FinPractice is a synthetic training database built for practice. No real customer or company data is used.
