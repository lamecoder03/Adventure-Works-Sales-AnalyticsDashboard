-- =============================================================================
-- Adventure Works | 01 - Create the database, create the tables, load the CSVs
--
-- Run from the project folder (the folder that contains data/ and sql/):
--     mysql -u root -p --local-infile=1 -e "source sql/01_create_and_load.sql"
-- =============================================================================

-- Allow MySQL to read files from this computer (needed for LOAD DATA LOCAL INFILE)
SET GLOBAL local_infile = 1;

-- Start fresh every time the script runs
DROP DATABASE IF EXISTS adventure_works;
CREATE DATABASE adventure_works;
USE adventure_works;


-- -----------------------------------------------------------------------------
-- 1. Create the tables
--    Lookup tables have a PRIMARY KEY (one row per key).
--    Money columns use DECIMAL because it stores exact values.
-- -----------------------------------------------------------------------------

CREATE TABLE categories (
    ProductCategoryKey INT PRIMARY KEY,
    CategoryName       VARCHAR(50)
);

CREATE TABLE subcategories (
    ProductSubcategoryKey INT PRIMARY KEY,
    SubcategoryName       VARCHAR(50),
    ProductCategoryKey    INT              -- links to categories
);

CREATE TABLE products (
    ProductKey            INT PRIMARY KEY,
    ProductSubcategoryKey INT,             -- links to subcategories
    ProductSKU            VARCHAR(20),
    ProductName           VARCHAR(100),
    ModelName             VARCHAR(100),
    ProductDescription    VARCHAR(300),
    ProductColor          VARCHAR(20),
    ProductSize           VARCHAR(10),
    ProductStyle          VARCHAR(10),
    ProductCost           DECIMAL(10,4),
    ProductPrice          DECIMAL(10,4)
);

CREATE TABLE territories (
    SalesTerritoryKey INT PRIMARY KEY,
    Region            VARCHAR(50),
    Country           VARCHAR(50),
    Continent         VARCHAR(50)
);

-- One row per order line. The sales table has quantities but NO prices:
-- price and cost come from the products table through a JOIN.
CREATE TABLE sales (
    OrderDate     DATE,
    StockDate     DATE,
    OrderNumber   VARCHAR(20),
    ProductKey    INT,                     -- links to products
    CustomerKey   INT,
    TerritoryKey  INT,                     -- links to territories
    OrderLineItem INT,
    OrderQuantity INT
);

CREATE TABLE returns_data (
    ReturnDate     DATE,
    TerritoryKey   INT,
    ProductKey     INT,
    ReturnQuantity INT
);


-- -----------------------------------------------------------------------------
-- 2. Load the CSV files
--    IGNORE 1 LINES skips the header row.
--    The three yearly sales files all go into the same sales table.
-- -----------------------------------------------------------------------------

LOAD DATA LOCAL INFILE 'data/raw/AdventureWorks_Sales_2020.csv'
INTO TABLE sales
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'data/raw/AdventureWorks_Sales_2021.csv'
INTO TABLE sales
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'data/raw/AdventureWorks_Sales_2022.csv'
INTO TABLE sales
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'data/raw/AdventureWorks_Returns.csv'
INTO TABLE returns_data
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'data/raw/AdventureWorks_Products.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'data/raw/AdventureWorks_Product_Subcategories.csv'
INTO TABLE subcategories
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'data/raw/AdventureWorks_Product_Categories.csv'
INTO TABLE categories
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'data/raw/AdventureWorks_Territories.csv'
INTO TABLE territories
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;


-- -----------------------------------------------------------------------------
-- 3. Check that everything loaded
--    Expected: sales 56046, returns_data 1809, products 293,
--              subcategories 37, categories 4, territories 10
-- -----------------------------------------------------------------------------

SELECT 'sales'         AS table_name, COUNT(*) AS row_count FROM sales
UNION ALL
SELECT 'returns_data',  COUNT(*) FROM returns_data
UNION ALL
SELECT 'products',      COUNT(*) FROM products
UNION ALL
SELECT 'subcategories', COUNT(*) FROM subcategories
UNION ALL
SELECT 'categories',    COUNT(*) FROM categories
UNION ALL
SELECT 'territories',   COUNT(*) FROM territories;
