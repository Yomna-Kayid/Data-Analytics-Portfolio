/* ============================================================
Day 7 - Review (Days 1-6 only)
Database : Chinook (v1.4.5, SQL Server script)
Topics   : SELECT / WHERE / ORDER BY / TOP, aggregates, GROUP BY / HAVING, NULL handling,
           CAST, INNER / LEFT / FULL JOIN, orphan detection, fan-out
============================================================
Schema reference
Customer    (CustomerId, FirstName, LastName, Company, City, State, Country, SupportRepId)
Invoice     (InvoiceId, CustomerId, InvoiceDate, BillingCountry, Total)
InvoiceLine (InvoiceLineId, InvoiceId, TrackId, UnitPrice, Quantity)
Track       (TrackId, Name, AlbumId, GenreId, Composer, Milliseconds, UnitPrice)
Album       (AlbumId, Title, ArtistId)
Artist      (ArtistId, Name)
Genre       (GenreId, Name)
============================================================ */

USE Chinook;
GO

-- ============================================================
-- Section A — Filtering & Sorting Refresh (Days 1-2) [Easy]
-- ============================================================

-- Q07-01 (Requester: Support Manager)
-- List customers from Brazil sorted by LastName: CustomerId, FullName (alias), City, Email.
-- My solution:
SELECT CustomerId,
       FirstName + ' ' + LastName AS FullName,
       City,
       Email
FROM Customer
WHERE Country = 'Brazil'
ORDER BY LastName ASC,
         CustomerId ASC;

-- Expected: 5 rows

-- Q07-02 (Requester: Catalog Manager)
-- Show the 10 longest tracks over 8 minutes: Name, DurationMin (2 decimals).
-- My solution:
SELECT TOP 10
       Name,
       CAST(ROUND(Milliseconds / 60000.0, 2) AS DECIMAL(12, 2)) AS DurationMin
FROM Track
WHERE Milliseconds > 480000
ORDER BY Milliseconds DESC,
         TrackId ASC;

-- Expected: 10 rows | Top DurationMin = 88.12

-- ============================================================
-- Section B — Aggregates & NULL Refresh (Days 3-4) [Easy/Medium]
-- ============================================================

-- Q07-03 (Requester: Finance Analyst)
-- Revenue per BillingCountry for countries with revenue above 30, highest first.
-- My solution:
SELECT BillingCountry,
       SUM(Total) AS Revenue
FROM Invoice
GROUP BY BillingCountry
HAVING SUM(Total) > 30
ORDER BY Revenue DESC;

-- Expected: 24 rows

-- Q07-04 (Requester: Data Quality Lead)
-- Missing-data profile of Customer: total customers, customers missing Company, missing State, missing Fax, and each as a percentage (1 decimal).
-- My solution:
SELECT COUNT(*) AS TotalCustomers,
       COUNT(*) - COUNT(Company) AS MissingCompany,
       COUNT(*) - COUNT(State) AS MissingState,
       COUNT(*) - COUNT(Fax) AS MissingFax,
       CAST(ROUND(100.0 * (COUNT(*) - COUNT(Company)) / COUNT(*), 1) AS DECIMAL(5, 1)) AS MissingCompanyPct,
       CAST(ROUND(100.0 * (COUNT(*) - COUNT(State)) / COUNT(*), 1) AS DECIMAL(5, 1)) AS MissingStatePct,
       CAST(ROUND(100.0 * (COUNT(*) - COUNT(Fax)) / COUNT(*), 1) AS DECIMAL(5, 1)) AS MissingFaxPct
FROM Customer;

-- Expected: TotalCustomers = 59 | MissingCompany = 49 (83.1%) | MissingState = 29 (49.2%) | MissingFax = 47 (79.7%)

-- ============================================================
-- Section C — Joins Refresh (Days 5-6) [Medium]
-- ============================================================

-- Q07-05 (Requester: Settlement Ops)
-- Monthly settlement report for 2024: Month, invoice count, revenue, average ticket.
-- My solution:
SELECT MONTH(i.InvoiceDate) AS Month,
       COUNT(i.InvoiceId) AS InvoiceCount,
       SUM(i.Total) AS Revenue,
       CAST(ROUND(AVG(i.Total), 2) AS DECIMAL(12, 2)) AS AverageTicket
FROM Invoice AS i
WHERE i.InvoiceDate >= '2024-01-01'
  AND i.InvoiceDate < '2025-01-01'
GROUP BY MONTH(i.InvoiceDate)
ORDER BY Month ASC;

-- Expected: 12 rows

