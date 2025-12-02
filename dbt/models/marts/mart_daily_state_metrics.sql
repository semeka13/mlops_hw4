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
    transaction_date,
    customer_state,

    count(*) AS total_transactions,
    sum(amount) AS total_amount,
    avg(amount) AS avg_amount,
    quantile(0.95)(amount) AS p95_amount,

    countIf(amount > 500) AS large_transactions_count,
    countIf(amount > 500) / count(*) AS large_transactions_rate,

    median(amount) AS median_amount,
    min(amount) AS min_amount,
    max(amount) AS max_amount

FROM src
GROUP BY transaction_date, customer_state
ORDER BY transaction_date DESC, customer_state
