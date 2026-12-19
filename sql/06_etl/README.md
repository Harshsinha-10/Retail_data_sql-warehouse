# 06_etl

Planned phase. 

Create the ETL Batch Tracking Table

What are we doing?

We're creating a table to track every data ingestion batch.

Why are we doing this?

When we ingest 10 million sales records, we need to know:

Which batch was executed?
When did it start and finish?
How many records were processed?
How many records failed?
Was the batch successful?
What error occurred?

This information is essential for monitoring, troubleshooting, and restarting failed loads
