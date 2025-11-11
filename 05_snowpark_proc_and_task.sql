CREATE OR REPLACE PROCEDURE features.compute_and_load_user_features(snapshot_ts TIMESTAMP_NTZ)
RETURNS STRING
LANGUAGE PYTHON
RUNTIME_VERSION='3.11'
PACKAGES=('snowflake-snowpark-python')
HANDLER='run'
AS
$$
def run(session, snapshot_ts):
    query = f"""
    CREATE OR REPLACE TABLE features.user_feature_snapshot AS
    SELECT u.user_id,'{snapshot_ts}'::timestamp_ntz AS snapshot_ts,
    COUNT(t.txn_id) AS total_txn_alltime,SUM(t.txn_amount) AS total_spend_alltime,
    AVG(t.txn_amount) AS avg_txn_amt_alltime,MAX(t.txn_ts) AS last_txn_ts,
    DATEDIFF('day',MAX(t.txn_ts),'{snapshot_ts}') AS days_since_last_txn,
    SUM(CASE WHEN t.txn_ts>=DATEADD('day',-7,'{snapshot_ts}') THEN t.txn_amount ELSE 0 END) AS spend_last_7d,
    SUM(CASE WHEN t.txn_ts>=DATEADD('day',-30,'{snapshot_ts}') THEN t.txn_amount ELSE 0 END) AS spend_last_30d,
    COUNT(DISTINCT CASE WHEN t.txn_ts>=DATEADD('day',-30,'{snapshot_ts}') THEN t.txn_id END) AS txn_count_30d,
    MAX(u.signup_ts) AS signup_ts,u.country,u.signup_channel
    FROM raw.users u LEFT JOIN raw.transactions t ON u.user_id=t.user_id
    GROUP BY u.user_id,u.country,u.signup_channel;
    """
    session.sql(query).collect()
    session.sql("""CREATE OR REPLACE TABLE feature_store.user_features_wide AS
    SELECT user_id AS entity_id,snapshot_ts,total_txn_alltime,total_spend_alltime,
    avg_txn_amt_alltime,days_since_last_txn,spend_last_7d,spend_last_30d,txn_count_30d,
    1 AS feature_version,CURRENT_TIMESTAMP() AS created_at FROM features.user_feature_snapshot;""").collect()
    return "ok"
$$;

CREATE OR REPLACE TASK features.refresh_user_features
WAREHOUSE=feat_wh SCHEDULE='USING CRON 0 2 * * * UTC'
AS CALL features.compute_and_load_user_features(CURRENT_TIMESTAMP());
ALTER TASK features.refresh_user_features RESUME;
