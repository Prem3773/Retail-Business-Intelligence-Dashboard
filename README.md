# Retail Business Intelligence Dashboard

**Which market should the retailer plan stock for?** The Netherlands generated the most gross sales, but one customer accounted for 98.26% of that total. Germany had more orders and a much wider customer base.

![Offline preview showing gross sales, repeat buyers, monthly sales and products](docs/preview.png)

[Power BI project](powerbi/Retail.pbip) · [DAX measures](powerbi/measures.dax) · [SQL analysis](sql/03_analysis.sql) · [Monthly sales](results/monthly.csv)

For a quick look, download the repository and open **index.html** in a browser. Select the Netherlands, then Germany. The offline preview uses the same data as the Power BI report. The screenshot above is from this preview.

## What changed the recommendation?

| Market | Gross sales | Orders | Customers | Repeat buyers | Largest buyer share |
|---|---:|---:|---:|---:|---:|
| Netherlands | £263,406.84 | 87 | 8 | 5 | 98.26% |
| Germany | £185,266.58 | 397 | 92 | 62 | 7.14% |
| France | £168,822.45 | 342 | 83 | 56 | 10.56% |

The Dutch average order was £3,027.66. Germany averaged £466.67. Before placing a large stock order for the Netherlands, the buyer should ask whether the largest customer intends to reorder. German demand was spread across more customers. No forecasts or savings are assumed.

October led sales at £92,809.90, while November led order volume with 141 invoices. Rabbit Night Light was the top product across these markets with 7,499 units and £14,498.24 in gross sales.

## Open the report

1. In SQL Server Management Studio, create an empty database named **RetailBI** and select it.
2. Run [01_tables.sql](sql/01_tables.sql), [02_load.sql](sql/02_load.sql) and [03_analysis.sql](sql/03_analysis.sql) in order. The first two are one-time setup scripts.
3. Open [Retail.pbip](powerbi/Retail.pbip) in a Windows version of Power BI Desktop that supports [Power BI projects](https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-overview). Keep both adjacent report and semantic model folders in place.
4. The Power Query parameter **ServerName** defaults to `localhost`. If SSMS uses another server, go to Transform data → Edit parameters and enter the same instance name, for example `localhost\SQLEXPRESS`. Sign in with your own database credentials and refresh.
5. With the country slicer cleared, check the four cards against query 1. Expect **£617,495.87**, **826 orders**, **£747.57 average order value** and **183 customers**. Select Germany and compare the result with query 2. Save a local PBIX copy if needed.

## Model and definitions

Each FactSales record is one eligible invoice line. The date, customer and product tables each filter the fact table through a single-direction, one-to-many relationship.

| Dimension | Key | Purpose |
|---|---|---|
| DimDate | OrderDate | Group dates into chronological months |
| DimCustomer | CustomerKey | Compare countries without publishing original customer IDs |
| DimProduct | ProductKey | Keep one label per stock code when descriptions vary |

Power Query selects the required columns, sets date types and trims product labels. The model includes [seven DAX measures](powerbi/measures.dax). Gross sales sum sales pence and divide by 100. Orders count distinct invoices. A repeat buyer has at least two distinct orders within the selection. Largest buyer share divides the biggest individual customer's sales by all selected sales.

**Why count distinct invoices?** The 17,348 rows belong to 826 invoices. Counting rows as orders would give an average line value of about £35.59 instead of an average order of £747.57.

If your Desktop version cannot open PBIP, use Get data → SQL Server to import the four named tables, connect the three keys above and create the measures individually. Use four cards, a Country slicer, monthly revenue by YearMonth and two tables for market and product performance. The supplied PBIP already defines those eight visuals.

## Source and limits

Chen, D. (2015). [Online Retail](https://doi.org/10.24432/C5BW33). UCI Machine Learning Repository, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). These derivatives filter and reshape the original 541,909 lines. The sample covers France, Germany and the Netherlands from January through November 2011. December 2011 is incomplete.

The extract includes identified customers, positive quantities and prices, non-cancellation invoices and merchandise-like stock codes (five digits with optional letters). Codes such as postage are excluded. This is gross merchandise revenue before credits. The three selected markets do not represent the entire business. The latest label per stock code is used for display.

The input CSVs and SQL loader are included. To reproduce the CSVs from the original workbook, install pandas and openpyxl and run `python prepare.py "Online Retail.xlsx"`. The packaged SQL inserts, result previews and HTML are fixed snapshots.

The reporting queries ran in SQLite with the dbo prefix removed. The T-SQL passed Microsoft ScriptDom syntax checks. The project metadata and visual definitions passed Microsoft JSON schema checks. Native SQL Server execution and a Power BI Desktop refresh still need confirmation.