-- Q07-06 (Requester: Product Manager)
-- Top 5 genres by revenue (UnitPrice * Quantity): Genre, Units, Revenue.
-- My solution:
SELECT TOP 5
       g.Name AS Genre,
       SUM(il.Quantity) AS Units,
       SUM(il.UnitPrice * il.Quantity) AS Revenue
FROM Genre AS g
INNER JOIN Track AS t
    ON g.GenreId = t.GenreId
INNER JOIN InvoiceLine AS il
    ON t.TrackId = il.TrackId
GROUP BY g.GenreId,
         g.Name
ORDER BY Revenue DESC,
         g.Name ASC;

-- Expected: 5 rows | Top Genre = Rock (Units = 835, Revenue = 826.65); followed by Latin, Metal, Alternative & Punk, TV Shows

-- ============================================================
-- Section D — Mixed Tickets [Hard]
-- ============================================================

-- Q07-07 (Requester: Fraud Analyst)
-- Geo-mismatch report: customers with at least one invoice where BillingCountry <> Customer.Country. Return CustomerId, FullName, mismatching invoices, mismatching amount.
-- My solution:
SELECT c.CustomerId,
       c.FirstName + ' ' + c.LastName AS FullName,
       COUNT(i.InvoiceId) AS MismatchingInvoices,
       SUM(i.Total) AS MismatchingAmount
FROM Customer AS c
INNER JOIN Invoice AS i
    ON c.CustomerId = i.CustomerId
WHERE i.BillingCountry <> c.Country
GROUP BY c.CustomerId,
         c.FirstName,
         c.LastName;

-- Expected: 0 rows

-- Q07-08 (Requester: Head of Retention — Churn)
-- Churned customers: no invoice in the 12 months up to 2025-12-31 (i.e. none on or after 2025-01-01) - include customers who never purchased. Return CustomerId, FullName, LastInvoiceDate.
-- My solution:
SELECT c.CustomerId,
       c.FirstName + ' ' + c.LastName AS FullName,
       MAX(i.InvoiceDate) AS LastInvoiceDate
FROM Customer AS c
LEFT OUTER JOIN Invoice AS i
    ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId,
         c.FirstName,
         c.LastName
HAVING COUNT(i.InvoiceId) = 0
    OR MAX(i.InvoiceDate) < '2025-01-01';

-- Expected: 13 rows

-- Q07-09 (Requester: Risk Manager — Large purchase)
-- Customers whose largest single invoice is more than 3 times their own average invoice and above 10 in absolute value. Return CustomerId, FullName, MaxInvoice, AvgInvoice.
-- My solution:
SELECT c.CustomerId,
       c.FirstName + ' ' + c.LastName AS FullName,
       MAX(i.Total) AS MaxInvoice,
       AVG(i.Total) AS AvgInvoice
FROM Customer AS c
INNER JOIN Invoice AS i
    ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId,
         c.FirstName,
         c.LastName
HAVING MAX(i.Total) > AVG(i.Total) * 3
   AND MAX(i.Total) > 10;

-- Expected: 6 rows

-- ============================================================
-- Section E — Reporting [Medium/Hard]
-- ============================================================

-- Q07-10 (Requester: CFO)
-- One-row dashboard: total revenue, customers who purchased, tracks sold (units), average invoice, number of billing countries.
-- My solution:
-- Revenue from lines (not SUM(Total)) to avoid fan-out after joining InvoiceLine.
SELECT SUM(il.UnitPrice * il.Quantity) AS TotalRevenue,
       COUNT(DISTINCT i.CustomerId) AS CustomersWhoPurchased,
       SUM(il.Quantity) AS TracksSoldUnits,
       CAST(ROUND(SUM(il.UnitPrice * il.Quantity) / COUNT(DISTINCT i.InvoiceId), 2) AS DECIMAL(12, 2)) AS AverageInvoice,
       COUNT(DISTINCT i.BillingCountry) AS BillingCountries
FROM Invoice AS i
INNER JOIN InvoiceLine AS il
    ON i.InvoiceId = il.InvoiceId;

-- Expected: TotalRevenue = 2328.60 | CustomersWhoPurchased = 59 | TracksSoldUnits = 2240 | AverageInvoice = 5.65 | BillingCountries = 24

-- Q07-11 (Requester: Royalties Manager)
-- Per artist: number of albums, number of tracks, and revenue. Keep artists without sales (0 revenue).
-- Be careful of fan-out: use COUNT(DISTINCT ...) where needed and verify the totals.
-- My solution:
SELECT a.Name AS ArtistName,
       COUNT(DISTINCT al.AlbumId) AS NumberOfAlbums,
       COUNT(DISTINCT t.TrackId) AS NumberOfTracks,
       COALESCE(SUM(il.UnitPrice * il.Quantity), 0) AS Revenue
