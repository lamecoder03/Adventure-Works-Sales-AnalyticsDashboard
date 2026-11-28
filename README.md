# Adventure Works Sales Analytics Dashboard

**Excel · SQL (MySQL) · Power BI · DAX**

An end-to-end sales analytics project for Adventure Works, a fictional global bicycle retailer.
Raw CSV files are cleaned and prepared in **Excel**, analysed with **MySQL** queries and presented in a
**Power BI** dashboard built with DAX measures.

📄 [View the dashboard (PDF)](Adventure%20Works%20Analysis.pdf)

| Total Revenue | Profit Margin | Total Orders | Return Rate | Period |
|---|---|---|---|---|
| **$24.9M** | **41.97%** | **25,164** | **2.17%** | Jan 2020 – Jun 2022 |

---

## Project flow

```
                       ┌──────────────────────────────────────┐
                  ┌──► │ Excel  (Adventure_Works_Data.xlsx)   │ ──► Power BI
                  │    │ combine, clean, add columns,         │     relationships
 data/raw/*.csv ──┤    │ lookups, data checks, summary        │     8 DAX measures
 (10 files,       │    └──────────────────────────────────────┘     dashboard + map
  56,046 sales    │    ┌──────────────────────────────────────┐
  rows)           └──► │ MySQL  (sql/)                        │
                       │ load tables, analysis queries:       │
                       │ product, category, profit trends     │
                       └──────────────────────────────────────┘
```

| Step | Tool | What was done |
|---|---|---|
| 1 | Excel | Imported the 10 CSV files and combined the 3 yearly sales files into one Sales table (56,046 rows) |
| 2 | Excel | Cleaned the data: checked blanks and duplicates, fixed formats, turned names in CAPITALS into proper case |
| 3 | Excel | Added business columns with formulas: customer `Full_Name`, `Income_Level`, `Is_parent`, `Age`, `Age_groups`; product `Gender_Type`; calendar `Year`, `Month Name`, `Quarter`, … |
| 4 | Excel | Looked up price and cost for every sale (`VLOOKUP`) and calculated Revenue, Cost and Profit |
| 5 | Excel | 10 PASS/FAIL data checks and KPI totals that reconcile with the dashboard; yearly and monthly summary with `SUMIFS` |
| 6 | MySQL | Loaded the CSVs into tables and analysed product, category and profitability trends with `JOIN` and `GROUP BY` |
| 7 | Power BI | Imported the Excel tables, built the relationships, 8 DAX measures and the dashboard |

## Repository structure

```
├── data/raw/                        10 raw CSV source files
├── sql/
│   ├── 01_create_and_load.sql       creates the database and tables, loads the CSVs
│   └── 02_analysis_queries.sql      10 analysis queries
├── Adventure_Works_Data.xlsx        Excel data preparation (start with the Guide sheet)
├── Adventure_Works_Analysis.pbix    Power BI report
└── Adventure Works Analysis.pdf     dashboard export
```

## Excel workbook

Open `Adventure_Works_Data.xlsx` and start with the **Guide** sheet. Blue column headers are the original data;
**green headers are columns added with formulas**, so clicking any green cell shows how it was built.

| Sheet | Rows | Formulas used |
|---|---|---|
| Sales | 56,046 | `YEAR`, `VLOOKUP` (price and cost from Products), Revenue / Cost / Profit |
| Customers | 18,148 | `PROPER(TRIM(...))`, `IF`, nested `IF`, `DATEDIF(..., TODAY(), "Y")` |
| Products | 293 | nested `IF` (Gender_Type) |
| Calendar | 912 | `YEAR`, `MONTH`, `TEXT(date,"mmmm")`, `ROUNDUP`, `DATE`, `WEEKDAY` |
| Returns, Subcategories, Categories, Territories | | original data |
| Checks | | `COUNTA`, `COUNTIF`, `COUNTBLANK`, `SUMPRODUCT`: 10 checks + KPI reconciliation |
| Summary | | `SUMIFS`, `COUNTIFS`, `EOMONTH`, monthly revenue line chart |
| DAX Measures | | the Power BI measures, for reference |

## SQL analysis (MySQL)

`02_analysis_queries.sql` answers the business questions with basic SQL:
`SUM`, `COUNT(DISTINCT)`, `ROUND`, `JOIN` (up to 3 tables), `GROUP BY`, `HAVING`, `ORDER BY`, `LIMIT` and simple subqueries.

