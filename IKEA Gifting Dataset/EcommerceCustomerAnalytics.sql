create table year_2009_2010(
invoice varchar(50),
StockCode varchar(50),
Description varchar(50),
Quantity int,
InvoiceDate varchar(50),
Price varchar(50),
Customer_ID int,
Country varchar(50)
);

select * from year_2009_2010
limit 5;

CREATE TABLE year_2010_2011
(
invoice varchar(50),
StockCode varchar(50),
Description varchar(50),
Quantity int,
InvoiceDate varchar(50),
Price varchar(50),
Customer_ID int,
Country varchar(50)
);

SELECT COUNT (*) FROM year_2009_2010 AS Rows_2009_2010;
SELECT COUNT (*) FROM year_2010_2011 AS Rows_2010_2011;


select * from year_2009_2010
limit 5;

-- Combine both year and convert types safely 

CREATE TABLE RetailCombined AS

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    TO_TIMESTAMP(InvoiceDate, 'DD/MM/YYYY HH24:MI') AS InvoiceDate,
    CAST(Price AS NUMERIC(10,2)) AS Price,
    Customer_ID,
    Country,
    '2009-2010' AS SourceSheet

FROM year_2009_2010

UNION ALL

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    TO_TIMESTAMP(InvoiceDate, 'DD/MM/YYYY HH24:MI') AS InvoiceDate,
    CAST(Price AS NUMERIC(10,2)) AS Price,
    Customer_ID,
    Country,
    '2010-2011' AS SourceSheet

FROM year_2010_2011;

-- Confirm the conversion worked cleanly

SELECT COUNT(*) AS Total_Rows FROM RetailCombined;
SELECT COUNT(*) AS Failed_Dates FROM RetailCombined WHERE InvoiceDate IS NULL;
SELECT COUNT(*) AS Failed_Prices FROM RetailCombined WHERE Price IS NULL;

-- Check 1 - Missing Customer ID 

SELECT COUNT(*) AS Missing_Customer_ID 
FROM RetailCombined WHERE Customer_ID IS NULL;

-- Check 2 - Negative or Zero Quantity

SELECT COUNT(*) AS Negative_Quantity
FROM RetailCombined WHERE Quantity<=0;

-- Check 3 - Missing Deacription

SELECT COUNT(*) AS Missing_Description
FROM RetailCombined WHERE Description IS NULL;

--Check 4 - Exact Duplicate Rows

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Country,
    Price,
    Customer_ID,
    COUNT(*) AS Duplicate_Count

FROM RetailCombined

GROUP BY
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Country,
    Price,
    Customer_ID

HAVING COUNT(*) > 1;

-- DeDuplicate And produce the final cleaned table 

CREATE TABLE RetailCleaned AS

WITH Deduped AS (

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                Invoice,
                StockCode,
                Description,
                Quantity,
                InvoiceDate,
                Country,
                Price,
                Customer_ID

            ORDER BY ctid
        ) AS RowNum

    FROM RetailCombined
)

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Country,
    Price,
    Customer_ID,
    SourceSheet

FROM Deduped

WHERE RowNum = 1;

-- Verify Cleaned Data
SELECT *
FROM RetailCleaned
LIMIT 10;

SELECT COUNT(*) AS Cleaned_Rows
FROM RetailCleaned;

-- Checking for any duplicates

SELECT
    Invoice,
    StockCode,
    COUNT(*)

FROM RetailCleaned

GROUP BY Invoice, StockCode

HAVING COUNT(*) > 1;
-- Cleaned Result 

SELECT * FROM RetailCleaned;
