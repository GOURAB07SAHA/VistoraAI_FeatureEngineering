USE SCHEMA feat_db.raw;
CREATE OR REPLACE TABLE churn_labels AS
SELECT 'u1' AS user_id,'2025-10-11'::timestamp_ntz AS label_ts,0 AS label UNION ALL
SELECT 'u2','2025-10-11'::timestamp_ntz,1 UNION ALL
SELECT 'u3','2025-10-11'::timestamp_ntz,0 UNION ALL
SELECT 'u4','2025-10-11'::timestamp_ntz,0;
USE SCHEMA feat_db.models;
CREATE OR REPLACE TABLE model_training_set AS
SELECT l.user_id,l.label,f.* FROM raw.churn_labels l
LEFT JOIN feature_store.user_features_wide f ON l.user_id=f.entity_id
WHERE f.snapshot_ts<=l.label_ts;
