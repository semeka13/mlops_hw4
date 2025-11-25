DROP TABLE IF EXISTS transactions_optimized_mv;
DROP TABLE IF EXISTS transactions_optimized;
DROP TABLE IF EXISTS transactions_optimized_queue;

CREATE TABLE transactions_optimized_queue (
    transaction_time String,
    merch String,
    cat_id String,
    amount Float64,
    name_1 String,
    name_2 String,
    gender String,
    street String,
    one_city String,
    us_state String,
    post_code String,
    lat Float64,
    lon Float64,
    population_city Int32,
    jobs String,
    merchant_lat Float64,
    merchant_lon Float64,
    target Int8
) ENGINE = Kafka 
SETTINGS 
    kafka_broker_list = 'kafka:29092',
    kafka_topic_list = 'transactions_topic',
    kafka_group_name = 'transactions_optimized_group',
    kafka_num_consumers = 1,
    kafka_format = 'JSONEachRow';


CREATE TABLE transactions_optimized (
    transaction_time DateTime,
    merch LowCardinality(String) CODEC(ZSTD(3)),
    cat_id LowCardinality(String),
    amount Decimal(10, 2),
    name_1 String,
    name_2 String,
    gender FixedString(1),
    street String CODEC(ZSTD(3)),
    one_city LowCardinality(String) CODEC(ZSTD(3)),
    us_state LowCardinality(String),
    post_code String,
    lat Float64,
    lon Float64,
    population_city Int32,
    jobs LowCardinality(String) CODEC(ZSTD(3)),
    merchant_lat Float64,
    merchant_lon Float64,
    target Int8
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(transaction_time)
ORDER BY (us_state, transaction_time, cat_id)
SETTINGS index_granularity = 8192;

CREATE MATERIALIZED VIEW transactions_optimized_mv TO transactions_optimized AS
SELECT
    parseDateTimeBestEffort(transaction_time) AS transaction_time,
    merch,
    cat_id,
    toDecimal64(amount, 2) AS amount,
    name_1,
    name_2,
    gender,
    street,
    one_city,
    us_state,
    post_code,
    lat,
    lon,
    population_city,
    jobs,
    merchant_lat,
    merchant_lon,
    target
FROM transactions_optimized_queue;
