#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
PROJECT=cloud-computing-project-510701
REGION=northamerica-northeast2
SINK=api-logs-bigquery
# Run only with project owner approval. Existing resources are preserved.
for DATASET in api_logs cloud_run_logs; do
  if ! bq show "$PROJECT:$DATASET" >/dev/null 2>&1; then
    bq --location="$REGION" mk --dataset "$PROJECT:$DATASET"
  fi
done
if ! bq show "$PROJECT:api_logs.api_requests" >/dev/null 2>&1; then
  bq --location="$REGION" mk --table --time_partitioning_field=request_time --clustering_fields=caller_id "$PROJECT:api_logs.api_requests" schema.json
fi
if ! gcloud logging sinks describe "$SINK" --project="$PROJECT" >/dev/null 2>&1; then
  gcloud logging sinks create "$SINK" "bigquery.googleapis.com/projects/$PROJECT/datasets/cloud_run_logs" --project="$PROJECT" --log-filter='resource.type="cloud_run_revision" AND jsonPayload.caller_id:*' --use-partitioned-tables
fi
gcloud logging sinks describe "$SINK" --project="$PROJECT" --format='yaml(destination,filter,writerIdentity,bigqueryOptions)'
echo 'Grant the displayed writer identity BigQuery Data Editor on cloud_run_logs only, via BigQuery dataset Sharing > Permissions.'
echo 'After a live prediction creates the raw table, review and apply the SQL views manually.'
