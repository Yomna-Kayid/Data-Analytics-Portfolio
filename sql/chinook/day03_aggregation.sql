/* ============================================================
   Day 3 — Aggregates + GROUP BY + HAVING
   Database : Chinook (v1.4.5, SQL Server script)
   Topics   : COUNT(*), COUNT(col), COUNT(DISTINCT col), SUM, AVG, MIN, MAX,
              GROUP BY, HAVING, WHERE vs HAVING, YEAR() / MONTH() as simple helpers
   Rules    : Day 3 only — single-table queries, no JOINs or subqueries.
              Every aggregate gets an explicit alias; every non-aggregated
              SELECT column must appear in GROUP BY.
   ============================================================
   Schema reference
   Invoice     (InvoiceId, CustomerId, InvoiceDate, BillingCity, BillingState, BillingCountry, Total)
   InvoiceLine (InvoiceLineId, InvoiceId, TrackId, UnitPrice, Quantity)
   Track       (TrackId, Name, AlbumId, GenreId, Composer, Milliseconds, Bytes, UnitPrice)
   Customer    (CustomerId, FirstName, LastName, Company, City, State, Country, SupportRepId)
   ============================================================ */

USE Chinook;
GO

-- ============================================================
-- Section A — Basic Aggregates [Easy]
-- ============================================================

-- Q03-01 (Requester: CFO)
-- In one row return: total revenue, number of invoices, average invoice,
-- smallest invoice, largest invoice.
-- My solution:
SELECT SUM(Total)       AS [Total Revenue],
       COUNT(InvoiceId) AS [Number of Invoices],
       AVG(Total)       AS [Average Invoice],
       MIN(Total)       AS [Smallest Invoice],
       MAX(Total)       AS [Largest Invoice]
FROM Invoice;
-- Expected: Total Revenue = 2328.60 | Invoices = 412 | Average = 5.651941 | Smallest = 0.99 | Largest = 25.86

-- Q03-02 (Requester: Catalog Manager)
-- In one row return: COUNT(*) of tracks, COUNT(Composer), COUNT(DISTINCT GenreId).
-- Explain why the first two numbers differ.
-- My solution:
SELECT COUNT(*)               AS [Number of Tracks],
       COUNT(Composer)        AS [Number of Composers],
       COUNT(DISTINCT GenreId) AS [Number of Genres]
FROM Track;
-- Expected: Tracks = 3503 | Composers = 2526 | Genres = 25
-- Explanation:
-- COUNT(*) counts all rows in the Track table (3,503), including rows where some columns are NULL.
-- COUNT(Composer) counts only non-NULL values in the Composer column (2,526) and ignores NULLs.
-- The difference (977 tracks) represents tracks with no listed composer (Composer IS NULL).
-- COUNT(DISTINCT GenreId) counts the unique non-NULL genres in the table (25).

-- ============================================================
-- Section B — GROUP BY [Easy/Medium]
-- ============================================================

-- Q03-03 (Requester: Finance Analyst)
-- Revenue per BillingCountry, highest first.
-- My solution:
SELECT BillingCountry,
       SUM(Total) AS Revenue
FROM Invoice
GROUP BY BillingCountry
ORDER BY Revenue DESC;
-- Expected: 24 rows

-- Q03-04 (Requester: Settlement Ops)
-- Number of invoices and revenue per year (YEAR(InvoiceDate)), oldest year first.
-- My solution:
SELECT YEAR(InvoiceDate)  AS [Year],
       COUNT(InvoiceId)   AS [Number of Invoices],
       SUM(Total)         AS Revenue
FROM Invoice
GROUP BY YEAR(InvoiceDate)
ORDER BY [Year];
-- Expected: 5 rows (2021 to 2025)

-- Q03-05 (Requester: Catalog Manager)
-- Number of tracks and average duration in minutes per GenreId
-- (alias AvgMin, 2 decimals), longest average first.
-- My solution:
SELECT GenreId,
       COUNT(TrackId) AS [Number of Tracks],
       CAST(ROUND(AVG(Milliseconds / 60000.0), 2) AS DECIMAL(12, 2)) AS AvgMin
FROM Track
GROUP BY GenreId
ORDER BY AvgMin DESC;
-- Expected: 25 rows

-- ============================================================
-- Section C — HAVING and WHERE vs HAVING [Medium]
-- ============================================================

-- Q03-06 (Requester: Head of Partnerships)
-- Which billing countries have more than 10 invoices?
-- Return country, invoice count, revenue.
-- My solution:
SELECT BillingCountry AS Country,
       COUNT(InvoiceId) AS [Invoice Count],
       SUM(Total)       AS Revenue
FROM Invoice
GROUP BY BillingCountry
HAVING COUNT(InvoiceId) > 10
ORDER BY Revenue DESC;
-- Expected: 9 countries

-- Q03-07 (Requester: Risk Analyst)
-- Using only invoices dated 2023-01-01 or later, list customers (CustomerId)
-- whose total spend is above 40. Use both WHERE and HAVING in the right places.
-- My solution:
SELECT CustomerId,
       SUM(Total) AS [Total Spent]
FROM Invoice
WHERE InvoiceDate >= '2023-01-01'
GROUP BY CustomerId
HAVING SUM(Total) > 40;
-- Expected: 1 customer

-- Q03-08 (Requester: Senior BI Developer)
-- Return revenue per BillingCountry only for 'USA' and 'Canada'.
-- (a) Filter with WHERE. (b) Filter with HAVING.
-- Which is better and why?
-- My solution (a):
SELECT BillingCountry,
       SUM(Total) AS Revenue
FROM Invoice
WHERE BillingCountry IN ('USA', 'Canada')
GROUP BY BillingCountry;
-- Expected: 2 rows

