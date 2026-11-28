-- =============================================================================
-- Adventure Works | 02 - Analysis queries
-- Product, category and profitability trends using JOINs and aggregate
-- functions (SUM, COUNT, ROUND), GROUP BY, HAVING, ORDER BY and LIMIT.
--
-- Run from the project folder:
--     mysql -u root -p adventure_works --table -e "source sql/02_analysis_queries.sql"
--
-- Key idea: the sales table has no prices, so every revenue calculation
-- JOINs sales to products:   revenue = OrderQuantity * ProductPrice
-- =============================================================================

USE adventure_works;


-- -----------------------------------------------------------------------------
-- Q1. Overall KPIs (these match the Power BI dashboard cards)
--     Expected: revenue 24,914,587 | margin 41.97% | orders 25,164
-- -----------------------------------------------------------------------------
SELECT ROUND(SUM(s.OrderQuantity * p.ProductPrice), 2)                        AS total_revenue,
       ROUND(SUM(s.OrderQuantity * p.ProductCost), 2)                         AS total_cost,
       ROUND(SUM(s.OrderQuantity * (p.ProductPrice - p.ProductCost)), 2)      AS total_profit,
       ROUND(100 * SUM(s.OrderQuantity * (p.ProductPrice - p.ProductCost))
                 / SUM(s.OrderQuantity * p.ProductPrice), 2)                  AS profit_margin_pct,
       COUNT(DISTINCT s.OrderNumber)                                          AS total_orders,
       SUM(s.OrderQuantity)                                                   AS units_sold
FROM sales AS s
JOIN products AS p ON p.ProductKey = s.ProductKey;


-- -----------------------------------------------------------------------------
-- Q2. Overall return rate = units returned / units sold
--     (two simple subqueries, one per table)   Expected: 2.17%
-- -----------------------------------------------------------------------------
SELECT (SELECT SUM(ReturnQuantity) FROM returns_data) AS units_returned,
       (SELECT SUM(OrderQuantity)  FROM sales)        AS units_sold,
       ROUND(100 * (SELECT SUM(ReturnQuantity) FROM returns_data)
                 / (SELECT SUM(OrderQuantity)  FROM sales), 2) AS return_rate_pct;


-- -----------------------------------------------------------------------------
-- Q3. Revenue and profit by year  (2022 has January to June only)
-- -----------------------------------------------------------------------------
SELECT YEAR(s.OrderDate)                                                 AS order_year,
       ROUND(SUM(s.OrderQuantity * p.ProductPrice), 0)                   AS revenue,
       ROUND(SUM(s.OrderQuantity * (p.ProductPrice - p.ProductCost)), 0) AS profit,
       COUNT(DISTINCT s.OrderNumber)                                     AS orders
FROM sales AS s
JOIN products AS p ON p.ProductKey = s.ProductKey
GROUP BY YEAR(s.OrderDate)
ORDER BY order_year;


-- -----------------------------------------------------------------------------
-- Q4. Revenue, profit and margin by category
--     sales -> products -> subcategories -> categories (3 joins)
-- -----------------------------------------------------------------------------
SELECT c.CategoryName,
       ROUND(SUM(s.OrderQuantity * p.ProductPrice), 0)                   AS revenue,
       ROUND(SUM(s.OrderQuantity * (p.ProductPrice - p.ProductCost)), 0) AS profit,
       ROUND(100 * SUM(s.OrderQuantity * (p.ProductPrice - p.ProductCost))
                 / SUM(s.OrderQuantity * p.ProductPrice), 2)             AS margin_pct,
       COUNT(DISTINCT s.OrderNumber)                                     AS orders
FROM sales AS s
JOIN products      AS p  ON p.ProductKey             = s.ProductKey
JOIN subcategories AS sc ON sc.ProductSubcategoryKey = p.ProductSubcategoryKey
JOIN categories    AS c  ON c.ProductCategoryKey     = sc.ProductCategoryKey
GROUP BY c.CategoryName
ORDER BY revenue DESC;


