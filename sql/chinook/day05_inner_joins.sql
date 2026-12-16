/* ============================================================
Day 5 - INNER JOIN
Database : Chinook (v1.4.5, SQL Server script)
Topics   : INNER JOIN ... ON, table aliases, multi-table joins, join + WHERE,
           join + GROUP BY, ambiguous columns, self join
============================================================
Schema reference
Customer    (CustomerId, FirstName, LastName, Country, SupportRepId)
Employee    (EmployeeId, LastName, FirstName, Title, ReportsTo)
Invoice     (InvoiceId, CustomerId, InvoiceDate, BillingCountry, Total)
InvoiceLine (InvoiceLineId, InvoiceId, TrackId, UnitPrice, Quantity)
Track       (TrackId, Name, AlbumId, GenreId, Milliseconds, UnitPrice)
Album       (AlbumId, Title, ArtistId)
Artist      (ArtistId, Name)
Genre       (GenreId, Name)
============================================================ */

USE Chinook;
GO

-- ============================================================
-- Section A — Two-Table Joins [Easy]
-- ============================================================

-- Q05-01 (Requester: Catalog Manager)
-- List every Track name with its Album title.
-- My solution:
SELECT t.Name AS TrackName,
       a.Title AS AlbumTitle
FROM Track AS t
INNER JOIN Album AS a
    ON t.AlbumId = a.AlbumId;

-- Expected: 3503 rows

-- Q05-02 (Requester: Catalog Manager)
-- List every Album title with its Artist name.
-- My solution:
SELECT al.Title AS AlbumTitle,
       a.Name AS ArtistName
FROM Album AS al
INNER JOIN Artist AS a
    ON al.ArtistId = a.ArtistId;

-- Expected: 347 rows

-- ============================================================
-- Section B — Joins with Filters [Easy/Medium]
-- ============================================================

-- Q05-03 (Requester: Customer Success Lead)
-- List 2025 invoices with the customer's full name and country: InvoiceId, InvoiceDate, FullName, Country, Total.
-- My solution:
SELECT i.InvoiceId,
       i.InvoiceDate,
       c.FirstName + ' ' + c.LastName AS FullName,
       c.Country,
       i.Total
FROM Invoice AS i
INNER JOIN Customer AS c
    ON i.CustomerId = c.CustomerId
WHERE i.InvoiceDate >= '2025-01-01'
  AND i.InvoiceDate < '2026-01-01';

-- Expected: 80 rows

-- Q05-04 (Requester: Head of Partnerships)
-- List the tracks of the genre named 'Jazz': Track Name, Album Title.
-- My solution:
SELECT t.Name AS TrackName,
       a.Title AS AlbumTitle
FROM Track AS t
INNER JOIN Album AS a
    ON t.AlbumId = a.AlbumId
INNER JOIN Genre AS g
    ON t.GenreId = g.GenreId
WHERE g.Name = 'Jazz';

-- Expected: 130 rows

-- ============================================================
-- Section C — Joins + Aggregation [Medium]
-- ============================================================

-- Q05-05 (Requester: Finance Analyst)
-- Top 10 customers by lifetime revenue: CustomerId, FullName, Invoices, Revenue.
-- My solution:
SELECT TOP 10
       c.CustomerId,
       c.FirstName + ' ' + c.LastName AS FullName,
       COUNT(i.InvoiceId) AS Invoices,
       SUM(i.Total) AS Revenue
FROM Customer AS c
INNER JOIN Invoice AS i
    ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId,
         c.FirstName,
         c.LastName
ORDER BY Revenue DESC,
         c.CustomerId ASC;

-- Expected: 10 rows | Top CustomerId = 6 | Invoices = 7 | Revenue = 49.62

-- Q05-06 (Requester: Product Manager)
-- Revenue per genre name using InvoiceLine (UnitPrice * Quantity), highest first.
-- My solution:
SELECT g.Name AS GenreName,
       SUM(il.UnitPrice * il.Quantity) AS Revenue
FROM Genre AS g
INNER JOIN Track AS t
    ON g.GenreId = t.GenreId
