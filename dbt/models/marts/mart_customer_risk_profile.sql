{{
    config(
        materialized='table',
        tags=['marts']
    )
}}

WITH src AS (
    SELECT * FROM {{ ref('stg_transactions') }}
),

customer_stats AS (
    SELECT
        customer_full_name,
        name_1,
        name_2,
        gender,

        count(*) AS transaction_count,
        countIf(is_fraud = 1) AS fraud_count,
        (countIf(is_fraud = 1) / count(*)) * 100 AS fraud_rate,

        sum(amount) AS total_amount,
        avg(amount) AS avg_amount,
        max(amount) AS max_amount,

        min(transaction_time) AS first_transaction,
        max(transaction_time) AS last_transaction,
        dateDiff('day', min(transaction_time), max(transaction_time)) AS customer_lifetime_days,

        uniq(merchant_name) AS unique_merchants,
        uniq(category_id) AS unique_categories,
        uniq(customer_state) AS unique_states,

        avg(distance_km) AS avg_distance_km

    FROM src
    GROUP BY customer_full_name, name_1, name_2, gender
)

SELECT
    *,
    CASE
        WHEN fraud_rate > 30 THEN 'HIGH'
        WHEN fraud_rate >= 10 AND fraud_rate <= 30 THEN 'MEDIUM'
        ELSE 'LOW'
    END AS risk_level
FROM customer_stats
ORDER BY fraud_rate DESC, total_amount DESC
