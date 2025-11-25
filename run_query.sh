echo "Executing query..."

docker exec -it clickhouse clickhouse-client --user=click --password=click --query="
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
FORMAT CSVWithNames" > result.csv

if [ $? -eq 0 ]; then
    echo "Results saved to result.csv"
    echo ""
    echo "Preview of results:"
    head -10 result.csv
    echo ""
else
    echo "Query execution failed"
fi

