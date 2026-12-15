/* ============================================================
Day 4 - Data Types + NULL + CAST / TRY_CAST
Database : Chinook (v1.4.5, SQL Server script)
Topics   : data types, INFORMATION_SCHEMA.COLUMNS, NULL three-valued logic,
           COALESCE / ISNULL / NULLIF, CAST / TRY_CAST / CONVERT, NOT IN with NULL
============================================================
Schema reference
Customer (CustomerId, FirstName, LastName, Company, City, State, Country, PostalCode, Phone, Fax, Email)
Track    (TrackId, Name, AlbumId, GenreId, Composer, Milliseconds, Bytes, UnitPrice)
Invoice  (InvoiceId, CustomerId, InvoiceDate, BillingState, BillingCountry, BillingPostalCode, Total)
============================================================ */

USE Chinook;
GO

-- ============================================================
-- Section A — Data Types [Easy]
-- ============================================================

-- Q04-01 (Requester: Data Engineer)
-- Using INFORMATION_SCHEMA.COLUMNS list COLUMN_NAME, DATA_TYPE, IS_NULLABLE for the tables Invoice and Customer.
-- Which columns allow NULL? List three that matter for reporting.
-- My solution:
SELECT TABLE_NAME,
       COLUMN_NAME,
       DATA_TYPE,
       IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME IN ('Invoice', 'Customer')
ORDER BY TABLE_NAME,
         ORDINAL_POSITION;

-- Expected: 22 rows
-- Explanation:
-- Nullable columns (IS_NULLABLE = 'YES'):
--   Customer: Company, Address, City, State, Country, PostalCode, Phone, Fax, SupportRepId.
--   Invoice: BillingAddress, BillingCity, BillingState, BillingCountry, BillingPostalCode.
-- Three nullable columns that matter for reporting:
--   1. Customer.SupportRepId: needed for sales/support rep attribution; NULLs will drop customers in an INNER JOIN with Employee unless a LEFT JOIN or COALESCE is used.
--   2. Invoice.BillingState: used in regional revenue breakdowns; NULLs (e.g., countries without states) create an unnamed bucket in GROUP BY unless labeled (e.g., COALESCE(BillingState, 'N/A')).
--   3. Customer.Company: used to segment B2B vs. individual customers; NULLs must be handled explicitly so individual buyers are not misclassified as missing data.

-- Q04-02 (Requester: Finance Analyst)
-- For each Invoice show Total, CAST(Total AS INT) and ROUND(Total, 0).
-- Which one truncates and which one rounds? Why does it matter for revenue reports?
-- My solution:
SELECT Total,
       CAST(Total AS INT) AS TotalTruncated,
       ROUND(Total, 0) AS TotalRounded
FROM Invoice;

-- Expected: 412 rows
-- Comparison:
-- CAST(Total AS INT) truncates by dropping the decimal part (e.g., 1.98 becomes 1), whereas ROUND(Total, 0) rounds to the nearest whole number (1.98 becomes 2.00).
-- For revenue reports, truncating systematically understates total revenue by discarding cents on every invoice, and rounding individual rows before summing introduces rounding drift. Always aggregate exact decimals with SUM(Total) first and only round at final presentation.

-- ============================================================
-- Section B — NULL Basics [Easy/Medium]
-- ============================================================

-- Q04-03 (Requester: Data Quality Lead)
-- In one row return: total customers, customers with a Company, customers with a State (use COUNT(*) vs COUNT(col)).
-- Then derive the number of customers WITHOUT a Company.
-- My solution:
SELECT COUNT(*) AS [Total Customers],
       COUNT(Company) AS [Customers With Company],
       COUNT(State) AS [Customers With State],
       COUNT(*) - COUNT(Company) AS [Customers Without Company]
FROM Customer;

-- Expected: Total Customers = 59 | Customers With Company = 10 | Customers With State = 30 | Customers Without Company = 49

