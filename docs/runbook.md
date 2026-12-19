# Runbook

## Current setup
Execute numbered SQL files in `sql/01_setup` in order in SSMS. Check `RetailDW` ONLINE and exactly four expected schemas.

## Troubleshooting
- CREATE DATABASE permission denied: use authorized instance/login.
- Schema already exists: setup script is idempotent.
- Wrong database: confirm `USE RetailDW` at start of query.
- Insufficient disk or edition limits: stop before bulk loads and review capacity.

## Future ingestion runbook
Record input manifest, batch ID, started/ended timestamps, rows read/rejected/inserted, checksums, retry count and watermark. Validate reconciliation before marking success. Never advance watermark after an unsuccessful load.
