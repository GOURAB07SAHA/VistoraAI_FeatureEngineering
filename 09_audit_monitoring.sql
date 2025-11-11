CREATE OR REPLACE TABLE features.feature_audit(
run_id STRING,snapshot_ts TIMESTAMP_NTZ,row_count NUMBER,
run_ts TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),notes STRING);
INSERT INTO features.feature_audit(run_id,snapshot_ts,row_count,notes)
SELECT RANDOM(),snapshot_ts,COUNT(*),'refreshed'
FROM features.user_features_final;
