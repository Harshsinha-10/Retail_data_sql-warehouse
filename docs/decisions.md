# Architecture decision record

## ADR-001 SQL Server and T-SQL
**Decision:** SQL Server locally for first implementation. **Why:** learn relational ingestion and dimensional warehouse internals. **Trade-off:** Express edition limits may constrain scale. **Status:** accepted for learning; Developer Edition recommended for full-size nonproduction experiments.

## ADR-002 Star schema
**Decision:** Kimball-style conformed dimensions and transaction-grain facts. **Why:** clear measures and BI-friendly model. **Trade-off:** SCD and late-arriving data require extra ETL logic. **Status:** proposed.

## ADR-003 Raw and staging separation
**Decision:** preserve raw inputs and isolate validated staging. **Why:** replay, lineage and auditable rejects. **Trade-off:** additional storage. **Status:** proposed.
