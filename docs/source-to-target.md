# Source-to-Target Mapping | RetailDW

**Version:** 1.1  
**Status:** Source `sales.csv` header and two sample records inspected; transformations not implemented or validated against full files.  
**Source:** SQLBI Contoso Data Generator V2, `csv-10m.7z` (synthetic data).  
**Database:** `RetailDW` | **Layers:** Bronze -> Silver -> Gold

## 1. Purpose

This document defines how source fields move into the warehouse, including column names, target data types, transformations, quality checks and lineage. Mapping rules remain **proposed** until the complete source data and related files are profiled.

## 2. Source file: `sales.csv`

Observed CSV header:

`OrderKey,LineNumber,OrderDate,DeliveryDate,CustomerKey,StoreKey,ProductKey,Quantity,UnitPrice,NetPrice,UnitCost,CurrencyCode,ExchangeRate`

**Source grain:** one sales order line. Proposed source business key: `(OrderKey, LineNumber)`; uniqueness across the full dataset has **not yet been tested**. `LineNumber` can be `0`, as shown in the sample.

## 3. Source -> Bronze mapping

**Proposed target:** `bronze.ContosoSales` (new table to design). The existing `bronze.Sales` was created against a hypothetical schema and does **not** match this CSV. Do not bulk-insert the file into the existing table as-is.

| CSV source | Proposed Bronze column | Bronze type | Rule / validation |
|---|---|---|---|
| OrderKey | OrderKey | `VARCHAR(50)` | Preserve original text; later require valid key |
| LineNumber | LineNumber | `VARCHAR(50)` | Preserve text, including zero |
| OrderDate | OrderDate | `VARCHAR(50)` | Preserve source date string |
| DeliveryDate | DeliveryDate | `VARCHAR(50)` | Preserve source date string |
| CustomerKey | CustomerKey | `VARCHAR(50)` | Preserve source key |
| StoreKey | StoreKey | `VARCHAR(50)` | Preserve source key |
| ProductKey | ProductKey | `VARCHAR(50)` | Preserve source key |
| Quantity | Quantity | `VARCHAR(50)` | Preserve raw numeric string |
| UnitPrice | UnitPrice | `VARCHAR(50)` | Preserve precision and original text |
| NetPrice | NetPrice | `VARCHAR(50)` | Preserve precision and original text |
| UnitCost | UnitCost | `VARCHAR(50)` | Preserve precision and original text |
| CurrencyCode | CurrencyCode | `VARCHAR(10)` | Preserve currency code |
| ExchangeRate | ExchangeRate | `VARCHAR(50)` | Preserve precision and original text |

**Technical metadata, not present in CSV:** `BronzeSalesID BIGINT IDENTITY`, `BatchID BIGINT`, `SourceFileName VARCHAR(500)`, `IngestionTimestamp DATETIME2` with UTC default, and optionally `SourceSystem`, source row number and file hash. These must be assigned by the ingestion process, not read as CSV fields. Define an explicit CSV-to-table column mapping or a separate file-only landing table before using `BULK INSERT`.

## 4. Bronze -> Silver mapping

**Proposed target:** `silver.ContosoSales`.

| Bronze field | Silver field | Proposed SQL type | Transformation and validation |
|---|---|---|---|
| OrderKey | OrderKey | `BIGINT` | `TRY_CONVERT`; reject missing/invalid |
| LineNumber | LineNumber | `INT` | `TRY_CONVERT`; allow `0`; reject negative/invalid |
| OrderDate | OrderDate | `DATE` | `TRY_CONVERT(DATE, ..., 23)` for ISO source dates |
| DeliveryDate | DeliveryDate | `DATE` | Parse; investigate delivery before order |
| CustomerKey | SourceCustomerKey | `BIGINT` | Convert; check against customer source |
| StoreKey | SourceStoreKey | `INT` | Convert; check against store source |
| ProductKey | SourceProductKey | `INT` | Convert; check against product source |
| Quantity | Quantity | `INT` | Convert; define return/cancellation policy for zero/negative values |
| UnitPrice | UnitPrice | `DECIMAL(19,4)` | Convert; investigate negative/out-of-range values |
| NetPrice | NetPrice | `DECIMAL(19,4)` | Convert; source definition to confirm |
| UnitCost | UnitCost | `DECIMAL(19,4)` | Convert; source definition to confirm |
| CurrencyCode | CurrencyCode | `CHAR(3)` | Trim/uppercase; validate against approved currencies |
| ExchangeRate | ExchangeRate | `DECIMAL(19,8)` | Convert; confirm conversion direction and valid ranges |
| BatchID, BronzeSalesID | BatchID, BronzeSalesID | `BIGINT` | Preserve lineage |

**Quality policy:** quarantine malformed rows with `BronzeSalesID`, batch ID and reason; do not silently drop them. Check `(OrderKey, LineNumber)` duplicates across the entire source and define a deterministic resolution policy. The proposed numeric precision must be tested against actual source maxima and decimal scales.

## 5. Silver -> Gold mapping

