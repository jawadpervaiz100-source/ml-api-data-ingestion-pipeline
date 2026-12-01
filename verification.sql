SELECT COUNT(*) AS total_requests,
 COUNT(DISTINCT caller_id) AS unique_callers,
 COUNTIF(prediction = 'benign') AS benign_requests,
 COUNTIF(prediction = 'malignant') AS malignant_requests,
 ROUND(AVG(latency_ms), 2) AS avg_latency_ms,
 MIN(latency_ms) AS min_latency_ms,
 MAX(latency_ms) AS max_latency_ms,
 MAX(request_time) AS latest_request
FROM `cloud-computing-project-510701.api_logs.requests`;
