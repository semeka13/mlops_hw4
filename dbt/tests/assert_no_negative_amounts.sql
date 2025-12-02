SELECT
    transaction_time,
    customer_full_name,
    merchant_name,
    amount
FROM {{ ref('stg_transactions') }}
WHERE amount < 0
