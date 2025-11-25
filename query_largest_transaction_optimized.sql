SELECT 
    us_state,
    cat_id,
    amount as max_amount
FROM (
    SELECT 
        us_state,
        cat_id,
        amount,
        ROW_NUMBER() OVER (PARTITION BY us_state ORDER BY amount DESC) as rn
    FROM transactions_optimized
) ranked
WHERE rn = 1
ORDER BY us_state
FORMAT CSVWithNames;

