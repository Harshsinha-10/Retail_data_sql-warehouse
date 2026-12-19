# Retail Data Warehouse | SQL Server

**Status:** In progress. Steps 1-2 reported completed by project owner; Step 3 awaiting verification. No 26-million-row load or benchmark has been performed.

## Purpose
Build a reproducible SQL Server dimensional warehouse for retail sales analytics. Demonstrate large-file ingestion, raw-to-staging validation, star schema modeling, incremental processing, historical dimensions, quality controls, security, and reporting.

## Planned scale (targets, not observed counts)
| Entity | Target rows |
|---|---:|
| Customers | 500,000 |
| Products | 100,000 |
| Stores | 5,000 |
| Sales | 10,000,000 |
| Payments | 10,000,000 |
| Inventory movements | 5,000,000 |
| Returns | 500,000 |
| **Total** | **26,105,000** |

## Architecture
Sources -> Raw landing -> Validated staging -> Integration / SCD -> Dimensional warehouse -> Power BI. Across layers: batch audit, quality, access control, lineage and recovery. See [architecture](docs/architecture.md).

## Prerequisites
- SQL Server and SSMS; project owner currently uses SQL Server Express 17.x. Confirm edition limits and free storage before large-scale tests. Developer Edition is preferable for nonproduction full-scale experimentation.
- Permission to create a database and schemas.
- Do not commit secrets, private source data or real customer information.

## Quick start (current milestone)
1. Connect in SSMS to your SQL Server instance.
2. Execute `sql/01_setup/01_verify_environment.sql` and record edition (redact server identity in public screenshots).
3. Execute `sql/01_setup/02_create_database.sql`.
4. Execute `sql/01_setup/03_create_schemas.sql`.
5. Execute `sql/01_setup/04_verify_schemas.sql`; expect `dw`, `etl`, `raw`, `stg`.
6. Save verification evidence under `screenshots/` after sanitizing hostnames.

**Only these setup scripts are executable so far.** Later folders contain planning READMEs, not fabricated completed pipelines.

## Data provenance
Public source not yet selected. Planned volumes may require labeled synthetic expansion. See [data/README.md](data/README.md).

## Results and limitations
- Database creation: reported done by project owner; not independently inspected.
- Schema verification: pending.
- Ingestion benchmarks: not yet run.
- SQL Server Express resource limits may prevent full-scale loads in one database.

## Documentation
Start with [requirements](docs/requirements.md), [model](docs/data-model.md), [mapping](docs/source-to-target.md), [runbook](docs/runbook.md), [test plan](docs/test-plan.md) and [decisions](docs/decisions.md).

## License
MIT for project code and documentation only. External datasets retain their own licenses.
