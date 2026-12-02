/* ============================================================
Day 1 — Setup + Basic SELECT
Database : Chinook (v1.4.5, SQL Server script)
Topics   : USE / database context, SELECT ... FROM, column aliases, DISTINCT,
           computed columns, string concatenation
Rules    : Not yet allowed: WHERE, ORDER BY, TOP, GROUP BY / aggregates, JOINs, subqueries.
           Habits: explicit column lists (SELECT * only on tiny lookup tables),
           explicit alias on every computed column, use 60000.0 (not 60000) to convert
           milliseconds to minutes, always verify the result answers the question.
           Save note: Day 7 is a review of Days 1–6 — keep clean, commented versions
           of your solutions.
Assumptions: VAT rate assumed 14% flat; all amounts are in the invoice currency.
============================================================
Schema reference
Customer   (CustomerId, FirstName, LastName, Company, Address, City, State, Country,
            PostalCode, Phone, Fax, Email, SupportRepId)
Employee   (EmployeeId, LastName, FirstName, Title, ReportsTo, BirthDate, HireDate,
            City, State, Country, Email)
Genre      (GenreId, Name)
MediaType  (MediaTypeId, Name)
Track      (TrackId, Name, AlbumId, MediaTypeId, GenreId, Composer, Milliseconds,
            Bytes, UnitPrice)
Invoice    (InvoiceId, CustomerId, InvoiceDate, BillingAddress, BillingCity,
            BillingState, BillingCountry, BillingPostalCode, Total)
============================================================ */

-- ============================================================
-- Section A — Setup & Orientation [Easy]
-- ============================================================

-- Q01-01 (Requester: Data Engineer)
-- Switch to the Chinook database, then return every row and column of Genre,
-- MediaType and Playlist (three separate statements).
-- Note the row count SSMS shows for each result.
-- My solution:
USE Chinook;
GO

SELECT *
FROM Genre;
-- Expected: 25 rows

SELECT *
FROM MediaType;
-- Expected: 5 rows

SELECT *
FROM Playlist;
-- Expected: 18 rows

-- Row counts: Genre = 25, MediaType = 5, Playlist = 18.

-- Q01-02 (Requester: Onboarding Buddy)
-- (a) Return all columns of Employee.
-- (b) Rewrite (a) with an explicit column list: EmployeeId, FirstName, LastName, Title.
-- Compare the two: why is the explicit list better?
-- My solution (a):
SELECT *
FROM Employee;

-- My solution (b):
SELECT EmployeeId,
       FirstName,
       LastName,
       Title
FROM Employee;

-- The explicit list is better because it returns only the columns we care about
-- instead of every column in the table, which reduces I/O and makes the intent clear.

-- ============================================================
-- Section B — Column Selection & Aliases [Easy]
-- ============================================================

-- Q01-03 (Requester: Support Manager)
-- Build a contact list from Customer with columns FirstName, LastName, Email, Country,
-- aliased as [First Name], [Last Name], [Email Address], [Country].
-- My solution:
SELECT FirstName AS [First Name],
       LastName  AS [Last Name],
       Email     AS [Email Address],
       Country   AS [Country]
FROM Customer;

-- Q01-04 (Requester: Catalog Manager)
-- From Track return Name, Composer, UnitPrice aliased as TrackName, Songwriter, ListPrice.
-- Be careful: use AS explicitly for every alias.
-- My solution:
SELECT Name      AS TrackName,
       Composer  AS Songwriter,
       UnitPrice AS ListPrice
FROM Track;

-- ============================================================
-- Section C — Computed Columns [Easy/Medium]
-- ============================================================

-- Q01-05 (Requester: Catalog Ops)
-- For every Track show Name and its duration in minutes rounded to 2 decimals
-- (alias DurationMin). Beware of integer division.
-- My solution:
SELECT Name AS TrackName,
       CAST(ROUND(Milliseconds / 60000.0, 2) AS DECIMAL(12, 2)) AS DurationMin
FROM Track;

-- Q01-06 (Requester: Storage Engineer)
-- For every Track show Name and file size in MB (Bytes / 1048576.0),
-- rounded to 1 decimal (alias SizeMB).
-- My solution:
SELECT Name AS TrackName,
       CAST(ROUND(Bytes / 1048576.0, 1) AS DECIMAL(12, 1)) AS SizeMB
FROM Track;

-- Q01-07 (Requester: Finance Analyst)
-- For every Invoice show InvoiceId, Total, VAT at 14% (alias VatAmount) and
-- Total including VAT (alias TotalInclVat), both rounded to 2 decimals.
-- Hint: Total is NUMERIC(10,2) — check the data type of your result.
-- Note: TotalInclVat is derived from the already-rounded VatAmount so that
-- Total + VatAmount = TotalInclVat exactly (avoids a 1-cent discrepancy).
-- My solution:
SELECT InvoiceId,
       Total,
       CAST(ROUND(Total * 14 / 100, 2) AS DECIMAL(10, 2))               AS VatAmount,
       CAST(Total + CAST(ROUND(Total * 14 / 100, 2) AS DECIMAL(10, 2))
            AS DECIMAL(10, 2))                                          AS TotalInclVat
