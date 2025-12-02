SELECT
    customer_full_name,
    fraud_rate,
    risk_level
FROM {{ ref('mart_customer_risk_profile') }}
WHERE
    (risk_level = 'HIGH' AND fraud_rate <= 30) OR
    (risk_level = 'MEDIUM' AND (fraud_rate < 10 OR fraud_rate > 30)) OR
    (risk_level = 'LOW' AND fraud_rate >= 10)
