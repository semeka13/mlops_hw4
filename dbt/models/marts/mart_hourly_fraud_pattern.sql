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
    day_of_week,
    CASE day_of_week
        WHEN 1 THEN 'Monday'
        WHEN 2 THEN 'Tuesday'
        WHEN 3 THEN 'Wednesday'
        WHEN 4 THEN 'Thursday'
        WHEN 5 THEN 'Friday'
        WHEN 6 THEN 'Saturday'
        WHEN 7 THEN 'Sunday'
    END AS day_name,

    transaction_hour,

    count(*) AS total_transactions,
    countIf(is_fraud = 1) AS fraud_count,
    countIf(is_fraud = 0) AS normal_count,

    (countIf(is_fraud = 1) / count(*)) * 100 AS fraud_rate,

    sum(amount) AS total_amount,
    sumIf(amount, is_fraud = 1) AS fraud_amount,

    avg(amount) AS avg_amount,
    avgIf(amount, is_fraud = 1) AS avg_fraud_amount,

    CASE
        WHEN (countIf(is_fraud = 1) / count(*)) * 100 > 5 THEN 1
        ELSE 0
    END AS is_high_risk_period

FROM src
GROUP BY day_of_week, transaction_hour
ORDER BY day_of_week, transaction_hour
