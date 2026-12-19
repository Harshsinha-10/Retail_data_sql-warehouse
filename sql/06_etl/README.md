# 06_etl

# ETL Batch Tracking Table (`etl_batch_log`)

## 📋 Overview
**Current Phase:** Planned  
**Objective:** Create a centralized logging table to track every data ingestion batch across our ETL pipelines.

### Why are we doing this?
When ingesting high-volume datasets (such as **10 million+ sales records**), pipeline visibility is critical. Without structured batch logging, silent data drops and partial loads become impossible to diagnose. 

This table answers six essential operational questions for every run:
1. **Identification:** Which batch was executed?
2. **Timing:** When did it start and finish?
3. **Throughput:** How many records were processed?
4. **Data Quality:** How many records failed or were quarantined?
5. **Outcome:** Was the batch successful?
6. **Diagnostics:** What specific error occurred if it failed?

Tracking these metrics enables reliable **monitoring**, rapid **troubleshooting**, and safe **restartability** for failed loads.

---
