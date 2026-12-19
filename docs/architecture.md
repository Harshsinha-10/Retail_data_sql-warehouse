# Retail Data Warehouse: Architecture Documentation

**Project:** Enterprise Retail Sales Data Warehouse  
**Database:** RetailDW  
**Technology:** Microsoft SQL Server  
**Architecture Pattern:** Medallion Architecture (Bronze, Silver, Gold)  
**Data Modeling:** Kimball Dimensional Modeling  
**Project Status:** Development in Progress

---

## 1. Architecture Overview

### 1.1 Project Objective

The objective of this project is to design and implement a scalable Retail Sales Data Warehouse using Microsoft SQL Server.

The warehouse will consolidate data from multiple retail business processes, including:

- Sales transactions
- Customer information
- Product information
- Store information
- Payment transactions
- Inventory movements
- Product returns

The target dataset contains approximately **26.1 million source records**.

The project demonstrates how data engineers ingest, clean, transform, model, and analyze large datasets.

### 1.2 Business Problem

Retail companies generate large amounts of transactional data across different operational systems.

These systems are optimized for daily business operations rather than complex analytical queries.

Common challenges include:

1. Data stored across multiple systems.
2. Duplicate or inconsistent records.
3. Slow reporting queries.
4. Difficulty analyzing historical data.
5. Inconsistent business metrics.
6. Challenges processing millions of records efficiently.

### 1.3 Proposed Solution

Implement a centralized Data Warehouse using the Medallion Architecture.

The solution separates data processing into three primary layers:

- **Bronze:** Raw data ingestion.
- **Silver:** Data cleansing and transformation.
- **Gold:** Business-ready dimensional data.

An additional ETL control schema manages pipeline execution, monitoring, and error tracking.

---

## 2. Architecture Design

### 2.1 Data Flow

The warehouse follows this processing sequence:

1. Source systems provide transactional and master data.
2. SQL Server ingests source records into the Bronze layer.
3. The Silver layer validates, cleans, and standardizes records.
4. The Gold layer organizes data into fact and dimension tables.
5. Power BI consumes Gold-layer data for business reporting.

### 2.2 Architecture Components

| Component | Technology | Responsibility |
|---|---|---|
| Source systems | SQL / CSV | Provide business data |
| Ingestion | SQL Server BULK INSERT | Load large datasets |
| Bronze layer | SQL Server | Preserve source records |
| Silver layer | SQL Server | Clean and validate data |
| Gold layer | SQL Server | Store analytical models |
| ETL control | SQL Server | Track pipeline execution |
| Reporting | Power BI | Visualize business metrics |
| Version control | GitHub | Maintain scripts and documentation |

---

## 3. Bronze Layer Architecture

### Purpose

The Bronze layer stores ingested source data with minimal transformation.

### Why is it required?

Preserving source records allows data engineers to:

- Investigate ingestion failures.
- Reprocess historical data.
- Compare source and transformed records.
- Maintain data lineage.
- Recover from transformation errors.

### Planned Tables

- bronze.Customers
- bronze.Products
- bronze.Stores
- bronze.Sales
- bronze.Payments
- bronze.InventoryMovements
- bronze.Returns

### Ingestion Metadata

Each ingestion process will track:

- BatchID
- SourceFileName
- IngestionTimestamp
- SourceSystem
- LoadStatus
- SourceRecordCount

Metadata may be stored in separate audit tables rather than repeated in every business table.

### Engineering Rules

1. Preserve original source values.
2. Record ingestion metadata.
3. Avoid unnecessary transformations.
4. Support ingestion retries.
5. Track duplicate source deliveries.
6. Preserve information required for replay.

---

## 4. Silver Layer Architecture

### Purpose

The Silver layer contains cleaned, validated, and standardized business data.

### Transformations

The Silver layer will perform:

1. Data type conversion.
2. NULL validation.
3. Duplicate detection.
4. Date standardization.
5. Business-rule validation.
6. Invalid-record quarantine.
7. Source-key standardization.
8. Data quality checks.

### Example

Suppose the Bronze layer contains two records with the same sales transaction identifier.

The Silver layer must apply a documented deduplication rule to determine which record is valid.

Rejected or conflicting records will be preserved for investigation rather than silently discarded.

### Engineering Rules

- Use deterministic transformation rules.
- Maintain source-to-target mappings.
- Preserve data lineage.
- Support repeatable processing.
- Track rejected records and reasons.

---

## 5. Gold Layer Architecture

### Purpose

The Gold layer contains business-ready analytical data organized using dimensional modeling.

### Modeling Approach

We will implement a Star Schema.

### Dimension Tables

- gold.DimCustomer
- gold.DimProduct
- gold.DimStore
- gold.DimDate

### Fact Tables

- gold.FactSales
- gold.FactPayments
- gold.FactReturns
- gold.FactInventoryMovement

### FactSales Grain

Each FactSales record represents one unique sales order line.

This grain is defined before creating the fact table to prevent incorrect aggregations.

### Historical Data

Selected dimensions will use Slowly Changing Dimension Type 2 to preserve historical attribute changes.

### Engineering Rules