**Proposed fact:** `gold.FactSales` at one **unique validated order-line** grain.

| Gold target | Silver source | Transformation / rule | Validation |
|---|---|---|---|
| SourceSystem | Constant/configuration | `ContosoV2` | Not null |
| OrderKey | OrderKey | Preserve degenerate order identifier | Not null |
| LineNumber | LineNumber | Preserve order-line identifier | Unique with SourceSystem and OrderKey |
| OrderDateKey | OrderDate | Lookup `gold.DimDate.DateKey` | Valid dimension or documented unknown policy |
| DeliveryDateKey | DeliveryDate | Second role-playing lookup to `gold.DimDate` | Nullable/unknown policy |
| CustomerKey | SourceCustomerKey | Lookup appropriate `gold.DimCustomer` surrogate key | Event-time SCD lookup if customer is Type 2 |
| StoreKey | SourceStoreKey | Lookup `gold.DimStore` surrogate key | Valid relationship |
| ProductKey | SourceProductKey | Lookup `gold.DimProduct` surrogate key | Event-time SCD lookup if product is Type 2 |
| Quantity | Quantity | Preserve validated units | Business sign/return rules |
| GrossSalesAmount | Quantity, UnitPrice | `Quantity * UnitPrice` | Compare source semantics |
| NetSalesAmount | Quantity, NetPrice | `Quantity * NetPrice` | Reconcile by currency |
| CostAmount | Quantity, UnitCost | `Quantity * UnitCost` | Validate cost definition |
| DiscountAmount | GrossSalesAmount, NetSalesAmount | Gross minus net, **only if** source confirms NetPrice is discounted unit price | Do not assume without validation |
| CurrencyCode | CurrencyCode | Preserve transaction currency | Never sum different currencies without conversion |
| ExchangeRate | ExchangeRate | Preserve or apply using documented direction | Exchange-rate semantics pending |
| BatchID | BatchID | Audit lineage | Must resolve to a valid ETL batch |

**Important key distinction:** `sales.csv.ProductKey`, `CustomerKey` and `StoreKey` are *source identifiers*. A Gold dimension's `ProductKey`, `CustomerKey` or `StoreKey` is a *warehouse surrogate key*. They must not be assumed identical even when names match. The lookup design depends on the headers of `product.csv`, `customer.csv` and `store.csv`, which are not yet inspected.

**Currency rule:** aggregate amounts by `CurrencyCode` until a verified exchange-rate direction and reporting-currency policy are documented. Use appropriate decimal precision and round only at defined business boundaries.

## 6. Related source files and relationship discovery

Extracted files observed: `date.csv`, `customer.csv`, `orderrows.csv`, `orders.csv`, `sales.csv`, `currencyexchange.csv`, `product.csv`, `store.csv`.

**Proposed relationships to verify:** `sales.CustomerKey` -> `customer` key; `sales.ProductKey` -> `product` key; `sales.StoreKey` -> `store` key; `sales.OrderKey` -> `orders` key. Do not create foreign keys or SCD lookups until the actual headers and uniqueness of these related files are checked. Determine whether `orderrows.csv` and `sales.csv` contain overlapping business events before combining them.

## 7. Data quality and acceptance tests

| Test ID | Check | Expected result | Status |
|---|---|---|---|
| STT-001 | CSV header matches 13 expected fields | Exact column list | Passed for first line |
| STT-002 | `(OrderKey, LineNumber)` unique | No unexplained duplicates | Pending full profile |
| STT-003 | Date/numeric conversions | All invalid values quarantined | Pending |
| STT-004 | Source-to-Bronze row reconciliation | Input = accepted + rejected per batch | Pending |
| STT-005 | Dimension key lookup | All facts resolved or handled by approved unknown policy | Pending |
| STT-006 | Revenue/cost reconciliation | Totals match approved formulas and currency policy | Pending |
| STT-007 | Idempotent replay | No duplicate business fact rows | Pending |

## 8. Open decisions

1. Profile related CSV headers, counts, keys, nulls and duplicates.
2. Confirm whether `NetPrice` represents net unit selling price and whether `UnitCost` is in transaction currency.
3. Confirm `ExchangeRate` conversion direction and target reporting currency.
4. Decide return/negative-quantity and cancellation treatment.
5. Choose source-specific Bronze table name and safe migration approach; do not drop existing `bronze.Sales` without reviewing its data.
6. Define the file import mechanism that maps 13 source columns and separately populates technical metadata.
7. Benchmark database capacity and loading strategy on SQL Server Express before the full 10M-order load.

## 9. Implementation status and next action

**Completed:** source archive extracted; `sales.csv` header and two example rows inspected; `etl.BatchRun` and earlier `bronze.Sales` created.  
**Not completed:** actual Contoso Bronze table, full source profiling, Silver/Gold transformations, source-to-target reconciliation, large-scale ingestion.

**Next action:** inspect the first three lines of `product.csv` and verify how `ProductKey` relates to `sales.csv.ProductKey`. Repeat for customer, store and order files before finalizing table DDL.
