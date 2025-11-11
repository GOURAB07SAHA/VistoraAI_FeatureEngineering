CREATE OR REPLACE TABLE feature_store.user_features_wide AS
SELECT user_id AS entity_id,snapshot_ts,total_txn_alltime,total_spend_alltime,avg_txn_amt_alltime,
days_since_last_txn,spend_last_7d,spend_last_30d,txn_count_30d,country_idx,channel_idx,
1 AS feature_version,CURRENT_TIMESTAMP() AS created_at FROM features.user_features_final;