1. Define the grain of every fact table.
2. Use surrogate keys for dimensions.
3. Maintain source business keys.
4. Define referential integrity rules.
5. Prevent duplicate business events.
6. Handle unknown and late-arriving dimension members.
7. Preserve required historical information.
8. Document all business measures.

---

## 6. Large-Scale Data Ingestion

### Planned Data Volume

| Source | Target Records |
|---|---:|
| Customers | 500,000 |
| Products | 100,000 |
| Stores | 5,000 |
| Sales | 10,000,000 |
| Payments | 10,000,000 |
| Inventory | 5,000,000 |
| Returns | 500,000 |
| **Total** | **26,105,000** |

These are planned volumes, not completed ingestion results.

### Ingestion Strategy

The initial implementation will evaluate SQL Server BULK INSERT for high-volume loading.

We will compare different batch sizes and measure:

- Total ingestion time
- Rows processed per second
- CPU utilization
- Disk consumption
- Transaction log growth
- Failed and rejected records

### Incremental Processing

After the initial full load, incremental ingestion will process newly created and modified records.

Watermarks or Change Data Capture will be evaluated based on source-system capabilities.

### Failure Recovery

Failed batches must be restartable without creating duplicate warehouse records.

---

## 7. SQL Server Environment

### Environment Verification

| Property | Observed Value |
|---|---|
| Database | RetailDW |
| SQL Server Version | 17.0.1165.4 |
| Edition | Express Edition (64-bit) |
| Product Level | RTM |
| Initial Data File Size | 8 MB |
| Initial Log File Size | 8 MB |
| Initial Total Allocation | 16 MB |
| Available C: Drive Space | 98,308 MB (approximately 96 GiB) |

### Environment Considerations

SQL Server Express has database-size and resource restrictions.

Although the machine has approximately 96 GiB of available disk space, the current SQL Server edition may limit the full-scale implementation.

**Architecture Decision:** Continue initial development using Express Edition and consider Developer Edition for large-scale nonproduction testing.

---

## 8. Data Quality Architecture

The warehouse will implement validation at multiple stages.

### Bronze Validation

- File availability
- File format
- Record counts
- Batch metadata
- Ingestion status

### Silver Validation

- NULL checks
- Duplicate checks
- Data type checks
- Invalid dates
- Invalid monetary values
- Business-rule violations

### Gold Validation

- Primary-key uniqueness
- Foreign-key integrity
- Fact-table grain validation
- Historical dimension consistency
- Financial reconciliation
- KPI consistency

---

## 9. Security Architecture

The warehouse will follow least-privilege access principles.

Planned controls include:

- Role-based database permissions.
- Restricted access to customer information.
- Secure management of credentials.
- Protection of sensitive data.
- Separation of development and production environments.
- Sanitized data and screenshots in GitHub.

---

## 10. Monitoring and Error Handling

The ETL control schema will maintain information about pipeline execution.

### Planned Monitoring Fields

- BatchID
- PipelineName
- StartTime
- EndTime
- ExecutionStatus
- RecordsRead
- RecordsInserted
- RecordsRejected
- ErrorMessage

### Monitoring Objectives

1. Identify failed batches.
2. Track processing duration.
3. Measure ingestion throughput.
4. Detect unexpected record counts.
5. Support troubleshooting and recovery.

---

## 11. Performance Optimization

Performance improvements will be selected based on testing and observed query execution plans.

Areas to evaluate include:

- Bulk ingestion.
- Batch-size optimization.
- Appropriate indexing.
- Columnstore indexes.
- Table partitioning.
- Query execution plans.
- Statistics maintenance.
- Incremental processing.

Performance results will be recorded in the `benchmarks` directory.

---

## 12. Architecture Decisions

| Decision | Reason |
|---|---|
| SQL Server | Learn and implement SQL-based warehouse engineering |
| Medallion Architecture | Separate ingestion, cleansing, and analytical processing |
| Star Schema | Support efficient business reporting |
| Surrogate Keys | Support dimensional relationships and historical versions |
| SCD Type 2 | Preserve selected historical attribute changes |
| Bulk Ingestion | Evaluate efficient processing of large datasets |
| Incremental Loading | Avoid unnecessary full reloads |
| ETL Monitoring | Support troubleshooting and recovery |
| GitHub Documentation | Make the project reproducible and reviewable |

---

## 13. Current Implementation Status

| Component | Status |
|---|---|
| SQL Server environment verification | Completed |
| RetailDW database creation | Completed |
| Bronze, Silver, Gold, and ETL schemas | Reported completed |
| Storage assessment | Completed |
| Source dataset selection | Pending |
| Bronze table implementation | Pending |
| Silver transformations | Pending |
| Gold dimensional modeling | Pending |
| Bulk ingestion | Pending |
| Incremental ETL | Pending |
| Power BI reporting | Pending |

---

## 14. Expected Project Outcome

The completed project should demonstrate the ability to:

- Design an enterprise-style SQL Data Warehouse.
- Process millions of source records.
- Implement Medallion Architecture.
- Build dimensional data models.
- Develop reliable ETL pipelines.
- Implement historical data tracking.
- Validate data accuracy.
- Monitor and optimize pipeline performance.
- Produce analytical reports.
- Maintain professional engineering documentation.

**Note:** The architecture describes the intended solution. Implementation, testing, and performance results will be documented as development progresses.