-- My solution (b):
SELECT BillingCountry,
       SUM(Total) AS Revenue
FROM Invoice
GROUP BY BillingCountry
HAVING BillingCountry IN ('USA', 'Canada');
-- Expected: 2 rows

-- Comparison:
-- Solution (a) with WHERE is better: the condition applies to individual rows,
-- so it belongs in WHERE. WHERE also filters before grouping, which can reduce
-- the work on larger tables; HAVING is meant for conditions on aggregates.

-- ============================================================
-- Section D — Multi-Level Grouping [Medium/Hard]
-- ============================================================

-- Q03-09 (Requester: Finance Analyst)
-- Monthly settlement report: Year, Month, invoice count, revenue,
-- average ticket (2 decimals), in chronological order.
-- My solution:
SELECT YEAR(InvoiceDate)  AS [Year],
       MONTH(InvoiceDate) AS [Month],
       COUNT(InvoiceId)   AS [Invoice Count],
       SUM(Total)         AS Revenue,
       CAST(ROUND(AVG(Total), 2) AS DECIMAL(12, 2)) AS [Average Ticket]
FROM Invoice
GROUP BY YEAR(InvoiceDate), MONTH(InvoiceDate)
ORDER BY [Year], [Month];
-- Expected: 60 rows

-- Q03-10 (Requester: Fraud Analyst)
-- Per CustomerId return invoice count, average invoice, max invoice.
-- Keep only customers whose largest invoice is more than 3 times their own
-- average invoice (unusual spike).
-- My solution:
SELECT CustomerId,
       COUNT(InvoiceId) AS [Invoice Count],
       AVG(Total)       AS [Average Invoice],
       MAX(Total)       AS [Max Invoice]
FROM Invoice
GROUP BY CustomerId
HAVING MAX(Total) > AVG(Total) * 3;
-- Expected: 6 customers

-- ============================================================
-- Section E — Line-Level & Distinct Counts [Medium/Hard]
-- ============================================================

-- Q03-11 (Requester: Product Manager)
-- Top 10 best-selling TrackIds from InvoiceLine by total units sold (SUM(Quantity));
-- show also the number of invoice lines.
-- My solution:
SELECT TOP 10
       TrackId,
       SUM(Quantity)       AS [Total Units Sold],
       COUNT(InvoiceLineId) AS [Invoice Line Count]
FROM InvoiceLine
GROUP BY TrackId
ORDER BY [Total Units Sold] DESC, TrackId;
-- Expected: 10 rows

-- Q03-12 (Requester: Customer Success Lead)
-- Per Country in Customer: number of customers and number of distinct cities
-- (COUNT(DISTINCT City)).
-- My solution:
SELECT Country,
       COUNT(CustomerId)    AS [Number of Customers],
       COUNT(DISTINCT City) AS [Number of Distinct Cities]
FROM Customer
GROUP BY Country
ORDER BY [Number of Customers] DESC, [Number of Distinct Cities];
-- Expected: 24 rows

-- ============================================================
-- Section F — Debugging & Interview Questions [Hard]
-- ============================================================

-- Q03-13 (Requester: Senior BI Developer)
-- This fails. Explain why and fix it:
--   SELECT BillingCountry, SUM(Total) AS Revenue
--   FROM Invoice
--   WHERE SUM(Total) > 100
--   GROUP BY BillingCountry;
-- Diagnosis:
-- WHERE is evaluated before GROUP BY and filters individual rows, so aggregate
-- functions like SUM(Total) have not been calculated yet.
-- To filter on an aggregated value, use HAVING, which runs after GROUP BY.
-- My solution:
SELECT BillingCountry,
       SUM(Total) AS Revenue
FROM Invoice
GROUP BY BillingCountry
HAVING SUM(Total) > 100;
-- Expected: 6 countries

-- Q03-14 (Requester: Senior BI Developer)
-- This fails. Explain why and give two different fixes (with different meanings):
--   SELECT BillingCountry, BillingCity, SUM(Total) AS Revenue
--   FROM Invoice
--   GROUP BY BillingCountry;
-- Diagnosis:
-- BillingCity is in the SELECT list, but it is neither in the GROUP BY clause
-- nor wrapped in an aggregate function. Since one BillingCountry can have
-- several cities, SQL does not know which BillingCity to return for each country group.
-- My solution (a): revenue per country and city
SELECT BillingCountry,
       BillingCity,
       SUM(Total) AS Revenue
FROM Invoice
GROUP BY BillingCountry, BillingCity;
-- Expected: 53 rows

-- My solution (b): revenue per country, with the number of distinct cities
SELECT BillingCountry,
       COUNT(DISTINCT BillingCity) AS [Number of Cities],
       SUM(Total)                  AS Revenue
FROM Invoice
GROUP BY BillingCountry;
-- Expected: 24 rows

-- Q03-15 (Requester: Hiring Manager — Interview / Whiteboard)
-- Write the logical processing order of FROM, WHERE, GROUP BY, HAVING, SELECT,
-- ORDER BY, TOP and explain why a column alias from SELECT cannot be used in WHERE.
-- Logical processing order:
-- 1. FROM -> 2. WHERE -> 3. GROUP BY -> 4. HAVING -> 5. SELECT -> 6. ORDER BY -> 7. TOP
-- Explanation:
-- A column alias defined in SELECT cannot be used in WHERE because WHERE (step 2)
-- is evaluated before SELECT (step 5), so the alias does not exist yet when WHERE runs.
-- ORDER BY, however, can use the alias because it runs after SELECT (step 6).
-- This is why aliases such as Revenue work in ORDER BY in Q03-03.