| # | Question |
|---|---|
| Q1 | Overall revenue, cost, profit, margin, orders (matches the dashboard) |
| Q2 | Overall return rate |
| Q3 | Revenue, profit and orders by year |
| Q4 | Revenue, profit and margin by category |
| Q5 | Category revenue by year |
| Q6 | Most profitable subcategories |
| Q7 | Low-margin subcategories (`HAVING`) |
| Q8 | Top 10 products by revenue |
| Q9 | Most returned products |
| Q10 | Revenue by continent and country |

The sales table has quantities but no prices, so revenue is always calculated by joining sales to products:
`SUM(s.OrderQuantity * p.ProductPrice)`.

## DAX measures (Power BI)

```DAX
Total_Revenue       = SUMX(Sales_Final, Sales_Final[OrderQuantity] * RELATED('Product Lookup'[ProductPrice]))
Total_cost          = SUMX(Sales_Final, Sales_Final[OrderQuantity] * RELATED('Product Lookup'[ProductCost]))
Profit_Margin       = [Total_Revenue] - [Total_cost]
Profit_Margin_%     = DIVIDE([Profit_Margin], [Total_Revenue])
Total_Orders        = DISTINCTCOUNT(Sales_Final[OrderNumber])
Total_Quantity_Sold = SUM(Sales_Final[OrderQuantity])
Total_Return_Qty    = SUM('Returns Data'[ReturnQuantity])
Return_Rate         = DIVIDE([Total_Return_Qty], [Total_Quantity_Sold])
```

## Key insights

1. **Bikes drive the business**: 94.9% of revenue ($23.6M), while Accessories bring the highest margin (62.8%) and the most orders.
2. **Product-mix shift in 2021**: 2020 sold bikes only. Accessories and Clothing launched in 2021, so orders grew 4x (2,630 → 10,695) while average order value fell from $2,435 to $872.
3. **Strong growth**: 2021 revenue +45.6% YoY. H1 2022 ($9.19M) nearly matched all of 2021 ($9.32M); monthly revenue climbed from ~$0.5M (mid-2021) to $1.83M (Jun 2022).
4. **Top products**: the six Mountain-200 variants are the top 6 sellers (~$1.2M each, 46% margin). Road Bikes are the most profitable subcategory ($4.37M profit).
5. **Returns**: Shorts (4.24%) and Vests (3.65%) have the highest return rates. Road-150 Red, 48 has the highest return rate (4.47%) among the top 10 products.
6. **Markets**: United States (31.9%) and Australia (29.8%) generate over 60% of revenue.
7. **Margin watch**: Jerseys have the lowest margin of any subcategory (28.4%).

## How to run

**MySQL** (8.0+). From the project folder, in PowerShell, cmd or bash:

```bash
mysql -u root -p --local-infile=1 -e "source sql/01_create_and_load.sql"                 # create + load (a few seconds)
mysql -u root -p adventure_works --table -e "source sql/02_analysis_queries.sql"          # run the analysis
```

**Power BI** reads the tables in `Adventure_Works_Data.xlsx`. In *Transform data*, each query's code is replaced with
the matching block below (change the file path to where the workbook is saved):

| Power BI table | Excel table |
|---|---|
| Sales_Final | `Sales` |
| Returns Data | `Returns` |
| Product Lookup | `Products` |
| Product Subcategories Lookup | `Subcategories` |
| Product Categories Lookup | `Categories` |
| Customer Lookup | `Customers` |
| Territory Lookup | `Territories` |
| Calendar Lookup | `Calendar` |

<details>
<summary>Power Query (M) code for the 8 tables</summary>

