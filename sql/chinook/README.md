# Chinook: Payments Dataset Practice

A 14-day T-SQL progression on the Chinook sample database. In these exercises Chinook is treated as a payments platform:

| Chinook table | Business meaning here |
|---------------|-----------------------|
| `Invoice` | A payment transaction |
| `Customer` | A customer or merchant account |
| `Track` | An item in the product catalog |
| `Employee` | Support and sales staff |

Each question is written as a request from a stakeholder (Finance, Risk, Compliance, Support, Product).

## Setup

1. Install SQL Server and SSMS.
2. Run [`setup/chinook_sql_server.sql`](setup/chinook_sql_server.sql) in SSMS. It creates a database named `Chinook`.
3. Open a query window and run `USE Chinook;`.

## Source and Version

The database is based on the public Chinook sample database (see the original project for its license and attribution). **This copy is modified: invoice dates are shifted to 2021-2025.** The expected results in this folder (for example the number of invoices in a given year) apply to this version only, so use the script in `setup/` and not the original.

## Progress

| Day | Topic | File | Status |
|-----|-------|------|--------|
| 01 | Basic SELECT, aliases, DISTINCT, computed columns, string building | [`day01_basic_select.sql`](day01_basic_select.sql) | Done |
| 02 | WHERE, ORDER BY, TOP, OFFSET-FETCH | [`day02_filtering_sorting.sql`](day02_filtering_sorting.sql) | Done |
| 03 | Aggregates, GROUP BY, HAVING | [`day03_aggregation.sql`](day03_aggregation.sql) | Done |
| 04 | Data types, NULL, CAST / TRY_CAST | [`day04_nulls_data_types.sql`](day04_nulls_data_types.sql) | Done |
| 05 | INNER JOIN | [`day05_inner_joins.sql`](day05_inner_joins.sql) | Done |
| 06 | LEFT / RIGHT / FULL JOIN, orphan detection | [`day06_outer_joins.sql`](day06_outer_joins.sql) | Done |
| 07 | Review of days 1-6 | [`day07_review.sql`](day07_review.sql) | Done |
| 08 | Subqueries | `day08_subqueries.sql` | Planned |
| 09 | CTEs | `day09_ctes.sql` | Planned |
| 10-11 | Window functions (ranking, LAG / LEAD, month-over-month) | `day10_window_ranking.sql`, `day11_window_lag_lead.sql` | Planned |
| 12 | CASE WHEN and segmentation | `day12_case_segmentation.sql` | Planned |
| 13 | Date functions | `day13_date_functions.sql` | Planned |
| 14 | Checkpoint: timed mock interview | `day14_checkpoint.sql` | Planned |

## What Day 1 Covers

- Selecting with explicit column lists and aliases
- Computed columns with correct decimal handling (for example milliseconds to minutes and VAT at 14%)
- `DISTINCT` on one column versus a combination of columns
- String building with `+` versus `CONCAT()`, and how each treats NULL
- Spotting a missing comma that turns a column name into an alias

## Notes on the Exercises

The practice tickets come from a self-study workbook. I adapted them, and the solutions, assumptions and comments are my own.
