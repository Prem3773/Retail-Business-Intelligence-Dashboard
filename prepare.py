"""Rebuild the SQL and Power BI input tables from UCI's Online Retail.xlsx."""
from pathlib import Path
import sys
import pandas as pd

raw = pd.read_excel(sys.argv[1], dtype={'StockCode':str, 'InvoiceNo':str})
# Use full months only and keep identifiable customers for the repeat-buyer KPI.
s = raw[(raw.Country.isin(['France','Germany','Netherlands'])) &
        (raw.InvoiceDate >= '2011-01-01') & (raw.InvoiceDate < '2011-12-01') &
        (raw.Quantity > 0) & (raw.UnitPrice > 0) & raw.CustomerID.notna() &
        raw.StockCode.str.fullmatch('[0-9]{5}[a-zA-Z]*') &
        ~raw.InvoiceNo.str.startswith('C')].copy()
s['LineID'] = s.index + 1
s['CustomerKey'] = pd.factorize(s.CustomerID, sort=True)[0] + 1
s['ProductKey'] = pd.factorize(s.StockCode, sort=True)[0] + 1
s['OrderDate'] = s.InvoiceDate.dt.strftime('%Y-%m-%d')
s['SalesPence'] = s.Quantity * (s.UnitPrice * 100).round().astype(int)
s['ProductName'] = s.Description.str.strip().str.title()
assert s.groupby('CustomerKey').Country.nunique().max() == 1
assert s.groupby('InvoiceNo').CustomerKey.nunique().max() == 1
assert len(s) == 17348
# Use one product label per code. Historical descriptions can change.
product = s.sort_values(['InvoiceDate','LineID']).drop_duplicates('ProductKey', keep='last')
days = pd.date_range('2011-01-01', '2011-11-30')
calendar = pd.DataFrame({'OrderDate':days.strftime('%Y-%m-%d'), 'YearMonth':days.strftime('%Y-%m')})
out = Path(__file__).parent / 'data'
out.mkdir(exist_ok=True)
calendar.to_csv(out/'DimDate.csv',index=False)
s[['CustomerKey','Country']].drop_duplicates().to_csv(out/'DimCustomer.csv',index=False)
product[['ProductKey','StockCode','ProductName']].to_csv(out/'DimProduct.csv',index=False)
s[['LineID','InvoiceNo','OrderDate','CustomerKey','ProductKey','Quantity',
   'SalesPence']].to_csv(out/'FactSales.csv',index=False)
