CREATE OR REPLACE PROCEDURE models.train_simple_model()
RETURNS STRING
LANGUAGE PYTHON
RUNTIME_VERSION='3.11'
PACKAGES=('snowflake-snowpark-python')
HANDLER='run'
AS
$$
def run(session):
    df=session.table("models.model_training_set").to_pandas()
    if df.shape[0]<2:
        return "Not enough training data"
    X=df.select_dtypes(include=['float64','int64']).fillna(0)
    y=df['label']
    try:
        from sklearn.linear_model import LogisticRegression
        import pickle
        model=LogisticRegression()
        model.fit(X,y)
        model_bytes=pickle.dumps(model)
        session.sql("CREATE OR REPLACE TABLE models.trained_models (model_name STRING,model_blob BINARY,created_at TIMESTAMP_NTZ)").collect()
        session.insert_into("models.trained_models").values([("logreg_v1",model_bytes,session.current_timestamp())]).collect()
        return "Model trained and saved"
    except Exception as e:
        session.create_dataframe(df).write.save_as_table("models.training_data_export",mode="overwrite")
        return f"Saved training data for offline training. Error: {e}"
$$;
