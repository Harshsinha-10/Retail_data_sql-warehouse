# Retail Data Warehouse: Architecture Documentation

**Project:** Enterprise Retail Sales Data Warehouse  
**Database:** `RetailDW`  
**Platform:** Microsoft SQL Server 17.0.1165.4, Express Edition (64-bit)  
**Pattern:** Medallion Architecture (Bronze, Silver, Gold)  
**Modeling:** Kimball-style dimensional modeling  
**Status:** In development  
**Document version:** 1.1

> **Scope note:** The 26,105,000 records are a target, not an observed load. Source selection, ingestion, modeling, benchmarks and reporting are not yet completed.

## 1. Purpose and business problem

Retail operations produce sales, payment, customer, product, store, return and inventory records across different systems. Operational databases are designed for transaction processing, while business users need consistent historical analytics without affecting operational workloads.

The project will build a reproducible SQL Server warehouse to answer questions about monthly revenue, product profitability, customer behavior, regional performance, payment outcomes, returns and inventory movement. It is also a portfolio demonstration of ingestion, SQL transformation, dimensional modeling, data quality, operations and reporting.

**Success means:** a repeatable load, traceable source-to-report measures, accurate reconciliation, restart-safe failures, documented SQL and measured performance. Merely creating tables does not constitute completion.

## 2. Logical and physical architecture

### 2.1 Data flow

1. **Sources:** licensed public retail CSVs, optional operational SQL feeds and clearly identified synthetic extensions.
2. **Bronze:** preserve source fields and source delivery metadata with minimal business transformation.
3. **Silver:** type conversion, standardization, validation, deterministic deduplication and reject quarantine.
4. **Gold:** conformed dimensions, transaction-grain facts, SCD history and governed measures.
5. **Reporting:** Power BI semantic model and dashboards reading Gold, not raw transaction files.

Cross-cutting controls: ETL audit, access permissions, lineage, monitoring, reconciliation, retries, backups and deployment.

### 2.2 Physical SQL Server implementation

| Schema | Role | Examples |
|---|---|---|
| `bronze` | Landing/raw records | `bronze.Sales` |
| `silver` | Clean and validated data | `silver.Sales` (planned) |
| `gold` | Dimensional warehouse | `gold.FactSales`, `gold.DimProduct` (planned) |
| `etl` | Pipeline audit and control | `etl.BatchRun` |

**Decision:** start with separate schemas in one database, `RetailDW`, for manageable development and cross-layer SQL transformations. Separate databases or platforms can be considered later for workload isolation. The older `raw`, `stg`, `dw` schema names, if present, are legacy setup artifacts and should not be used in new scripts.

### 2.3 Technology components

| Component | Initial technology | Why |
|---|---|---|
| Source | CSV and/or SQL | Reproducible retail data acquisition |
| Ingestion | T-SQL `BULK INSERT` (to evaluate) | Bulk file loading into SQL Server |
| Storage and transforms | SQL Server | Relational SQL, constraints, stored procedures |
| Scheduling | SQL Server Agent where supported, otherwise external scheduler | Repeatable jobs; Express has feature limitations |
| Analytics | Power BI | Semantic KPIs and visual reporting |
| Versioning | GitHub | Reviewable scripts, docs and evidence |

## 3. Data scope and provenance

| Entity | Target source rows |
|---|---:|
| Customers | 500,000 |
| Products | 100,000 |
| Stores | 5,000 |
| Sales | 10,000,000 |
| Payments | 10,000,000 |
| Inventory movements | 5,000,000 |
| Returns | 500,000 |
| **Total target** | **26,105,000** |

These targets do not imply all rows will fit in SQL Server Express or that the source dataset has already been obtained. Before loading, record the dataset publisher, URL, license, acquisition date, original row counts, column definitions and synthetic expansion method (if any). Never present synthetic records as real transactions. Do not commit millions of rows or restricted customer information to GitHub.

## 4. Bronze layer

### 4.1 Purpose

Bronze preserves ingested source values for replay, source-to-target comparison and debugging. Business attributes are initially stored as `VARCHAR` to retain malformed values for Silver validation. This is a deliberate initial design, subject to source profiling and storage benchmarking.

### 4.2 Current table: `bronze.Sales`

**Grain:** one ingested source row, including possible duplicate deliveries. This differs from Gold's one *unique business order line* grain.

| Column(s) | Role |
|---|---|
| `BronzeSalesID` | `BIGINT IDENTITY` technical primary key |
| `OrderID`, `OrderLineID`, `OrderDate` | Source order identifiers and date text |
| `CustomerID`, `ProductID`, `StoreID` | Source business keys |
| `Quantity`, `UnitPrice`, `DiscountAmount`, `TotalAmount` | Source numeric values preserved as text |
| `SourceFileName`, `BatchID` | Ingestion lineage |
| `IngestionTimestamp` | UTC landing timestamp |