FROM Invoice;
-- Expected: 412 rows

-- Validation check (must match the row count returned by Q01-07):
SELECT COUNT(*) AS InvoiceCount
FROM Invoice;
-- Expected: 412 — equal to the number of rows returned by Q01-07.

-- ============================================================
-- Section D — DISTINCT [Medium]
-- ============================================================

-- Q01-08 (Requester: Head of Partnerships)
-- Which billing countries have NilePay-style transactions (Invoice)?
-- Return each country once.
-- Note: ORDER BY used for readability only (not part of Day 1 rules).
-- My solution:
SELECT DISTINCT BillingCountry
FROM Invoice
ORDER BY BillingCountry;

-- Q01-09 (Requester: Risk Analyst)
-- (a) Return distinct (BillingCountry, BillingCity) pairs from Invoice.
-- (b) Return distinct BillingCountry only.
-- Compare the row counts of (a) and (b) and explain why they differ.
-- Note: ORDER BY used for readability only (not part of Day 1 rules).
-- My solution (a):
SELECT DISTINCT BillingCountry,
                BillingCity
FROM Invoice
ORDER BY BillingCountry, BillingCity;
-- Expected: 53 rows

-- My solution (b):
SELECT DISTINCT BillingCountry
FROM Invoice
ORDER BY BillingCountry;
-- Expected: 24 rows

-- Comparison:
-- (a) returns 53 rows, (b) returns 24 rows.
-- They differ because (a) returns one row per distinct country/city pair,
-- so a country with several cities appears once per city.

-- ============================================================
-- Section E — String Building [Medium/Hard]
-- ============================================================

-- Q01-10 (Requester: Customer Success Lead)
-- Return CustomerId, FullName (FirstName + ' ' + LastName) and Company.
-- (a) Build FullName with the + operator.
-- (b) Build FullName with CONCAT().
-- (c) Build a label 'FullName - Company' using + and using CONCAT();
--     what happens for customers with no Company?
-- My solution (a):
SELECT CustomerId,
       FirstName + ' ' + LastName AS FullName,
       Company
FROM Customer;

-- My solution (b):
SELECT CustomerId,
       CONCAT(FirstName, ' ', LastName) AS FullName,
       Company
FROM Customer;

-- My solution (c):
SELECT CustomerId,
       FirstName + ' ' + LastName + ' - ' + Company AS Label,
       Company
FROM Customer;

SELECT CustomerId,
       CONCAT(FirstName, ' ', LastName, ' - ', Company) AS Label,
       Company
FROM Customer;

-- Explanation:
-- The + operator returns NULL if any part of the expression is NULL.
-- CONCAT() treats NULL as an empty string, so it returns the customer's name
-- followed by a trailing ' - ' when Company is NULL.

-- Q01-11 (Requester: Compliance Officer)
-- Return a KYC label per customer in the format: LastName, FirstName (Country)
-- — alias KycLabel.
-- My solution:
SELECT LastName + ', ' + FirstName
       + COALESCE(' (' + Country + ')', '') AS KycLabel
FROM Customer;

-- ============================================================
-- Section F — Debugging & Interview Questions [Hard]
-- ============================================================

-- Q01-12 (Requester: Senior BI Developer)
-- A colleague wants CustomerId, FirstName and LastName but the result shows only
-- two columns:
--   SELECT CustomerId FirstName, LastName FROM Customer;
-- Diagnose what happened to column names and fix it.
-- Diagnosis:
-- Missing comma between CustomerId and FirstName.
-- SQL Server interpreted FirstName as an alias for CustomerId,
-- so CustomerId values appeared under the FirstName column header.
-- My solution:
SELECT CustomerId,
       FirstName,
       LastName
FROM Customer;

-- Q01-13 (Requester: Product Manager)
-- A colleague says: "SELECT DISTINCT Country, City, Email FROM Customer gives me
-- unique countries." Is that right? Explain what DISTINCT applies to, and write
-- the query that really returns unique countries.
-- Explanation:
-- DISTINCT applies to the entire combination of selected columns,
-- not to each column individually.
-- To return unique countries, select only Country.
-- Adding Email increases the row count from 24 to 59
-- because customers in the same country and city may have different email addresses.
-- My solution:
SELECT DISTINCT Country
FROM Customer;

SELECT DISTINCT Country,
                City,
                Email
FROM Customer;

-- Q01-14 (Requester: Hiring Manager — Interview)
-- Why is SELECT * discouraged in production views and reports? Give at least three reasons.
-- Explanation:
-- SELECT * is discouraged in production because:
-- 1. It retrieves unnecessary columns, increasing I/O and memory usage.
-- 2. Schema changes may introduce unexpected columns into the result set,
--    silently changing report output.
-- 3. Explicit column selection improves readability and maintainability.
-- 4. SELECT * breaks dependent views and reports when columns change, and it
--    prevents covering-index use.