INNER JOIN InvoiceLine AS il
    ON t.TrackId = il.TrackId
GROUP BY g.Name
ORDER BY Revenue DESC,
         g.Name ASC;

-- Expected: 24 rows | Top genre = Rock | Revenue = 826.65

-- Q05-07 (Requester: Catalog Manager)
-- Artists with more than 15 tracks in the catalog: Artist Name, number of tracks.
-- My solution:
SELECT a.Name AS ArtistName,
       COUNT(t.TrackId) AS NumberOfTracks
FROM Artist AS a
INNER JOIN Album AS al
    ON a.ArtistId = al.ArtistId
INNER JOIN Track AS t
    ON al.AlbumId = t.AlbumId
GROUP BY a.ArtistId,
         a.Name
HAVING COUNT(t.TrackId) > 15
ORDER BY NumberOfTracks DESC,
         a.Name ASC;

-- Expected: 74 rows

-- ============================================================
-- Section D — Multi-Table Chains [Medium/Hard]
-- ============================================================

-- Q05-08 (Requester: Settlement Manager)
-- Partner payout view: top 10 artists by revenue (InvoiceLine -> Track -> Album -> Artist).
-- Be careful: check that you are summing UnitPrice * Quantity, not Invoice.Total (which would double count).
-- My solution:
SELECT TOP 10
       a.Name AS ArtistName,
       SUM(il.UnitPrice * il.Quantity) AS Revenue
FROM InvoiceLine AS il
INNER JOIN Track AS t
    ON il.TrackId = t.TrackId
INNER JOIN Album AS al
    ON t.AlbumId = al.AlbumId
INNER JOIN Artist AS a
    ON al.ArtistId = a.ArtistId
GROUP BY a.ArtistId,
         a.Name
ORDER BY Revenue DESC,
         a.ArtistId ASC;

-- Expected: 10 rows | Top artist = Iron Maiden | Revenue = 138.60

-- Q05-09 (Requester: Support Manager)
-- For each support rep (Employee), show the rep's full name, number of customers served and number of invoices of those customers.
-- Be careful of fan-out: customers and invoices multiply.
-- My solution:
SELECT e.EmployeeId,
       e.FirstName + ' ' + e.LastName AS FullName,
       COUNT(DISTINCT c.CustomerId) AS NumberOfCustomers,
       COUNT(DISTINCT i.InvoiceId) AS NumberOfInvoices
FROM Employee AS e
INNER JOIN Customer AS c
    ON e.EmployeeId = c.SupportRepId
INNER JOIN Invoice AS i
    ON c.CustomerId = i.CustomerId
GROUP BY e.EmployeeId,
         e.FirstName,
         e.LastName
ORDER BY NumberOfCustomers DESC,
         e.EmployeeId ASC;

-- Expected: 3 rows (21/146, 20/140, 18/126)
-- Note: INNER JOIN excludes the 5 employees who have no customers assigned (we will compare with LEFT JOIN on Day 6).

-- ============================================================
-- Section E — Self Join & Reconciliation [Hard]
-- ============================================================

-- Q05-10 (Requester: HR Business Partner)
-- List each employee with the name of their manager (self join on ReportsTo).
-- Which employee is missing from the INNER JOIN result and why?
-- My solution:
SELECT e.FirstName + ' ' + e.LastName AS EmployeeName,
       m.FirstName + ' ' + m.LastName AS ManagerName
FROM Employee AS e
INNER JOIN Employee AS m
    ON e.ReportsTo = m.EmployeeId;

-- Expected: 7 rows
-- Explanation:
-- With INNER JOIN, the query returns 7 rows instead of 8.
-- Andrew Adams (General Manager) is missing because his ReportsTo column is NULL (he has no manager above him), and NULL does not match any m.EmployeeId.

-- Q05-11 (Requester: Finance Controller — Reconciliation)
-- Find invoices where Invoice.Total does not equal the sum of UnitPrice * Quantity of its lines.
-- If it returns 0 rows, explain what that tells the controller.
-- My solution:
SELECT i.InvoiceId,
       i.Total,
       SUM(il.UnitPrice * il.Quantity) AS LinesTotal
