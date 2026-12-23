-- 1. A customer can buy several products on one invoice. Count the invoice once.
SELECT COUNT(*) AS SalesLines, COUNT(DISTINCT InvoiceNo) AS Orders,
       COUNT(DISTINCT CustomerKey) AS Customers,
       SUM(SalesPence)/100.0 AS RevenueGBP,
       ROUND(SUM(SalesPence)/100.0 / NULLIF(COUNT(DISTINCT InvoiceNo),0),2) AS AverageOrderGBP
FROM dbo.FactSales;

-- 2. Which market had the highest revenue and which had the most orders?
SELECT c.Country, COUNT(DISTINCT f.InvoiceNo) AS Orders,
       COUNT(DISTINCT f.CustomerKey) AS Customers,
       SUM(f.SalesPence)/100.0 AS RevenueGBP,
       ROUND(SUM(f.SalesPence)/100.0 / NULLIF(COUNT(DISTINCT f.InvoiceNo),0),2) AS AverageOrderGBP
FROM dbo.FactSales AS f
JOIN dbo.DimCustomer AS c ON f.CustomerKey = c.CustomerKey
GROUP BY c.Country ORDER BY RevenueGBP DESC;

-- 3. Compare the sales trend with the line chart in Power BI.
SELECT d.YearMonth, SUM(f.SalesPence)/100.0 AS RevenueGBP,
       COUNT(DISTINCT f.InvoiceNo) AS Orders
FROM dbo.FactSales AS f
JOIN dbo.DimDate AS d ON f.OrderDate = d.OrderDate
GROUP BY d.YearMonth ORDER BY d.YearMonth;

-- 4. How many customers placed at least two orders within the period?
WITH Buyer AS (
    SELECT CustomerKey, COUNT(DISTINCT InvoiceNo) AS Orders, SUM(SalesPence) AS Amount
    FROM dbo.FactSales GROUP BY CustomerKey
)
SELECT c.Country, COUNT(*) AS Customers,
       SUM(CASE WHEN b.Orders >= 2 THEN 1 ELSE 0 END) AS RepeatBuyers,
       ROUND(100.0 * MAX(b.Amount) / NULLIF(SUM(b.Amount),0),2) AS LargestBuyerPct
FROM Buyer AS b JOIN dbo.DimCustomer AS c ON b.CustomerKey = c.CustomerKey
GROUP BY c.Country ORDER BY c.Country;

-- 5. Which products generate the most sales?
SELECT p.StockCode, p.ProductName, SUM(f.Quantity) AS Units,
       SUM(f.SalesPence)/100.0 AS RevenueGBP
FROM dbo.FactSales AS f
JOIN dbo.DimProduct AS p ON f.ProductKey = p.ProductKey
GROUP BY p.ProductKey, p.StockCode, p.ProductName
ORDER BY RevenueGBP DESC, p.StockCode;