**Current status:** User reported successful creation; record count has not yet been shared. The table definition is a first iteration, not yet validated against a selected source file. For production-ready bulk ingestion, explicitly design how file columns map to metadata columns (e.g., format file, staging import, or controlled post-load update). Do not assume a source CSV can directly populate identity and metadata fields without mapping.

### 4.3 Planned Bronze objects

`bronze.Customers`, `bronze.Products`, `bronze.Stores`, `bronze.Payments`, `bronze.InventoryMovements`, `bronze.Returns`.

### 4.4 Rules

- Preserve source values and original source identifiers.
- Record file identity, source system, batch and ingestion time.
- Avoid silent overwrites and silent loss of rejected source rows.
- Design duplicate-delivery detection and source-file replay before production ingestion.
- Define file encoding, quoting, delimiters, headers and schema evolution behavior.

## 5. Silver layer

Silver converts raw strings into appropriate types, standardizes dates and identifiers, validates amounts, and applies documented deduplication rules. Invalid records go to an auditable reject table with error reason and source lineage. A duplicate source delivery must not be confused with two legitimate order lines.

**Planned validations:** required business keys, date parsing, numeric conversion, quantity/amount rules, source uniqueness, valid reference codes, currency and time-zone consistency. Every transformation will have a source-to-target mapping and a corresponding test.

## 6. Gold dimensional warehouse

### 6.1 Bus matrix and grain

| Business process | Planned fact | Grain |
|---|---|---|
| Sales | `gold.FactSales` | One unique source order line |
| Payments | `gold.FactPayments` | One source payment event |
| Returns | `gold.FactReturns` | One return line/event, to confirm with source |
| Inventory | `gold.FactInventoryMovement` | One stock movement event |

Do not join facts directly on nonunique dimensions when this multiplies measures. Use conformed dimensions or preaggregated measures at compatible grains.

### 6.2 Dimensions

- `gold.DimDate`: calendar day, month, quarter, year and fiscal attributes if required.
- `gold.DimCustomer`: surrogate key, business key and selected customer attributes.
- `gold.DimProduct`: surrogate key, product business key, category and brand.
- `gold.DimStore`: surrogate key, store identifier and geographic hierarchy.

**FactSales measures (proposed):** quantity, gross amount, discount, net sales and cost. Define treatment of tax, returns, cancellations, shipping, currency and cost timing before approving revenue or profit KPIs.

### 6.3 Slowly changing dimensions

| Type | Behavior | Example |
|---|---|---|
| 0 | Preserve original attribute | Original registration date |
| 1 | Overwrite correction | Correct misspelled name |
| 2 | Insert new historical version | Customer region change |

Type 2 rows will use a surrogate key, source business key, `EffectiveFrom`, `EffectiveTo` and `IsCurrent`. For a given business key, effective periods must not overlap, and only one row may be current. Facts must resolve the dimension version valid at the transaction event time. Document handling for unknown and late-arriving dimension members.

## 7. Source-to-target mapping and lineage

`docs/source-to-target.md` will specify source field, target field, source and target types, transformation expression, validation rule, null policy, reject reason and test reference. Its entries remain drafts until the real dataset is selected.

**Lineage chain:** source system/file -> Bronze row and batch -> Silver validated row or rejection -> Gold business event -> Power BI KPI.

Preserve enough keys and batch identifiers to trace Gold facts to source inputs. Maintain file hashes and load manifests when implemented; do not claim they are already captured by the current table.

## 8. Ingestion, incremental processing and recovery

### 8.1 Full load

Start with a file manifest and source profiling. Test 100,000, 1,000,000 and 10,000,000 sales rows as the environment permits. Compare batch sizes rather than assuming 100,000 is optimal. Measure rows/sec, duration, rejects, disk, CPU and transaction-log growth. Ensure the SQL Server service account can read the input files.

### 8.2 Incremental loads

Evaluate source update timestamps, watermarks or CDC where supported. Watermarks advance **only after** data and reconciliation are committed successfully. Handle late arrivals, corrections and backfills without duplicate business facts.

### 8.3 Failure recovery

1. Identify failed batch and source manifest entry.
2. Inspect error and rejected rows.
3. Correct the underlying issue.
4. Replay safely using deterministic business keys and batch state.
5. Verify counts, duplicates and financial totals.
6. Mark successful only after validation.

