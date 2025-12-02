SELECT
    'mart_fraud_by_category' AS table_name,
    category_id AS dimension,
    fraud_rate
FROM {{ ref('mart_fraud_by_category') }}
WHERE fraud_rate > 100 OR fraud_rate < 0

UNION ALL

SELECT
    'mart_fraud_by_state' AS table_name,
    customer_state AS dimension,
    fraud_rate
FROM {{ ref('mart_fraud_by_state') }}
WHERE fraud_rate > 100 OR fraud_rate < 0

UNION ALL

SELECT
    'mart_customer_risk_profile' AS table_name,
    customer_full_name AS dimension,
    fraud_rate
FROM {{ ref('mart_customer_risk_profile') }}
WHERE fraud_rate > 100 OR fraud_rate < 0

UNION ALL

SELECT
    'mart_hourly_fraud_pattern' AS table_name,
    concat(toString(day_of_week), '-', toString(transaction_hour)) AS dimension,
    fraud_rate
FROM {{ ref('mart_hourly_fraud_pattern') }}
WHERE fraud_rate > 100 OR fraud_rate < 0

UNION ALL

SELECT
    'mart_merchant_analytics' AS table_name,
    merchant_name AS dimension,
    fraud_rate
FROM {{ ref('mart_merchant_analytics') }}
WHERE fraud_rate > 100 OR fraud_rate < 0