-- Q04-04 (Requester: Customer Success Lead)
-- Show CustomerId, LastName, Company displayed as 'Individual' when NULL, and State displayed as 'N/A' when NULL.
-- (a) Use COALESCE for Company. (b) Use ISNULL for State.
-- My solution:
SELECT CustomerId,
       LastName,
       COALESCE(Company, 'Individual') AS Company,
       ISNULL(State, 'N/A') AS State
FROM Customer;

-- Expected: 59 rows

-- ============================================================
-- Section C — NULLIF & Safe Math [Medium]
-- ============================================================

-- Q04-05 (Requester: Data Analyst)
-- For each Track compute Bytes per millisecond safely: Bytes / NULLIF(Milliseconds, 0). Alias BytesPerMs, 4 decimals.
-- Why is NULLIF better than a WHERE Milliseconds <> 0 filter here?
-- My solution:
SELECT TrackId,
       CAST(ROUND(1.0 * Bytes / NULLIF(Milliseconds, 0), 4) AS DECIMAL(12, 4)) AS BytesPerMs
FROM Track;

-- Expected: 3503 rows
-- Explanation:
-- WHERE Milliseconds <> 0 filters out tracks where Milliseconds is 0 (or NULL), so the result would be missing tracks ("For each Track" wouldn't be met).
-- NULLIF(Milliseconds, 0) turns 0 into NULL, so the division safely evaluates to NULL instead of throwing a divide-by-zero error, while keeping every Track in the output.

-- Q04-06 (Requester: Data Quality Lead)
-- Treat blank or whitespace-only Composer values as NULL (NULLIF + LTRIM/RTRIM), then return how many tracks have a usable Composer and how many do not.
-- My solution:
SELECT COUNT(NULLIF(LTRIM(RTRIM(Composer)), '')) AS UsableComposerCount,
       COUNT(*) - COUNT(NULLIF(LTRIM(RTRIM(Composer)), '')) AS MissingOrBlankComposerCount
FROM Track;

-- Expected: UsableComposerCount = 2526 | MissingOrBlankComposerCount = 977

-- ============================================================
-- Section D — CAST / TRY_CAST [Medium/Hard]
-- ============================================================

-- Q04-07 (Requester: Data Engineer)
-- Customer.PostalCode is text. (a) Try CAST(PostalCode AS INT) and read the error. (b) Use TRY_CAST and list the customers for which the conversion returns NULL.
-- My solution (a):
-- Expected: conversion error
SELECT CAST(PostalCode AS INT) AS ConvertedPostalCode
FROM Customer;

-- Error message: Conversion failed when converting the nvarchar value '12227-000' to data type int.

-- My solution (b):
SELECT CustomerId,
       PostalCode,
       TRY_CAST(PostalCode AS INT) AS ConvertedPostalCode
FROM Customer
WHERE TRY_CAST(PostalCode AS INT) IS NULL;

-- Expected: 26 rows
-- Data quality note: These 26 rows mix 22 non-numeric text postal codes (e.g., '12227-000') with 4 customers whose PostalCode is actually NULL; TRY_CAST returns NULL for both.

-- Q04-08 (Requester: Fraud Analyst)
-- For each Invoice show InvoiceId, InvoiceDate, the date only (CAST AS DATE) and a 'YYYY-MM' label using CONVERT(VARCHAR(7), InvoiceDate, 120).
-- My solution:
SELECT InvoiceId,
       InvoiceDate,
       CAST(InvoiceDate AS DATE) AS InvoiceDateOnly,
       CONVERT(VARCHAR(7), InvoiceDate, 120) AS YearMonth
FROM Invoice;

-- Expected: 412 rows

-- ============================================================
-- Section E — NULL Logic (Three-Valued) [Hard]
-- ============================================================

-- Q04-09 (Requester: Compliance Officer)
-- Return customers whose State is NOT in the restricted list ('CA', 'NY', 'TX').
-- (a) Write WHERE State NOT IN ('CA','NY','TX') and count the rows.
-- (b) Compare with the total number of customers minus those in the list. Where did the missing customers go?
-- (c) Rewrite so customers with no State are included.
-- My solution (a):
SELECT CustomerId,
       State
FROM Customer
WHERE State NOT IN ('CA', 'NY', 'TX');

-- Expected: 25 rows

-- My solution (b):
SELECT COUNT(*) AS TotalCustomers,
       SUM(CASE WHEN State IN ('CA', 'NY', 'TX') THEN 1 ELSE 0 END) AS InRestrictedList,
       COUNT(*) - SUM(CASE WHEN State IN ('CA', 'NY', 'TX') THEN 1 ELSE 0 END) AS ExpectedOutsideList,
       SUM(CASE WHEN State NOT IN ('CA', 'NY', 'TX') THEN 1 ELSE 0 END) AS ReturnedByNotIn
FROM Customer;

-- Explanation:
-- Out of 59 total customers, 5 are in ('CA', 'NY', 'TX'), so 54 customers are not in the restricted list.
-- However, WHERE State NOT IN ('CA', 'NY', 'TX') only returns 25 rows.
-- The missing 29 customers have State IS NULL: in SQL, any comparison with NULL (including NOT IN) evaluates to UNKNOWN rather than TRUE, so WHERE filters them out.

-- My solution (c):
SELECT CustomerId,
       State
FROM Customer
WHERE COALESCE(State, 'N/A') NOT IN ('CA', 'NY', 'TX');

-- Or:
SELECT CustomerId,
       State
FROM Customer
WHERE State NOT IN ('CA', 'NY', 'TX')
   OR State IS NULL;

-- Expected: 54 rows

-- Q04-10 (Requester: QA Lead — NOT IN + NULL bug)
-- This query returns ZERO rows even though many customers are outside the USA:
--   SELECT CustomerId, Country FROM Customer WHERE Country NOT IN ('USA', NULL);
-- (a) Run it and confirm. (b) Explain with three-valued logic (TRUE / FALSE / UNKNOWN). (c) Fix it.
-- My solution (a):
SELECT CustomerId,
       Country
FROM Customer
WHERE Country NOT IN ('USA', NULL);

-- Expected: 0 rows

-- Diagnosis (b):
-- SQL rewrites `Country NOT IN ('USA', NULL)` as `Country <> 'USA' AND Country <> NULL`.
-- For `'USA'`, the first check is FALSE (FALSE AND UNKNOWN = FALSE).
-- For any other country, `Country <> 'USA'` is TRUE, but `Country <> NULL` evaluates to UNKNOWN; in three-valued logic, `TRUE AND UNKNOWN` evaluates to UNKNOWN.
-- Because `WHERE` only keeps rows that evaluate to TRUE, every row is filtered out and the query returns 0 rows.

-- My solution (c):
SELECT CustomerId,
       Country
FROM Customer
WHERE Country NOT IN ('USA');

-- Expected: 46 rows
-- Note: `Country NOT IN ('USA')` would also exclude any customer whose Country is NULL (none exist in Chinook, but it is the same three-valued logic trap as Q04-09).

-- Q04-11 (Requester: Finance Analyst)
-- Compare AVG(Bytes) with AVG(COALESCE(Bytes, 0)) for Track. When would they differ and which one is the honest "average file size"?
-- My solution:
SELECT AVG(1.0 * Bytes) AS AvgBytes,
       AVG(COALESCE(1.0 * Bytes, 0)) AS AvgBytesWithZero
FROM Track;

-- Note: Using 1.0 * Bytes avoids integer division truncation (AVG on INT/BIGINT truncates the decimal part).
-- Comparison:
-- They differ whenever Bytes contains NULLs (in Chinook, Bytes has no NULLs so both return the same value).
-- AVG(Bytes) ignores NULLs and divides only by rows with a known file size, while AVG(COALESCE(Bytes, 0)) counts missing sizes as 0 bytes and pulls the average down.
-- AVG(Bytes) is the honest average file size because an unknown size (NULL) is not a 0-byte file.
-- Expected: 33510207.289180 (for both)

-- ============================================================
-- Section F — Debugging & Interview Questions [Hard]
-- ============================================================

-- Q04-12 (Requester: Senior BI Developer)
-- A colleague wants "customers NOT in California" and wrote: WHERE State <> 'CA'.
-- Which customers are silently lost? Fix the query.
-- Diagnosis:
-- Customers with State IS NULL are silently lost because NULL <> 'CA' evaluates to UNKNOWN, so WHERE filters them out alongside 'CA' customers.
-- My solution:
SELECT CustomerId,
       State
FROM Customer
WHERE State <> 'CA'
   OR State IS NULL;

-- Or:
SELECT CustomerId,
       State
FROM Customer
WHERE COALESCE(State, '') <> 'CA';

-- Q04-13 (Requester: Senior BI Developer)
-- This fails with a conversion error. Explain data type precedence and fix it:
--   SELECT CustomerId, COALESCE(Company, 0) AS Company FROM Customer;
-- Diagnosis:
-- COALESCE returns a single data type determined by SQL Server's data type precedence rules.
-- Because INT (0) has higher precedence than NVARCHAR (Company), SQL tries to implicitly convert text company names into INT and fails with a conversion error.
-- My solution:
SELECT CustomerId,
       COALESCE(Company, 'N/A') AS Company
FROM Customer;

-- Or:
SELECT CustomerId,
       COALESCE(Company, '0') AS Company
FROM Customer;

-- Q04-14 (Requester: Hiring Manager — Interview)
-- Give at least three differences between ISNULL and COALESCE in T-SQL.
-- Explanation:
-- 1. Arguments: ISNULL accepts strictly 2 arguments; COALESCE accepts 2 or more and returns the first non-NULL value.
-- 2. Portability: COALESCE is ANSI SQL standard (works across engines), whereas ISNULL is T-SQL specific.
-- 3. Data Type: ISNULL uses the data type of the first argument (which can truncate longer replacements); COALESCE follows data type precedence across all arguments and uses the highest-precedence type.
-- 4. Evaluation: COALESCE is internally rewritten as a CASE expression (potentially evaluating a subquery twice), whereas ISNULL evaluates it once.
-- 5. Result Nullability: ISNULL typically marks the result as NOT NULL when the fallback is non-NULL, whereas COALESCE keeps the result nullable (unless all arguments are non-nullable constants).

-- Q04-15 (Requester: Hiring Manager — Whiteboard)
-- Draw the truth tables for AND, OR and NOT with TRUE / FALSE / UNKNOWN, then explain why WHERE keeps only TRUE rows.
-- Explanation:
-- NOT truth table:
--   NOT TRUE    = FALSE
--   NOT FALSE   = TRUE
--   NOT UNKNOWN = UNKNOWN
--
-- AND truth table (FALSE dominates):
--   TRUE    AND TRUE    = TRUE
--   TRUE    AND FALSE   = FALSE
--   TRUE    AND UNKNOWN = UNKNOWN
--   FALSE   AND FALSE   = FALSE
--   FALSE   AND UNKNOWN = FALSE
--   UNKNOWN AND UNKNOWN = UNKNOWN
--
-- OR truth table (TRUE dominates):
--   TRUE    OR TRUE     = TRUE
--   TRUE    OR FALSE    = TRUE
--   TRUE    OR UNKNOWN  = TRUE
--   FALSE   OR FALSE    = FALSE
--   FALSE   OR UNKNOWN  = UNKNOWN
--   UNKNOWN OR UNKNOWN  = UNKNOWN
--
-- Why WHERE keeps only TRUE rows:
-- WHERE acts as a strict inclusion filter—only rows proven to satisfy the condition (TRUE) are returned.
-- Both FALSE and UNKNOWN (caused by NULL comparisons) fail to prove the predicate is true, so they are filtered out.
