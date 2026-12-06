/* ============================================================
   Day 2 — WHERE / ORDER BY / TOP / OFFSET-FETCH
   Database : Chinook (v1.4.5, SQL Server script)
   Topics   : WHERE, AND / OR / NOT, BETWEEN, IN (literal list), LIKE, IS NULL / IS NOT NULL,
              ORDER BY, TOP, TOP WITH TIES, OFFSET ... FETCH
   Rules    : Day 2 only — no GROUP BY / aggregates, JOINs, or subqueries.
              ORDER BY is mandatory with TOP and with OFFSET-FETCH; add a tie-breaker
              column for deterministic order.
   ============================================================
   Schema reference
   Customer (CustomerId, FirstName, LastName, Company, City, State, Country, Phone, Fax, Email)
   Invoice  (InvoiceId, CustomerId, InvoiceDate, BillingCity, BillingState, BillingCountry, Total)
   Track    (TrackId, Name, AlbumId, GenreId, Composer, Milliseconds, Bytes, UnitPrice)
   ============================================================ */

USE Chinook;
GO

-- ============================================================
-- Section A — Filtering Basics [Easy]
-- ============================================================

-- Q02-01 (Requester: Finance Analyst)
-- List invoices with Total greater than 10 (large purchases):
-- InvoiceId, CustomerId, InvoiceDate, Total.
-- My solution:
SELECT InvoiceId,
       CustomerId,
       InvoiceDate,
       Total
FROM Invoice
WHERE Total > 10;
-- Expected: 64 rows

-- Q02-02 (Requester: Risk Analyst)
-- List invoices billed in the USA state of California (BillingState = 'CA'):
-- InvoiceId, InvoiceDate, BillingCity, Total.
-- My solution:
SELECT InvoiceId,
       InvoiceDate,
       BillingCity,
       Total
FROM Invoice
WHERE BillingState = 'CA'
      AND BillingCountry = 'USA';
-- Expected: 21 rows

-- Q02-03 (Requester: Settlement Ops)
-- List all invoices in Q1 2024 (1 Jan to 31 Mar inclusive).
-- Note: InvoiceDate is DATETIME — use >= and < (half-open range)
-- instead of BETWEEN with the last day.
-- My solution:
SELECT InvoiceId,
       InvoiceDate
FROM Invoice
WHERE InvoiceDate >= '2024-01-01'
      AND InvoiceDate < '2024-04-01';
-- Expected: 21 rows (invoice data spans 2021–2025, so 2024 is a full year)

-- ============================================================
-- Section B — Pattern & List Matching [Easy/Medium]
-- ============================================================

-- Q02-04 (Requester: Support Manager)
-- Find customers whose Email ends with '@gmail.com':
-- CustomerId, FirstName, LastName, Email.
-- My solution:
SELECT CustomerId,
       FirstName,
       LastName,
       Email
FROM Customer
WHERE Email LIKE '%@gmail.com';
-- Expected: 8 rows

-- Q02-05 (Requester: Head of Partnerships)
-- List customers from Brazil, Portugal, Argentina or Chile:
-- CustomerId, LastName, Country. Use IN with a literal list.
-- My solution:
SELECT CustomerId,
       LastName,
       Country
FROM Customer
WHERE Country IN ('Brazil', 'Portugal', 'Argentina', 'Chile')
ORDER BY Country, LastName, CustomerId;
-- Expected: 9 rows

-- ============================================================
-- Section C — Sorting & TOP [Medium]
-- ============================================================

-- Q02-06 (Requester: CFO)
-- Show the 10 largest invoices: InvoiceId, CustomerId, InvoiceDate, Total.
-- Break ties by most recent InvoiceDate first.
-- My solution:
SELECT TOP 10
       InvoiceId,
       CustomerId,
       InvoiceDate,
       Total
FROM Invoice
ORDER BY Total DESC, InvoiceDate DESC, InvoiceId;
-- Expected: 10 rows

-- Q02-07 (Requester: Catalog Manager)
-- Show the 5 longest tracks: Name and duration in minutes
-- (alias DurationMin, rounded to 2 decimals).
-- My solution:
SELECT TOP 5
       Name,
       CAST(ROUND(Milliseconds / 60000.0, 2) AS DECIMAL(12, 2)) AS DurationMin
FROM Track
ORDER BY Milliseconds DESC, TrackId;
-- Expected: 5 rows

-- Q02-08 (Requester: Fraud Analyst)
-- (a) Return TOP 3 invoices by Total.
-- (b) Return TOP 3 WITH TIES by Total.
-- How many rows does (b) return, and why?
-- My solution (a):
SELECT TOP 3
       InvoiceId,
       Total
FROM Invoice
ORDER BY Total DESC, InvoiceId;
-- Expected: 3 rows

-- My solution (b):
-- Note: no tie-breaker here on purpose — WITH TIES depends on ORDER BY Total
-- alone; adding InvoiceId would remove the ties.
SELECT TOP 3 WITH TIES
       InvoiceId,
       Total
