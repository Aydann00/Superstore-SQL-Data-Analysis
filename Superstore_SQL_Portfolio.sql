/* ============================================================================
   PROJECT: End-to-End Retail Sales & Profitability Analysis
   AUTHOR: Data Analyst Portfolio
   DATABASE: SQL Server (T-SQL)
============================================================================ */

USE SuperstorePortfolio;
GO

/* ----------------------------------------------------------------------------
   PHASE 1: DATA EXPLORATION & QUALITY CHECK (RAW DATA)
---------------------------------------------------------------------------- */

SELECT COUNT(*) AS Raw_Row_Count 
FROM superstore_raw;

SELECT 
    COUNT(CASE WHEN Sales IS NULL OR Profit IS NULL THEN 1 END) AS Null_Financial_Records,
    COUNT(CASE WHEN LEN(TRIM(Postal_Code)) < 5 THEN 1 END) AS Malformed_Postal_Codes
FROM superstore_raw;


/* ----------------------------------------------------------------------------
   PHASE 2: DATA CLEANING & FEATURE ENGINEERING
   - Removes duplicate transactions (DISTINCT)
   - Restores missing leading zeros in US Postal Codes
   - Standardizes financial columns to DECIMAL(10, 2)
   - Engineers Profit_Margin_Pct and Order_Status columns
---------------------------------------------------------------------------- */

DROP TABLE IF EXISTS superstore_cleaned;
GO

SELECT DISTINCT
    TRIM(Ship_Mode) AS Ship_Mode,
    TRIM(Segment) AS Segment,
    TRIM(Country) AS Country,
    TRIM(City) AS City,
    TRIM(State) AS State,
    RIGHT('00000' + TRIM(Postal_Code), 5) AS Postal_Code,
    TRIM(Region) AS Region,
    TRIM(Category) AS Category,
    TRIM(Sub_Category) AS Sub_Category,
    CAST(ROUND(CAST(Sales AS FLOAT), 2) AS DECIMAL(10, 2)) AS Sales,
    CAST(Quantity AS INT) AS Quantity,
    CAST(ROUND(CAST(Discount AS FLOAT), 2) AS DECIMAL(4, 2)) AS Discount,
    CAST(ROUND(CAST(Profit AS FLOAT), 2) AS DECIMAL(10, 2)) AS Profit,
    CAST(ROUND((CAST(Profit AS FLOAT) / NULLIF(CAST(Sales AS FLOAT), 0)) * 100, 2) AS DECIMAL(10, 2)) AS Profit_Margin_Pct,
    CASE 
        WHEN CAST(Profit AS FLOAT) > 0 THEN 'Profitable'
        WHEN CAST(Profit AS FLOAT) < 0 THEN 'Loss'
        ELSE 'Break-Even'
    END AS Order_Status
INTO superstore_cleaned
FROM superstore_raw
WHERE Sales IS NOT NULL AND Profit IS NOT NULL;
GO

SELECT COUNT(*) AS Cleaned_Row_Count 
FROM superstore_cleaned;


/* ----------------------------------------------------------------------------
   PHASE 3: EXPLORATORY DATA ANALYSIS (BUSINESS QUESTIONS)
---------------------------------------------------------------------------- */

-- Q1: Overall Business KPIs (Total Orders, Sales, Net Profit, Overall Margin)
SELECT 
    COUNT(*) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    CAST(ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS DECIMAL(10, 2)) AS Overall_Margin_Pct
FROM superstore_cleaned;

-- Q2: Category & Sub-Category Profitability Breakdown
SELECT 
    Category,
    Sub_Category,
    COUNT(*) AS Order_Count,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    CAST(ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS DECIMAL(10, 2)) AS Margin_Pct
FROM superstore_cleaned
GROUP BY Category, Sub_Category
ORDER BY Total_Profit DESC;

-- Q3: Regional Sales Performance & Loss-Making Order Distribution
SELECT 
    Region,
    COUNT(*) AS Order_Count,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    COUNT(CASE WHEN Order_Status = 'Loss' THEN 1 END) AS Loss_Orders,
    CAST(ROUND((COUNT(CASE WHEN Order_Status = 'Loss' THEN 1 END) * 100.0) / COUNT(*), 2) AS DECIMAL(5, 2)) AS Loss_Order_Rate_Pct
FROM superstore_cleaned
GROUP BY Region
ORDER BY Total_Profit DESC;

-- Q4: Impact of Discount Tiers on Profit Margins
SELECT 
    Discount,
    COUNT(*) AS Order_Count,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    CAST(ROUND(AVG(Profit_Margin_Pct), 2) AS DECIMAL(10, 2)) AS Avg_Margin_Pct
FROM superstore_cleaned
GROUP BY Discount
ORDER BY Discount ASC;

-- Q5: Top 3 Most Unprofitable Sub-Categories per Region (CTE & Window Function)
WITH RegionalLosses AS (
    SELECT 
        Region,
        Sub_Category,
        SUM(Profit) AS Total_Profit,
        RANK() OVER(PARTITION BY Region ORDER BY SUM(Profit) ASC) AS Loss_Rank
    FROM superstore_cleaned
    GROUP BY Region, Sub_Category
)
SELECT 
    Region, 
    Sub_Category, 
    Total_Profit,
    Loss_Rank
FROM RegionalLosses
WHERE Loss_Rank <= 3 AND Total_Profit < 0;