# KPI dictionary (draft)

| KPI | Proposed definition | Caveat |
|---|---|---|
| Net sales | SUM(NetSalesAmount) | Return, tax and cancellation policies pending |
| Gross sales | SUM(GrossAmount) | Confirm source definition |
| Discount | SUM(DiscountAmount) | Define allocation per order line |
| Profit | SUM(NetSalesAmount - CostAmount) | Confirm cost timing and returns |
| Profit margin | Profit / NetSalesAmount | Null when denominator zero |
| Average order value | Net sales / distinct valid orders | Avoid double-counting order lines |

Approval by business owner required before reporting.
