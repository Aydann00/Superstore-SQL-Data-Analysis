# Retail Sales & Profitability Analysis (T-SQL)

## Project Overview
This project focuses on cleaning and analyzing a retail dataset (~10,000 transaction records) using **SQL Server (T-SQL)**. The main goal is to prepare raw sales data for analysis, calculate key profitability metrics, and identify factors affecting profit margins across product categories, regions, and discount levels.

## Tools & SQL Concepts Used
- **Database:** Microsoft SQL Server (SSMS)
- **Data Cleaning:** `DISTINCT`, `TRIM()`, `RIGHT()`, `CAST()`, `ROUND()`, `NULLIF()`
- **Feature Engineering:** `CASE` statements for order status classification and profit margin calculation
- **Data Analysis:** `GROUP BY`, aggregate functions (`SUM`, `COUNT`, `AVG`), Common Table Expressions (`CTE`), and Window Functions (`RANK() OVER`)

## Data Preparation Steps
1. **Deduplication:** Removed duplicate records, bringing the dataset from 9,993 raw rows to **9,975 unique orders**.
2. **Standardization:** Fixed 4-digit US postal codes by restoring leading zeros (`RIGHT('00000' + TRIM(Postal_Code), 5)`) and converted financial text fields into `DECIMAL(10, 2)` and `INT` data types.
3. **New Metrics:** Added `Profit_Margin_Pct` and `Order_Status` (`Profitable`, `Loss`, `Break-Even`) columns to evaluate transaction-level performance.

## Key Findings
- **Overall Performance:** Total sales amounted to **$2,295,230.46** with a net profit of **$286,588.02** (an overall profit margin of **12.49%**).
- **Category Breakdown:** `Technology` (`Copiers` at 37.20% margin and `Phones`) generated the highest net profit, while `Furniture` (`Tables` and `Bookcases`) showed significant losses.
- **Regional Differences:** The `West` region achieved the highest net profit (**$108,256.73**), whereas the `Central` region had the lowest (**$39,655.78**), largely due to **740 loss-making orders**.
- **Discount Impact:** Orders with discounts of **30% or higher** consistently resulted in net losses.

## Practical Recommendations
- **Review Discount Limits:** Keep standard discounts capped at **20%** and require additional review for higher discount tiers.
- **Evaluate Furniture Costs:** Reassess pricing and shipping expenses for `Tables` and `Bookcases`, especially in the `Central` and `East` regions.
- **Product Bundling:** Pair high-margin items like `Paper` (43.39% margin) and `Accessories` with lower-margin products to improve overall basket profitability.

## Query & Results Preview
![SQL Query Results](sql_analysis_results.png)
