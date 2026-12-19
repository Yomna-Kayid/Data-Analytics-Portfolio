/* ============================================================
Day 6 - LEFT / RIGHT / FULL JOIN + 3-Table Joins + Orphan Detection
Database : Chinook (v1.4.5, SQL Server script)
Topics   : LEFT / RIGHT / FULL OUTER JOIN, anti-join (LEFT JOIN ... IS NULL),
           ON vs WHERE in outer joins, 3-table joins, fan-out, NOT IN + NULL (read-only)
============================================================
Schema reference
Customer     (CustomerId, FirstName, LastName, Country, SupportRepId)
Employee     (EmployeeId, LastName, FirstName, Title, ReportsTo)
Invoice      (InvoiceId, CustomerId, InvoiceDate, Total)
InvoiceLine  (InvoiceLineId, InvoiceId, TrackId, UnitPrice, Quantity)
Track        (TrackId, Name, AlbumId, GenreId, Milliseconds, UnitPrice)
Album        (AlbumId, Title, ArtistId)
Artist       (ArtistId, Name)
Genre        (GenreId, Name)
Playlist     (PlaylistId, Name)
PlaylistTrack(PlaylistId, TrackId)
============================================================ */

USE Chinook;
GO

-- ============================================================
-- Section A — LEFT JOIN Basics [Easy]
-- ============================================================

-- Q06-01 (Requester: Customer Success Lead)
-- List ALL customers with their number of invoices and total revenue (0 when none): CustomerId, FullName, Invoices, Revenue.
-- Be careful: COUNT(i.InvoiceId), not COUNT(*), and COALESCE the SUM.
-- My solution:
SELECT c.CustomerId,
       c.FirstName + ' ' + c.LastName AS FullName,
       COUNT(i.InvoiceId) AS Invoices,
       COALESCE(SUM(i.Total), 0) AS Revenue
FROM Customer AS c
LEFT OUTER JOIN Invoice AS i
    ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId,
         c.FirstName,
         c.LastName;

-- Expected: 59 rows

-- Q06-02 (Requester: Catalog Manager)
-- List ALL artists with their number of albums (0 when none), most albums first.
-- My solution:
SELECT a.Name,
       COUNT(al.AlbumId) AS Albums
FROM Artist AS a
LEFT OUTER JOIN Album AS al
    ON a.ArtistId = al.ArtistId
GROUP BY a.ArtistId,
         a.Name
ORDER BY Albums DESC,
         a.Name ASC;

-- Expected: 275 rows

-- ============================================================
-- Section B — Orphan Detection [Medium]
-- ============================================================

-- Q06-03 (Requester: Data Quality Lead)
-- Find artists that have no albums (orphans). Use LEFT JOIN ... IS NULL.
-- My solution:
SELECT a.Name
FROM Artist AS a
LEFT OUTER JOIN Album AS al
    ON a.ArtistId = al.ArtistId
WHERE al.AlbumId IS NULL;

-- Expected: 71 rows

-- Q06-04 (Requester: Product Manager)
-- Find tracks that appear on no playlist at all: TrackId, Name.
-- My solution:
SELECT t.TrackId,
       t.Name
FROM Track AS t
LEFT OUTER JOIN PlaylistTrack AS pt
    ON t.TrackId = pt.TrackId
WHERE pt.PlaylistId IS NULL;

-- Expected: 0 rows
-- Note: 0 rows means every track in the catalog appears on at least one playlist (no unplaylisted/orphaned tracks).
-- (Also note: Track.AlbumId is nullable, which is why Q06-11 properly uses LEFT OUTER JOIN for Album.)

-- ============================================================
-- Section C — RIGHT / FULL JOIN [Medium]
-- ============================================================

-- Q06-05 (Requester: Data Engineer)
-- Rewrite Q06-02 using RIGHT JOIN so that the result is identical. Verify with row counts.
-- My solution:
SELECT a.Name,
       COUNT(al.AlbumId) AS Albums
FROM Album AS al
RIGHT OUTER JOIN Artist AS a
    ON al.ArtistId = a.ArtistId
GROUP BY a.ArtistId,
         a.Name
ORDER BY Albums DESC,
         a.Name ASC;

-- Expected: 275 rows
-- Note: RIGHT JOIN is simply LEFT JOIN with the two table positions swapped (putting Artist on the right preserves all 275 artists).

