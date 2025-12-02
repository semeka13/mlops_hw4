{{
    config(
        materialized='table',
        tags=['marts']
    )
}}

WITH src AS (
    SELECT * FROM {{ ref('stg_transactions') }}
)

SELECT
    merchant_name,

    count(*) AS total_transactions,
    countIf(is_fraud = 1) AS fraud_count,
    (countIf(is_fraud = 1) / count(*)) * 100 AS fraud_rate,

    sum(amount) AS total_revenue,
    sumIf(amount, is_fraud = 1) AS fraud_revenue,
    sumIf(amount, is_fraud = 0) AS normal_revenue,

    avg(amount) AS avg_transaction_amount,
    avgIf(amount, is_fraud = 1) AS avg_fraud_amount,
    avgIf(amount, is_fraud = 0) AS avg_normal_amount,

    uniq(customer_full_name) AS unique_customers,
    uniqIf(customer_full_name, is_fraud = 1) AS unique_fraud_customers,

    uniq(category_id) AS unique_categories,
    any(category_id) AS primary_category,

    uniq(customer_state) AS unique_states,
    any(merchant_lat) AS merchant_lat,
    any(merchant_lon) AS merchant_lon,

    min(transaction_time) AS first_transaction,
    max(transaction_time) AS last_transaction,

    CASE
        WHEN (countIf(is_fraud = 1) / count(*)) * 100 > 20 THEN 1
        ELSE 0
    END AS is_suspicious

FROM src
GROUP BY merchant_name
ORDER BY fraud_rate DESC, total_revenue DESC