FROM Invoice AS i
INNER JOIN InvoiceLine AS il
    ON i.InvoiceId = il.InvoiceId
GROUP BY i.InvoiceId,
         i.Total
HAVING i.Total <> SUM(il.UnitPrice * il.Quantity);

-- Expected: 0 rows
-- Explanation:
-- Returning 0 rows proves that every invoice that has InvoiceLine rows matches its Invoice.Total (no calculation discrepancies on matched invoices),
-- but it does NOT prove there are no missing lines—INNER JOIN drops any invoice with zero lines before HAVING runs.
-- Note: invoices without lines would be missed; will re-check with LEFT JOIN on Day 6.

-- Q05-12 (Requester: Fraud Analyst)
-- Find invoices where BillingCountry differs from the customer's own Country (geo mismatch): InvoiceId, CustomerId, Country, BillingCountry, Total.
-- My solution:
SELECT i.InvoiceId,
       c.CustomerId,
       c.Country,
       i.BillingCountry,
       i.Total
FROM Invoice AS i
INNER JOIN Customer AS c
    ON i.CustomerId = c.CustomerId
WHERE i.BillingCountry <> c.Country;

-- Expected: 0 rows
-- Explanation:
-- Returning 0 rows means no customer in Chinook was billed from a country different from their profile country—good news for the fraud team, as there are no cross-border billing mismatches to investigate.
-- Note: NULL in either column would silently drop the row (<> returns UNKNOWN); none exist in this data.

-- ============================================================
-- Section F — Debugging & Interview Questions [Hard]
-- ============================================================

-- Q05-13 (Requester: Senior BI Developer)
-- A colleague forgot the ON clause:
--   SELECT c.CustomerId, i.InvoiceId FROM Customer c, Invoice i;
-- Predict the number of rows (customers x invoices), run it to confirm, and fix it.
-- Diagnosis:
-- Omitting the ON clause in `FROM Customer c, Invoice i` creates a Cartesian product (CROSS JOIN), pairing every customer with every invoice.
-- Predicted row count: 59 customers * 412 invoices = 24,308 rows (instead of 412 actual matching rows).
-- Confirmation (Cartesian product — runs only to confirm the row count):
-- Expected: 24308 rows
-- SELECT c.CustomerId,
--        i.InvoiceId
-- FROM Customer AS c,
--      Invoice AS i;

-- My solution (fixed):
SELECT c.CustomerId,
       i.InvoiceId
FROM Customer AS c
INNER JOIN Invoice AS i
    ON c.CustomerId = i.CustomerId;

-- Expected: 412 rows

-- Q05-14 (Requester: Senior BI Developer)
-- This fails with "Ambiguous column name". Explain and fix:
--   SELECT CustomerId, InvoiceId, Total
--   FROM Customer c INNER JOIN Invoice i ON c.CustomerId = i.CustomerId;
-- Diagnosis:
-- Both Customer (c) and Invoice (i) have a column named CustomerId.
-- Writing CustomerId in SELECT without a table alias prefix leaves SQL Server unable to determine which table's column to return.
-- My solution:
SELECT c.CustomerId,
       i.InvoiceId,
       i.Total
FROM Customer AS c
INNER JOIN Invoice AS i
    ON c.CustomerId = i.CustomerId;

-- Expected: 412 rows

-- Q05-15 (Requester: Hiring Manager — Interview)
-- For an INNER JOIN, does a filter in ON give a different result from the same filter in WHERE? Why will this change on Day 6?
-- Explanation:
-- For an INNER JOIN, putting a filter in ON vs. WHERE produces the exact same result, because INNER JOIN only returns rows that match both the join condition and the filter.
-- This changes with outer joins (e.g., LEFT JOIN on Day 6):
--   - A filter on the right table in ON is applied before unmatched left rows are preserved, so those left rows still appear with NULLs for the right table.
--   - The same filter in WHERE is applied after the join and discards those NULL-padded rows, effectively turning the LEFT JOIN back into an INNER JOIN.