FROM Invoice
ORDER BY Total DESC;
-- Expected: 4 rows

-- Comparison:
-- (b) returns 4 rows because two invoices share the third-highest Total,
-- so WITH TIES includes both.

-- Validation: two invoices have the 3rd-highest Total (21.86),
-- which confirms why TOP 3 WITH TIES returns 4 rows.
SELECT InvoiceId,
       Total
FROM Invoice
WHERE Total = 21.86;
-- Expected: 2 rows

-- ============================================================
-- Section D — Pagination [Medium/Hard]
-- ============================================================

-- Q02-09 (Requester: BI App Developer)
-- Return page 3 of the customer list (page size 10), sorted by LastName
-- then CustomerId: CustomerId, FirstName, LastName. Use OFFSET ... FETCH.
-- My solution:
SELECT CustomerId,
       FirstName,
       LastName
FROM Customer
ORDER BY LastName ASC, CustomerId
OFFSET 20 ROWS FETCH NEXT 10 ROWS ONLY;
-- Expected: 10 rows

-- Q02-10 (Requester: Dashboard Owner)
-- Return page 2 of invoices (page size 20), newest first, with InvoiceId
-- as a tie-breaker so pages never overlap.
-- Why is the tie-breaker necessary in pagination?
-- My solution:
SELECT InvoiceId,
       CustomerId,
       InvoiceDate,
       BillingCountry,
       Total
FROM Invoice
ORDER BY InvoiceDate DESC, InvoiceId
OFFSET 20 ROWS FETCH NEXT 20 ROWS ONLY;
-- Expected: 20 rows

-- The tie-breaker guarantees a consistent order for rows that share the same
-- InvoiceDate, which prevents rows from being duplicated or skipped between pages.

-- ============================================================
-- Section E — Combined Conditions [Medium/Hard]
-- ============================================================

-- Q02-11 (Requester: Fraud Analyst)
-- Return invoices billed in the USA or Canada where Total > 10.
-- A colleague wrote:
--   WHERE BillingCountry = 'USA' OR BillingCountry = 'Canada' AND Total > 10
-- Explain operator precedence and write the correct query.
-- Explanation:
-- AND has higher precedence than OR, so it is evaluated first.
-- Without parentheses, the original query returns all USA invoices regardless
-- of Total, and applies Total > 10 only to Canada invoices.
-- Using IN with AND ensures Total > 10 applies to both countries.
-- My solution:
SELECT InvoiceId,
       BillingCountry,
       Total
FROM Invoice
WHERE BillingCountry IN ('USA', 'Canada')
      AND Total > 10;
-- Expected: 23 rows

-- Alternative using OR with parentheses:
-- WHERE (BillingCountry = 'USA' OR BillingCountry = 'Canada')
--   AND Total > 10;

-- Q02-12 (Requester: Collections Manager)
-- Return customers that have no Fax number but do have a State:
-- CustomerId, LastName, State, Country.
-- My solution:
SELECT CustomerId,
       LastName,
       State,
       Country
FROM Customer
WHERE Fax IS NULL
      AND State IS NOT NULL;
-- Expected: 19 rows

-- ============================================================
-- Section F — Debugging & Interview Questions [Hard]
-- ============================================================

-- Q02-13 (Requester: Senior BI Developer)
-- A colleague wants the "5 longest tracks" and wrote:
--   SELECT TOP 5 Name, Milliseconds FROM Track;
-- Diagnose the problem and fix it.
-- Diagnosis:
-- TOP 5 without ORDER BY does not guarantee the 5 longest tracks.
-- SQL Server may return any 5 rows because no sort order is specified.
-- My solution:
SELECT TOP 5
       Name,
       Milliseconds
FROM Track
ORDER BY Milliseconds DESC, TrackId;
-- Expected: 5 rows

-- Q02-14 (Requester: Data Quality Lead)
-- A colleague wrote:
--   SELECT CustomerId FROM Customer WHERE Company = NULL;   -- returns 0 rows
-- Explain why and fix it. Also write the query for customers WITH a company.
-- Diagnosis:
-- NULL cannot be compared with =.
-- Use IS NULL to find missing values and IS NOT NULL to find existing values.
-- My solution:
SELECT CustomerId
FROM Customer
WHERE Company IS NULL;
-- Expected: 49 rows

SELECT CustomerId
FROM Customer
WHERE Company IS NOT NULL;
-- Expected: 10 rows

-- Q02-15 (Requester: Hiring Manager — Interview)
-- Why does OFFSET ... FETCH require ORDER BY in T-SQL, and what is the
-- difference between TOP and OFFSET-FETCH?
-- Explanation:
-- OFFSET-FETCH requires ORDER BY because SQL Server needs a defined order
-- to determine which rows to skip and which to return.
-- TOP limits the number of rows returned, while OFFSET-FETCH skips a
-- specified number of rows and then returns the next specified number of rows,
-- which makes it the natural choice for pagination.
-- Use TOP when you need a limited number of rows; use OFFSET-FETCH when
-- you need to retrieve results page by page.
