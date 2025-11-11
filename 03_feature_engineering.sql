USE SCHEMA feat_db.features;
SET snapshot_ts='2025-10-10 00:00:00';
CREATE OR REPLACE TABLE user_feature_snapshot AS
SELECT u.user_id, TRY_TO_TIMESTAMP($snapshot_ts) AS snapshot_ts,
COUNT(t.txn_id) AS total_txn_alltime, SUM(t.txn_amount) AS total_spend_alltime,
AVG(t.txn_amount) AS avg_txn_amt_alltime, MAX(t.txn_ts) AS last_txn_ts,
DATEDIFF('day',MAX(t.txn_ts),$snapshot_ts) AS days_since_last_txn,
SUM(CASE WHEN t.txn_ts>=DATEADD('day',-7,$snapshot_ts) THEN t.txn_amount ELSE 0 END) AS spend_last_7d,
SUM(CASE WHEN t.txn_ts>=DATEADD('day',-30,$snapshot_ts) THEN t.txn_amount ELSE 0 END) AS spend_last_30d,
COUNT(DISTINCT CASE WHEN t.txn_ts>=DATEADD('day',-30,$snapshot_ts) THEN t.txn_id END) AS txn_count_30d,
MAX(u.signup_ts) AS signup_ts,u.country,u.signup_channel
FROM raw.users u LEFT JOIN raw.transactions t ON u.user_id=t.user_id
GROUP BY u.user_id,u.country,u.signup_channel;
CREATE OR REPLACE TABLE categorical_mappings AS SELECT DISTINCT country,ROW_NUMBER() OVER(ORDER BY country) AS country_idx FROM raw.users;
CREATE OR REPLACE TABLE channel_mapping AS SELECT DISTINCT signup_channel,ROW_NUMBER() OVER(ORDER BY signup_channel) AS channel_idx FROM raw.users;
CREATE OR REPLACE TABLE user_features_final AS
SELECT f.*,m.country_idx,c.channel_idx FROM user_feature_snapshot f
LEFT JOIN categorical_mappings m ON f.country=m.country
LEFT JOIN channel_mapping c ON f.signup_channel=c.signup_channel;