```powerquery
// Sales_Final  (keeps only the 8 original columns; revenue is calculated by DAX)
let
    Source = Excel.Workbook(File.Contents("C:\path\to\Adventure_Works_Data.xlsx"), null, true),
    Data   = Source{[Item = "Sales", Kind = "Table"]}[Data],
    Keep   = Table.SelectColumns(Data, {"OrderDate", "StockDate", "OrderNumber", "ProductKey",
                 "CustomerKey", "TerritoryKey", "OrderLineItem", "OrderQuantity"}),
    Typed  = Table.TransformColumnTypes(Keep, {{"OrderDate", type date}, {"StockDate", type date},
                 {"OrderNumber", type text}, {"ProductKey", Int64.Type}, {"CustomerKey", Int64.Type},
                 {"TerritoryKey", Int64.Type}, {"OrderLineItem", Int64.Type}, {"OrderQuantity", Int64.Type}})
in
    Typed

// Returns Data
let
    Source = Excel.Workbook(File.Contents("C:\path\to\Adventure_Works_Data.xlsx"), null, true),
    Data   = Source{[Item = "Returns", Kind = "Table"]}[Data],
    Typed  = Table.TransformColumnTypes(Data, {{"ReturnDate", type date}, {"TerritoryKey", Int64.Type},
                 {"ProductKey", Int64.Type}, {"ReturnQuantity", Int64.Type}})
in
    Typed

// Product Lookup
let
    Source = Excel.Workbook(File.Contents("C:\path\to\Adventure_Works_Data.xlsx"), null, true),
    Data   = Source{[Item = "Products", Kind = "Table"]}[Data],
    Typed  = Table.TransformColumnTypes(Data, {{"ProductKey", Int64.Type}, {"ProductSubcategoryKey", Int64.Type},
                 {"ProductSKU", type text}, {"ProductName", type text}, {"ModelName", type text},
                 {"ProductDescription", type text}, {"ProductColor", type text}, {"ProductSize", type text},
                 {"ProductStyle", type text}, {"ProductCost", type number}, {"ProductPrice", type number},
                 {"Gender_Type", type text}})
in
    Typed

// Product Subcategories Lookup
let
    Source = Excel.Workbook(File.Contents("C:\path\to\Adventure_Works_Data.xlsx"), null, true),
    Data   = Source{[Item = "Subcategories", Kind = "Table"]}[Data],
    Typed  = Table.TransformColumnTypes(Data, {{"ProductSubcategoryKey", Int64.Type},
                 {"SubcategoryName", type text}, {"ProductCategoryKey", Int64.Type}})
in
    Typed

// Product Categories Lookup
let
    Source = Excel.Workbook(File.Contents("C:\path\to\Adventure_Works_Data.xlsx"), null, true),
    Data   = Source{[Item = "Categories", Kind = "Table"]}[Data],
    Typed  = Table.TransformColumnTypes(Data, {{"ProductCategoryKey", Int64.Type}, {"CategoryName", type text}})
in
    Typed

// Customer Lookup
let
    Source = Excel.Workbook(File.Contents("C:\path\to\Adventure_Works_Data.xlsx"), null, true),
    Data   = Source{[Item = "Customers", Kind = "Table"]}[Data],
    Typed  = Table.TransformColumnTypes(Data, {{"CustomerKey", Int64.Type}, {"Prefix", type text},
                 {"FirstName", type text}, {"LastName", type text}, {"BirthDate", type date},
                 {"MaritalStatus", type text}, {"Gender", type text}, {"EmailAddress", type text},
                 {"AnnualIncome", Int64.Type}, {"TotalChildren", Int64.Type}, {"EducationLevel", type text},
                 {"Occupation", type text}, {"HomeOwner", type text}, {"Full_Name", type text},
                 {"Is_parent", type text}, {"Income_Level", type text}, {"Age", Int64.Type},
                 {"Age_groups", type text}})
in
    Typed

// Territory Lookup
let
    Source = Excel.Workbook(File.Contents("C:\path\to\Adventure_Works_Data.xlsx"), null, true),
    Data   = Source{[Item = "Territories", Kind = "Table"]}[Data],
    Typed  = Table.TransformColumnTypes(Data, {{"SalesTerritoryKey", Int64.Type}, {"Region", type text},
                 {"Country", type text}, {"Continent", type text}})
in
    Typed

// Calendar Lookup
let
    Source = Excel.Workbook(File.Contents("C:\path\to\Adventure_Works_Data.xlsx"), null, true),
    Data   = Source{[Item = "Calendar", Kind = "Table"]}[Data],
    Typed  = Table.TransformColumnTypes(Data, {{"Date", type date}, {"Year", Int64.Type},
                 {"Month Number", Int64.Type}, {"Month Name", type text}, {"Day Name", type text},
                 {"Quarter", Int64.Type}, {"Start of Quarter", type date}, {"Start of Month", type date},
                 {"Start of Week", type date}})
in
    Typed
```

</details>

The 3 yearly sales queries (*AdventureWorks Sales Data 2020/2021/2022*) are no longer needed, because Excel already
combines them into one Sales table, so they can be deleted.

## Data source

AdventureWorks sample dataset (Maven Analytics), a fictional company. Customer names and emails are synthetic.
