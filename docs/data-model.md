# Dimensional model (design draft)

## FactSales
**Grain:** one source order line, uniquely identified by `(SourceSystem, OrderID, OrderLineID)`. Foreign keys: DateKey, CustomerKey, ProductKey, StoreKey. Measures: Quantity, GrossAmount, DiscountAmount, NetSalesAmount, CostAmount.

## Dimensions
- DimDate: one row per date.
- DimCustomer: surrogate CustomerKey, source CustomerID, selected SCD2 attributes.
- DimProduct: surrogate ProductKey, source ProductID, product hierarchy and SCD policy.
- DimStore: surrogate StoreKey, source StoreID and geography.

## Additional facts
FactPayments, FactReturns and FactInventoryMovement must have their own grains and business keys. Do not directly join facts at incompatible grains.

## Modeling rules
Define business keys, unknown members, SCD2 nonoverlapping effective intervals, late-arriving members, return/cancellation policy, currency, tax and timezone before production loads.
