# Architecture

## Logical flow
1. Source SQL/CSV: business transactions and master data.
2. Raw: source payload plus file name, hash, batch ID and arrival time.
3. Staging: parsing, typing, standardization, deduplication and reject quarantine.
4. Transformation: business rules, SCD versioning and event-time dimension lookup.
5. Warehouse: conformed dimensions and separately grained facts.
6. Semantic/reporting: approved measures and Power BI.

## Controls
Orchestration, access control, monitoring, lineage, recovery and deployment are cross-cutting.

## Why separate layers?
Raw preserves evidence for replay. Staging isolates bad inputs. Dimensional tables optimize business analysis and consistent measures. Each layer can be independently tested.

## Scale note
Bulk ingestion, partitioning and indexing will be chosen from measured tests, not assumed upfront.