FROM Artist AS a
LEFT OUTER JOIN Album AS al
    ON a.ArtistId = al.ArtistId
LEFT OUTER JOIN Track AS t
    ON al.AlbumId = t.AlbumId
LEFT OUTER JOIN InvoiceLine AS il
    ON t.TrackId = il.TrackId
GROUP BY a.ArtistId,
         a.Name
ORDER BY Revenue DESC;

-- Expected: 275 rows
-- Validation: total revenue = 2328.60 | albums = 347 | tracks = 3503 (confirms fan-out did not inflate counts or sums).

-- ============================================================
-- Section F — Debugging & Interview Questions [Hard]
-- ============================================================

-- Q07-12 (Requester: Senior BI Developer)
-- Find ALL the bugs in this query (there are at least three) and fix it:
--   SELECT c.Country, COUNT(*) AS Customers, SUM(i.Total) AS Revenue
--   FROM Customer c LEFT JOIN Invoice i ON c.CustomerId = i.CustomerId
--   WHERE i.Total > 5
--   GROUP BY c.Country
--   HAVING Revenue > 100
--   ORDER BY Revenue DESC;
-- Diagnosis:
-- 1. HAVING Revenue > 100 fails because HAVING is evaluated before SELECT, so the alias Revenue doesn't exist yet.
-- 2. COUNT(*) counts joined customer-invoice rows (fan-out) instead of distinct customers.
-- 3. WHERE i.Total > 5 filters the right-hand table AFTER the LEFT JOIN, discarding NULL-padded rows and turning the LEFT JOIN into an INNER JOIN.
-- Explanation:
-- Because Customer (1) to Invoice (many) duplicates each customer row once per invoice:
--   - COUNT(*) counts all joined rows (412 here, matching invoice count only because no further 1-to-many table is joined).
--   - COUNT(DISTINCT c.CustomerId) counts unique customers who have at least one invoice (59).
--   - COUNT(DISTINCT i.InvoiceId) counts unique invoices (412 here, and remains accurate even if another 1-to-many table like InvoiceLine is joined later).
-- My solution:
SELECT c.Country,
       COUNT(DISTINCT c.CustomerId) AS Customers,
       COALESCE(SUM(i.Total), 0) AS Revenue
FROM Customer AS c
LEFT OUTER JOIN Invoice AS i
    ON c.CustomerId = i.CustomerId
   AND i.Total > 5
GROUP BY c.Country
HAVING SUM(i.Total) > 100
ORDER BY Revenue DESC;

-- Expected: 5 rows

-- Q07-13 (Requester: Data Lead)
-- Choose the right join type and justify it for each scenario:
-- (a) customers and their invoices for a revenue report;
-- (b) all customers including those who never paid;
-- (c) comparing two copies of a ledger to find rows present in only one.
-- Explanation (a):
-- INNER JOIN — an intentional choice here because customers without invoices do not contribute to revenue, so excluding them keeps the report focused on actual paying customers.
-- Explanation (b):
-- LEFT OUTER JOIN (from Customer to Invoice) — preserves every customer row even when there is no matching invoice (showing NULL or 0 for invoice metrics).
-- Explanation (c):
-- FULL OUTER JOIN (with WHERE a.id IS NULL OR b.id IS NULL) — detects unmatched rows on BOTH sides of the two ledger copies in one query.

-- Q07-14 (Requester: Compliance Officer — NULL recap)
-- Customers whose Country is not in ('Brazil', 'USA', NULL) return zero rows. Explain why and show two correct ways to exclude only Brazil and USA.
-- Diagnosis:
-- SQL rewrites `NOT IN ('Brazil', 'USA', NULL)` as `Country <> 'Brazil' AND Country <> 'USA' AND Country <> NULL`.
-- Because any comparison with NULL evaluates to UNKNOWN, and TRUE AND UNKNOWN = UNKNOWN, WHERE (which keeps only TRUE rows) filters out every row and returns 0 rows.
-- My solution (way 1 — remove NULL and explicitly include NULL countries if desired):
SELECT CustomerId,
       Country
FROM Customer
WHERE Country NOT IN ('Brazil', 'USA')
   OR Country IS NULL;

-- My solution (way 2 — replace NULL before comparing):
SELECT CustomerId,
       Country
FROM Customer
WHERE COALESCE(Country, '') NOT IN ('Brazil', 'USA');

-- Expected: 41 rows
-- Note: Both queries preserve customers whose Country is NULL (whereas plain `NOT IN ('Brazil', 'USA')` would silently drop them).