-- Q06-06 (Requester: Reconciliation Analyst)
-- With a FULL OUTER JOIN between Genre and Track, return genres with no tracks AND tracks with no genre (both kinds of orphans in one result).
-- Add a column OrphanType ('Genre without tracks' / 'Track without genre') - use CASE only if you already know it; otherwise filter and label with two columns.
-- My solution:
SELECT g.GenreId,
       t.TrackId,
       CASE
           WHEN g.GenreId IS NULL THEN 'Track without genre'
           WHEN t.TrackId IS NULL THEN 'Genre without tracks'
       END AS OrphanType
FROM Genre AS g
FULL OUTER JOIN Track AS t
    ON g.GenreId = t.GenreId
WHERE g.GenreId IS NULL
   OR t.TrackId IS NULL;

-- Expected: 0 rows
-- Note: 0 rows means there are no genres without tracks and no tracks without a genre.

-- ============================================================
-- Section D — Three-Table Joins [Medium/Hard]
-- ============================================================

-- Q06-07 (Requester: Product Manager)
-- Units sold per genre INCLUDING genres with zero sales (Genre -> Track -> InvoiceLine, all LEFT).
-- My solution:
SELECT g.Name AS GenreName,
       COALESCE(SUM(il.Quantity), 0) AS Units
FROM Genre AS g
LEFT OUTER JOIN Track AS t
    ON g.GenreId = t.GenreId
LEFT OUTER JOIN InvoiceLine AS il
    ON t.TrackId = il.TrackId
GROUP BY g.GenreId,
         g.Name
ORDER BY Units DESC,
         g.Name ASC;

-- Expected: 25 rows

-- Q06-08 (Requester: Support Manager)
-- For every Employee (including those with no customers) return the number of DISTINCT customers and total revenue of those customers.
-- Be careful of fan-out: Customer -> Invoice multiplies rows, so use COUNT(DISTINCT ...).
-- My solution:
SELECT e.EmployeeId,
       e.FirstName + ' ' + e.LastName AS Employee,
       COUNT(DISTINCT c.CustomerId) AS Customers,
       CAST(ROUND(COALESCE(SUM(i.Total), 0), 2) AS DECIMAL(12, 2)) AS TotalRevenue
FROM Employee AS e
LEFT OUTER JOIN Customer AS c
    ON e.EmployeeId = c.SupportRepId
LEFT OUTER JOIN Invoice AS i
    ON c.CustomerId = i.CustomerId
GROUP BY e.EmployeeId,
         e.FirstName,
         e.LastName
ORDER BY TotalRevenue DESC;

-- Expected: 8 rows

-- Q06-09 (Requester: Collections Manager — Delinquency angle)
-- Dormant accounts: customers with no invoice at all OR whose last invoice (MAX(InvoiceDate)) is before 2024-01-01. Return CustomerId, FullName, LastInvoiceDate.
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
    OR MAX(i.InvoiceDate) < '2024-01-01';

-- Expected: 0 rows
-- 0 rows: every customer has an invoice dated 2024 or later.

-- ============================================================
-- Section E — Anti-Join Safety [Hard]
-- ============================================================

-- Q06-10 (Requester: Senior BI Developer — NOT IN + NULL, read-only)
-- A colleague wrote this orphan check (you only READ it today):
--   SELECT a.AlbumId, a.Title
--   FROM Album a
--   WHERE a.AlbumId NOT IN (SELECT t.AlbumId FROM Track t);
-- Track.AlbumId is nullable. (a) Explain what happens the day ONE track has AlbumId = NULL.
-- (b) Write the safe LEFT JOIN anti-join version.
-- (c) Tip (optional): test inside BEGIN TRAN ... ROLLBACK by inserting one track with AlbumId NULL.
-- Diagnosis:
-- The moment even one Track row has AlbumId = NULL, the subquery returns a NULL in its list.
-- Because NOT IN compares using AND (`a.AlbumId <> id1 AND a.AlbumId <> id2 AND ... AND a.AlbumId <> NULL`), every comparison against NULL evaluates to UNKNOWN.
-- In three-valued logic, TRUE AND UNKNOWN = UNKNOWN, and WHERE keeps only TRUE rows — so the NOT IN query silently returns 0 rows even when orphaned albums exist.
-- The LEFT OUTER JOIN ... WHERE t.AlbumId IS NULL version is immune to NULLs in Track.AlbumId.
-- My solution (b):
SELECT a.AlbumId,
       a.Title
FROM Album AS a
LEFT OUTER JOIN Track AS t
    ON a.AlbumId = t.AlbumId
WHERE t.AlbumId IS NULL;

-- Expected: 0 rows (no orphaned albums)