-- -----------------------------------------------------------------------------
-- Q5. Category revenue by year: which categories are growing?
-- -----------------------------------------------------------------------------
SELECT c.CategoryName,
       YEAR(s.OrderDate)                               AS order_year,
       ROUND(SUM(s.OrderQuantity * p.ProductPrice), 0) AS revenue
FROM sales AS s
JOIN products      AS p  ON p.ProductKey             = s.ProductKey
JOIN subcategories AS sc ON sc.ProductSubcategoryKey = p.ProductSubcategoryKey
JOIN categories    AS c  ON c.ProductCategoryKey     = sc.ProductCategoryKey
GROUP BY c.CategoryName, YEAR(s.OrderDate)
ORDER BY c.CategoryName, order_year;


-- -----------------------------------------------------------------------------
-- Q6. Most profitable subcategories
-- -----------------------------------------------------------------------------
SELECT sc.SubcategoryName,
       ROUND(SUM(s.OrderQuantity * p.ProductPrice), 0)                   AS revenue,
       ROUND(SUM(s.OrderQuantity * (p.ProductPrice - p.ProductCost)), 0) AS profit,
       ROUND(100 * SUM(s.OrderQuantity * (p.ProductPrice - p.ProductCost))
                 / SUM(s.OrderQuantity * p.ProductPrice), 2)             AS margin_pct
FROM sales AS s
JOIN products      AS p  ON p.ProductKey             = s.ProductKey
JOIN subcategories AS sc ON sc.ProductSubcategoryKey = p.ProductSubcategoryKey
GROUP BY sc.SubcategoryName
ORDER BY profit DESC;


-- -----------------------------------------------------------------------------
-- Q7. Low-margin subcategories (margin below 40%)
--     HAVING filters groups AFTER they are aggregated; WHERE can't do this.
-- -----------------------------------------------------------------------------
SELECT sc.SubcategoryName,
       ROUND(100 * SUM(s.OrderQuantity * (p.ProductPrice - p.ProductCost))
                 / SUM(s.OrderQuantity * p.ProductPrice), 2) AS margin_pct
FROM sales AS s
JOIN products      AS p  ON p.ProductKey             = s.ProductKey
JOIN subcategories AS sc ON sc.ProductSubcategoryKey = p.ProductSubcategoryKey
GROUP BY sc.SubcategoryName
HAVING margin_pct < 40
ORDER BY margin_pct;


-- -----------------------------------------------------------------------------
-- Q8. Top 10 products by revenue (same list as the dashboard's Top 10 table)
-- -----------------------------------------------------------------------------
SELECT p.ProductName,
       ROUND(SUM(s.OrderQuantity * p.ProductPrice), 0)                   AS revenue,
       ROUND(SUM(s.OrderQuantity * (p.ProductPrice - p.ProductCost)), 0) AS profit,
       COUNT(DISTINCT s.OrderNumber)                                     AS orders
FROM sales AS s
JOIN products AS p ON p.ProductKey = s.ProductKey
GROUP BY p.ProductName
ORDER BY revenue DESC
LIMIT 10;


-- -----------------------------------------------------------------------------
-- Q9. Products returned the most
-- -----------------------------------------------------------------------------
SELECT p.ProductName,
       SUM(r.ReturnQuantity) AS units_returned
FROM returns_data AS r
JOIN products AS p ON p.ProductKey = r.ProductKey
GROUP BY p.ProductName
ORDER BY units_returned DESC
LIMIT 10;


-- -----------------------------------------------------------------------------
-- Q10. Revenue by continent and country
-- -----------------------------------------------------------------------------
SELECT t.Continent,
       t.Country,
       ROUND(SUM(s.OrderQuantity * p.ProductPrice), 0) AS revenue,
       COUNT(DISTINCT s.OrderNumber)                   AS orders
FROM sales AS s
JOIN products    AS p ON p.ProductKey        = s.ProductKey
JOIN territories AS t ON t.SalesTerritoryKey = s.TerritoryKey
GROUP BY t.Continent, t.Country
ORDER BY revenue DESC;
