#!/bin/bash
set -e

echo "Checking data..."
ROW_COUNT=$(docker exec -i clickhouse clickhouse-client --user=click --password=click --query="SELECT count() FROM default.transactions_optimized" 2>/dev/null || echo "0")

if [ "$ROW_COUNT" -lt 100000 ]; then
    echo "No data found. Run ./setup_and_run.sh first"
    exit 1
fi
echo "Found $ROW_COUNT rows"

cd dbt

if [ ! -d "venv" ]; then
    python3 -m venv venv
fi

source venv/bin/activate
pip install -r requirements.txt
dbt deps
pre-commit install

echo "Running dbt..."
dbt run --profiles-dir . --project-dir .
dbt test --profiles-dir . --project-dir .

echo "Done"
