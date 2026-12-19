# Requirements | Phase 1

## Business problem
Retail operations have disconnected sales, customer, product, store, payment and inventory sources. Management needs consistent historical KPIs without querying transactional systems directly.

## Business questions
1. What are monthly net sales and growth?
2. Which products contribute most to revenue and profit?
3. How do discounts affect margin?
4. Which stores and regions lead sales?
5. What is the repeat-purchase rate?
6. How many orders are returned?
7. What are payment success and failure rates?
8. How do inventory movements compare to sales?
9. What is average order value?
10. Which customer segments are growing?

## Nonfunctional requirements (proposed, to validate)
- Target approximately 26.1M source rows; actual source size depends on selection.
- Replay-safe ingestion; audit every batch and quarantine invalid rows.
- Preserve history for selected changing dimensions.
- Protect personal data; do not publish raw production data.
- Record measurable refresh SLA, retention, recovery and performance acceptance criteria after source profiling.

## Acceptance criteria
Every source has provenance; facts have explicit grain; source-target totals reconcile; repeated loads do not duplicate; error handling and restore are tested; setup scripts run in order.
