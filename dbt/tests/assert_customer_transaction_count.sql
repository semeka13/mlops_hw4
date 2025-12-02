SELECT
    customer_full_name,
    transaction_count
FROM {{ ref('mart_customer_risk_profile') }}
WHERE transaction_count < 1
