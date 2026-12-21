# Data Analytics Portfolio

**[Your Name]** | Aspiring BI Developer / Data Analyst | Interested in fintech and payments data

I am building hands-on skills in SQL Server, Excel and Power BI through a structured 90-day roadmap.
This repository is my working portfolio. Each folder holds real, documented work, and the commit history shows how it develops over time.

> **Status:** In progress. Last updated: [December 2026]

---

## Quick Overview

| Area | What is here | Status |
|------|--------------|--------|
| [SQL](sql/) | T-SQL practice on business-style tickets (payments data) | In progress |
| [Excel](excel/) | Lookup, summary and reporting workbook | Planned |
| [Power BI](powerbi/) | Dashboards on top of the SQL data model | Planned |
| [Notes](notes/) | Weekly reviews: what I learned, built and will improve | Ongoing |

---

## Skills

| Skill | Level | Evidence |
|-------|-------|----------|
| T-SQL: SELECT, aliases, DISTINCT, computed columns | Practiced | [`sql/chinook/`](sql/chinook/) |
| T-SQL: NULL handling, data types (CAST / CONCAT) | Practiced | [`sql/chinook/`](sql/chinook/) |
| T-SQL: filtering, aggregation, joins (inner, outer, anti-joins) | Practiced | [`sql/chinook/`](sql/chinook/), [`sql/finpractice/`](sql/finpractice/) |
| T-SQL: subqueries, CTEs, window functions | Planned | Coming next |
| Excel: lookups, structured tables, reporting | Learning | Planned |
| Power BI and DAX | Planned | Planned |
| Data modeling (star schema) | Planned | Planned |
| dbt, Python, Microsoft Fabric | Planned | Planned |

I only list a skill as "Practiced" when there is a file in this repo that shows it.

## Tools

SQL Server, SSMS, T-SQL, Excel, Power BI (planned), Git and GitHub

## Projects

### 1. Chinook as a Payments Dataset (SQL)
The public Chinook sample database is treated as a payments platform: an invoice is a transaction, a customer is an account and a track is a catalog item. Each task is written as a business request from a stakeholder (Finance, Risk, Compliance, Support), with the query, the assumptions and a check of the result.
-> [`sql/chinook/`](sql/chinook/)

### 2. Finance Practice (SQL)
Additional SQL practice on finance-style questions.
-> [`sql/finpractice/`](sql/finpractice/)

### 3. Sales and Revenue Report (Excel and Power BI)
Planned: an end-to-end report built from the SQL layer, from a cleaned data set to a dashboard with clear business insights.

## Learning Progress

| Week | Focus | Status |
|------|-------|--------|
| 1 | SQL fundamentals: SELECT, filtering, aggregation, NULLs, joins (Days 1-7) | Done |
| 2 | Subqueries, CTEs, window functions, Excel start | Planned |
| 3+ | Power BI, DAX, data modeling | Planned |

Detailed notes are in [`notes/weekly-review.md`](notes/weekly-review.md).

## How I Work

- Every query has a header, a business question, assumptions and a validation check.
- Explicit column lists and JOINs. No `SELECT *` in reporting queries.
- Conventional commits (`feat(sql): ...`, `docs(excel): ...`).
- Only public or synthetic data. No real customer data.

## Repository Structure

```
data-analytics-portfolio/
├── sql/
│   ├── chinook/          # payments-style practice on the Chinook database (+ setup/)
│   └── finpractice/      # fintech-style SQL practice on a synthetic database (+ setup/)
├── excel/
│   └── notes/
├── powerbi/
├── notes/
│   └── weekly-review.md
└── README.md
```

## Contact

- Email: [your.email@example.com]
- LinkedIn: [linkedin.com/in/your-profile]
- Location: [City, Country] | Open to: [remote / on-site / hybrid]
