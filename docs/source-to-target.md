# Source-to-target mapping (draft)

| Target | Source | Transformation | Validation |
|---|---|---|---|
| FactSales.OrderID | Sales.OrderID | Preserve source key | Not null |
| FactSales.OrderLineID | Sales.OrderLineID | Preserve source key | Unique with SourceSystem and OrderID |
| FactSales.DateKey | Sales.OrderDate | Resolve calendar date | Dimension lookup |
| FactSales.CustomerKey | Sales.CustomerID | Event-time SCD lookup | FK or unknown policy |
| FactSales.ProductKey | Sales.ProductID | Event-time SCD lookup | FK or unknown policy |
| FactSales.NetSalesAmount | Sales.Gross, Discount | Gross minus discount | Reconcile totals |

**Pending:** actual dataset selection, column names, types, currency and source-system semantics. Do not treat this mapping as verified against real source files.