**Design goal:** idempotent processing, including a forced mid-load interruption and rerun test.

## 9. ETL control and monitoring

**Implemented table:** `etl.BatchRun` (creation and 10 column data types confirmed by user).

| Column | Meaning |
|---|---|
| `BatchID` | Unique execution identifier |
| `PipelineName`, `SourceFileName` | Workload and input |
| `StartTime`, `EndTime` | UTC execution window |
| `ExecutionStatus` | Current run status |
| `RecordsRead`, `RecordsInserted`, `RecordsRejected` | Processing counts |
| `ErrorMessage` | Failure details |

The existing table supports basic auditing. **Not yet implemented:** row-level reject store, file hashes, watermark table, retry count, alerts and orchestration. Define valid status transitions and enforce reconciliation before marking success.

## 10. Data quality and reconciliation

| Layer | Checks |
|---|---|
| Bronze | Input files, headers, counts, ingestion status, batch metadata |
| Silver | Type conversion, nulls, duplicates, date and amount rules, rejects |
| Gold | Unique grain, dimension relationships, SCD ranges, source-to-target financial reconciliation |

Store actual results in `tests/` and `benchmarks/`. Acceptance thresholds for freshness, error rates and financial reconciliation require agreement before production-like runs.

## 11. Security and governance

Use least-privilege SQL roles, separate service identities, protected credentials, restricted customer attributes and retention rules. Never publish sensitive hostnames, source records or secrets in screenshots. Maintain dataset licenses, source ownership and lineage. Define backups and restore objectives before treating the pipeline as operational.

## 12. Performance and capacity

**Observed environment:** SQL Server 17.0.1165.4, Express Edition (64-bit); initial `RetailDW` data file 8 MB, log file 8 MB; C: free space reported as 98,308 MB (approximately 96 GiB). A data-file setting of `UNLIMITED` does **not** override edition limits. The empty result from `sys.dm_os_volume_stats` did not establish disk capacity; `xp_fixeddrives` supplied the free-space reading.

**Decision:** develop initial schema on Express, but evaluate Developer Edition for full-scale nonproduction loading. Verify edition-specific database-size, CPU and memory restrictions before attempting the 26.1M-row target. Test indexes, statistics, columnstore and partitioning only where supported and justified by actual query plans and benchmark measurements. SQL Server Agent availability must also be checked before choosing scheduling technology.

## 13. Architecture decisions

| Decision | Reason | Trade-off / status |
|---|---|---|
| SQL Server | Hands-on T-SQL warehouse development | Express capacity constraints; active |
| One DB, four schemas | Simple separation of responsibilities | Limited isolation; active |
| Bronze/Silver/Gold | Replay, validation and analytics separated | More storage and ETL work; active |
| Star schema | Clear analytical grains and conformed dimensions | Requires careful SCD lookups; planned |
| Type 2 history | Accurate historical attributes | More dimension versions; planned |
| Bulk ingestion | High-volume file loading | Requires mapping and throughput testing; planned |
| ETL audit | Troubleshooting and recovery | Control metadata needs expansion; partially implemented |
| GitHub | Reproducible evidence and review | Must exclude private/large datasets; active |

## 14. Current implementation status

| Component | Status / evidence |
|---|---|
| SQL Server environment | Version and edition returned by user |
| `RetailDW` database | Creation reported successful |
| `bronze`, `silver`, `gold`, `etl` schemas | Creation reported successful |
| Initial file sizes and free disk space | Values returned by user |
| `etl.BatchRun` | Created; 10 column data types verified |
| `bronze.Sales` | Created successfully; record count not yet confirmed |
| Dataset acquisition | Pending |
| Bulk ingestion and benchmarks | Pending |
| Silver transforms and rejects | Pending |
| Gold dimensions/facts and SCD | Pending |
| Incremental orchestration and recovery | Pending |
| Power BI reports | Pending |

## 15. GitHub documentation and next milestone

- `README.md`: purpose, quick start, architecture summary, provenance and actual results.
- `docs/`: requirements, architecture, model, source-to-target, KPI dictionary, runbook, decisions and tests.
- `sql/`: setup, Bronze, Silver, Gold, ETL, validation, reporting and security scripts. Keep filenames and schema names consistent.
- `data/`: provenance instructions and sanitized fixtures, not the full multi-million-row datasets.
- `scripts/`, `tests/`, `benchmarks/`: repeatable generation/loading, assertions and measured performance evidence.

**Next verified milestone:** run `SELECT COUNT_BIG(*) AS TotalRecords FROM bronze.Sales;` and record the result. Then select and profile a real source dataset before finalizing CSV mappings and implementing bulk ingestion.
