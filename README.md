# Log export and data engineering — Jawad

Cloud Run prediction-api → Cloud Logging → Log Router sink api-logs-bigquery → cloud_run_logs.run_googleapis_com_stdout → api_logs.flattened_logs → api_logs.requests.

Project: cloud-computing-project-510701. Region: northamerica-northeast2 (Toronto).

## Permissions
The final group presentation lists BigQuery Data Editor, BigQuery Job User, Logs Configuration Writer and Logs Viewer for Jawad. The sink writer requires BigQuery Data Editor on cloud_run_logs only. Dataset IAM was configured through the console after a CLI permission-binding error.

## Reproduction
These are reconstructed implementation files, not a fresh deployment test. Do not run against the shared project without approval. Review existing resources and coordinate with the detection lead before replacing views. Run `bash setup.sh` only if provisioning is needed. Grant the sink writer access as instructed. Generate an authorized API prediction and wait for the raw table to appear. Then, from this folder, run:

```bash
bq --location=northamerica-northeast2 query --use_legacy_sql=false --maximum_bytes_billed=1000000000 < flattened_logs.sql
bq --location=northamerica-northeast2 query --use_legacy_sql=false --maximum_bytes_billed=1000000000 < requests.sql
bq --location=northamerica-northeast2 query --use_legacy_sql=false --maximum_bytes_billed=1000000000 < verification.sql
```

The original api_requests table is partitioned by request_time and clustered by caller_id; the live views read the automatically day-partitioned raw log table instead. Views are logical, not separately partitioned tables. The schema contains 36 fields.

## Verified individual test (30 November 2026)
9 live requests, 1 distinct caller, 8 benign and 1 malignant prediction, average latency 118.88 ms, minimum 73.89 ms, maximum 265.34 ms. Latest request: 2026-11-30 03:23:11 UTC. These are ingestion results, not attack detection results. The group evaluation uses separate detection resources. The observed source IP was link-local; it should not be treated as a verified client IP. Historical bulk loading is not claimed here.

No credentials, raw patient records or API keys are included.

## Implementation evidence (original screenshots)

### 1. Sink writer IAM permission
The logging service account appears under BigQuery Data Editor in the dataset permissions.

![Sink writer IAM permission](screenshots/01-sink-writer-iam.png)

### 2. Logging sink and BigQuery tables
The sink description confirms the destination, caller ID filter and partitioned tables. The table listings show the raw daily-partitioned table and analytical views.

![Sink configuration and BigQuery tables](screenshots/02-sink-and-tables.png)

### 3. First live request and schema verification
The flattened view returns a live prediction, the requests view is replaced successfully, and the schema query confirms 36 columns.

![First live request and 36 columns](screenshots/03-live-row-and-schema.png)

### 4. Final ingestion verification
The aggregate query confirms nine live requests and the latency and prediction statistics reported above.

![Final BigQuery verification](screenshots/04-final-verification.png)

These screenshots document the individual ingestion test, not the separate group attack-detection evaluation. Authentication screenshots are excluded. The images retain project identifiers and Cloud Shell usernames; review before publishing publicly.
