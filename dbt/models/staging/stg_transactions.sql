{{
    config(
        materialized='view',
        tags=['staging']
    )
}}

WITH src AS (
    SELECT * FROM {{ source('transactions_db', 'transactions') }}
),

transformed AS (
    SELECT
        transaction_time,
        toDate(transaction_time) AS transaction_date,
        toHour(transaction_time) AS transaction_hour,
        toDayOfWeek(transaction_time) AS day_of_week,

        name_1,
        name_2,
        concat(name_1, ' ', name_2) AS customer_full_name,
        gender,
        us_state AS customer_state,
        lat AS customer_lat,
        lon AS customer_lon,

        merch AS merchant_name,
        cat_id AS category_id,
        toFloat64(amount) AS amount,
        {{ amount_bucket('toFloat64(amount)') }} AS amount_bucket,

        merchant_lat,
        merchant_lon,

        2 * 6371 * asin(sqrt(
            pow(sin((merchant_lat - lat) * pi() / 180 / 2), 2) +
            cos(lat * pi() / 180) * cos(merchant_lat * pi() / 180) *
            pow(sin((merchant_lon - lon) * pi() / 180 / 2), 2)
        )) AS distance_km,

        target AS is_fraud

    FROM src
    WHERE transaction_time IS NOT NULL
      AND amount IS NOT NULL
      AND us_state IS NOT NULL
)

SELECT * FROM transformed
