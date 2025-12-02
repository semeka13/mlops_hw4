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
    customer_state,

    count(*) AS total_transactions,
    countIf(is_fraud = 1) AS fraud_count,
    countIf(is_fraud = 0) AS normal_count,

    (countIf(is_fraud = 1) / count(*)) * 100 AS fraud_rate,

    sum(amount) AS total_amount,
    sumIf(amount, is_fraud = 1) AS fraud_amount,
    sumIf(amount, is_fraud = 0) AS normal_amount,

    uniq(customer_full_name) AS unique_customers,
    uniq(merchant_name) AS unique_merchants,
    uniq(category_id) AS unique_categories,

    avg(amount) AS avg_amount,
    avgIf(amount, is_fraud = 1) AS avg_fraud_amount,
    avgIf(amount, is_fraud = 0) AS avg_normal_amount,

    avg(distance_km) AS avg_distance_km,
    avgIf(distance_km, is_fraud = 1) AS avg_fraud_distance_km,
    avgIf(distance_km, is_fraud = 0) AS avg_normal_distance_km

FROM src
GROUP BY customer_state
ORDER BY fraud_rate DESC