-- Q06-11 (Requester: Revenue Manager)
-- Dead inventory: tracks never sold (no InvoiceLine), with their album title and UnitPrice.
-- My solution:
SELECT t.TrackId,
       t.Name AS TrackName,
       a.Title AS AlbumName,
       t.UnitPrice
FROM Track AS t
LEFT OUTER JOIN Album AS a
    ON t.AlbumId = a.AlbumId
LEFT OUTER JOIN InvoiceLine AS il
    ON t.TrackId = il.TrackId
WHERE il.InvoiceLineId IS NULL;

-- Expected: 1519 rows

-- ============================================================
-- Section F — Debugging & Interview Questions [Hard]
-- ============================================================

-- Q06-12 (Requester: Senior BI Developer)
-- The "Invoices in 2025 per customer" report is missing customers with zero invoices:
--   SELECT c.CustomerId, c.LastName, COUNT(i.InvoiceId) AS Invoices2025
--   FROM Customer c LEFT JOIN Invoice i ON c.CustomerId = i.CustomerId
--   WHERE YEAR(i.InvoiceDate) = 2025
--   GROUP BY c.CustomerId, c.LastName;
-- (a) Diagnose. (b) Write the correct version (zeros included).
-- Diagnosis:
-- Filtering the right-hand table (Invoice) in the WHERE clause runs AFTER the LEFT JOIN.
-- Customers with no 2025 invoices have NULL (or earlier years) in i.InvoiceDate, so WHERE removes them and silently turns the LEFT JOIN into an INNER JOIN.
-- My solution (b):
SELECT c.CustomerId,
       c.LastName,
       COUNT(i.InvoiceId) AS Invoices2025
FROM Customer AS c
LEFT OUTER JOIN Invoice AS i
    ON c.CustomerId = i.CustomerId
   AND i.InvoiceDate >= '2025-01-01'
   AND i.InvoiceDate < '2026-01-01'
GROUP BY c.CustomerId,
         c.LastName;

-- Expected: 59 rows (13 customers with 0 invoices in 2025)

-- Q06-13 (Requester: Senior BI Developer)
-- Revenue looks inflated after a 3-table join:
--   SELECT c.CustomerId, SUM(i.Total) AS Revenue
--   FROM Customer c
--   JOIN Invoice i ON c.CustomerId = i.CustomerId
--   JOIN InvoiceLine il ON i.InvoiceId = il.InvoiceId
--   GROUP BY c.CustomerId;
-- Explain the fan-out and write a correct version.
-- Diagnosis:
-- Invoice to InvoiceLine is a 1-to-many relationship. Joining InvoiceLine duplicates each Invoice row once per line item (fan-out).
-- SUM(i.Total) then adds the full invoice total repeatedly for every line on that invoice, severely inflating revenue.
-- My solution:
SELECT c.CustomerId,
       SUM(i.Total) AS Revenue
FROM Customer AS c
INNER JOIN Invoice AS i
    ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId;

-- Expected: 59 rows | Total Revenue = 2328.60
-- (Alternative if InvoiceLine is needed: keep the join and use SUM(il.UnitPrice * il.Quantity) instead of SUM(i.Total).)

-- Q06-14 (Requester: Hiring Manager — Whiteboard)
-- Draw the two-circle diagram for INNER, LEFT, RIGHT, FULL and LEFT-anti joins. Then explain when you would choose FULL OUTER JOIN in a settlement reconciliation between two systems.
-- Explanation:
-- Two-circle (Venn) breakdown for Left Table (A) and Right Table (B):
--   1. INNER JOIN:     Only the overlap (rows matching in BOTH A and B).
--   2. LEFT JOIN:      All of A + matching rows from B (unmatched B = NULL).
--   3. RIGHT JOIN:     All of B + matching rows from A (unmatched A = NULL).
--   4. FULL OUTER:     All of A + all of B + overlap (unmatched side = NULL).
--   5. LEFT-anti JOIN: Only the A-only part (LEFT JOIN ... WHERE B.key IS NULL).
--
-- When to choose FULL OUTER JOIN in settlement reconciliation:
-- When reconciling two independent systems (e.g., internal ledger A vs. bank settlement file B), you must catch ALL three exception types in one pass:
--   1. Recorded in A but missing from B (B.id IS NULL) — e.g., unsettled or dropped payments.
--   2. Recorded in B but missing from A (A.id IS NULL) — e.g., unexpected charges, fees, or unbooked deposits.
--   3. Present in both A and B but with different amounts/statuses (A.amount <> B.amount).
-- Using INNER JOIN would hide missing records on both sides, and LEFT JOIN would silently miss records that exist only in System B.
