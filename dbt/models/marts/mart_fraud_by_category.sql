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
    category_id,

    count(*) AS total_transactions,
    countIf(is_fraud = 1) AS fraud_count,
    countIf(is_fraud = 0) AS normal_count,

    (countIf(is_fraud = 1) / count(*)) * 100 AS fraud_rate,

    sum(amount) AS total_amount,
    sumIf(amount, is_fraud = 1) AS fraud_amount,
    sumIf(amount, is_fraud = 0) AS normal_amount,

    avg(amount) AS avg_amount,
    avgIf(amount, is_fraud = 1) AS avg_fraud_amount,
    avgIf(amount, is_fraud = 0) AS avg_normal_amount,

    uniq(customer_full_name) AS unique_customers,
    uniq(merchant_name) AS unique_merchants

FROM src
GROUP BY category_id
ORDER BY fraud_rate DESC
