USE SCHEMA feat_db.raw;
CREATE OR REPLACE TABLE users(user_id STRING, signup_ts TIMESTAMP_NTZ, country STRING, signup_channel STRING);
CREATE OR REPLACE TABLE transactions(txn_id STRING, user_id STRING, txn_amount FLOAT, txn_ts TIMESTAMP_NTZ, product_cat STRING);
INSERT INTO users VALUES
('u1','2024-12-01 08:12:00','IN','organic'),
('u2','2025-01-15 10:05:00','IN','ads'),
('u3','2025-03-20 14:30:00','US','organic'),
('u4','2025-07-04 09:00:00','UK','referral');
INSERT INTO transactions VALUES
('t1','u1',250,'2025-10-01 12:00:00','books'),
('t2','u1',150,'2025-10-02 13:30:00','books'),
('t3','u2',800,'2025-09-20 18:00:00','electronics'),
('t4','u3',50,'2025-10-03 09:00:00','food'),
('t5','u2',120,'2025-10-05 19:40:00','books'),
('t6','u1',700,'2025-10-07 20:00:00','electronics'),
('t7','u4',30,'2025-10-08 08:20:00','food'),
('t8','u3',200,'2025-09-30 11:10:00','books');
