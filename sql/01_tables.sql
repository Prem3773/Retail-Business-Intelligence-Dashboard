-- Create these tables in a new database named RetailBI.
CREATE TABLE dbo.DimDate (
    OrderDate date PRIMARY KEY,
    YearMonth char(7) NOT NULL
);
CREATE TABLE dbo.DimCustomer (
    CustomerKey int PRIMARY KEY,
    Country nvarchar(40) NOT NULL
);
CREATE TABLE dbo.DimProduct (
    ProductKey int PRIMARY KEY,
    StockCode varchar(25) NOT NULL,
    ProductName nvarchar(150) NOT NULL
);
CREATE TABLE dbo.FactSales (
    LineID int PRIMARY KEY,
    InvoiceNo varchar(20) NOT NULL,
    OrderDate date NOT NULL REFERENCES dbo.DimDate(OrderDate),
    CustomerKey int NOT NULL REFERENCES dbo.DimCustomer(CustomerKey),
    ProductKey int NOT NULL REFERENCES dbo.DimProduct(ProductKey),
    Quantity int NOT NULL CHECK (Quantity > 0),
    SalesPence bigint NOT NULL CHECK (SalesPence > 0)
);
