# Test plan

| Test | Expected result | Status |
|---|---|---|
| Database exists | RetailDW ONLINE | Reported done; evidence pending |
| Schemas exist | raw, stg, dw, etl | Pending verification |
| Replay same batch | No extra fact rows | Not implemented |
| Duplicate order line | Quarantined or deterministically resolved | Not implemented |
| SCD2 changed customer | Old version closed, new current version | Not implemented |
| Missing dimension | Documented unknown/late-arrival handling | Not implemented |
| Source-target reconciliation | Counts and amounts within agreed tolerance | Not implemented |
| Restart interrupted batch | No missing or duplicated events | Not implemented |
| 10M-row load | Timed and measured, no fabricated throughput | Not run |
