set -e

echo "Starting Docker containers..."
docker compose up -d

echo "Waiting for services..."
sleep 60

echo "Checking service status..."
docker compose ps

echo ""

echo "Creating optimized ClickHouse tables..."
docker exec -i clickhouse clickhouse-client --user=click --password=click --multiquery < create_tables_optimized.sql

echo "Tables created successfully"
echo ""

echo "Setting up transactions_db for dbt..."
docker exec -i clickhouse clickhouse-client --user=click --password=click --multiquery < setup_transactions_db.sql
echo "transactions_db created successfully"
echo ""

echo "Setting up python venv..."
if [ ! -d "venv" ]; then
    echo "Creating venv Python 3.10..."
    if command -v python3.10 &> /dev/null; then
        python3.10 -m venv venv
    else
        python3 -m venv venv
    fi
    echo "venv created"
else
    echo "venv already exists"
fi

echo "Activating venv..."
source venv/bin/activate

echo "Installing python dependencies in venv..."
pip install --upgrade pip > /dev/null 2>&1
pip install -r requirements.txt
echo "Dependencies installed"
echo ""

echo "Loading data into Kafka..."
python load_kafka.py
echo ""
echo "Waiting for data to be processed by ClickHouse..."
sleep 30

echo "Verifying data in ClickHouse..."
ROW_COUNT=$(docker exec -i clickhouse clickhouse-client --user=click --password=click --query="SELECT count() FROM transactions_optimized")
echo "Rows in ClickHouse: $ROW_COUNT"

if [ "$ROW_COUNT" -lt 700000 ]; then
    echo "Expected 700k+ rows but found $ROW_COUNT"
    echo "Waiting for data processing..."
    sleep 30
    ROW_COUNT=$(docker exec -i clickhouse clickhouse-client --user=click --password=click --query="SELECT count() FROM transactions_optimized")
    echo "Updated row count: $ROW_COUNT"
fi

echo ""

echo "Executing analytical query..."
docker exec -i clickhouse clickhouse-client --user=click --password=click --query="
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

echo "Results saved to result.csv"
echo ""

echo "Results preview:"
head -15 result.csv
echo ""

echo "Storage statistics:"
docker exec -i clickhouse clickhouse-client --user=click --password=click --query="
SELECT 
    table,
    formatReadableSize(sum(bytes)) AS size,
    sum(rows) AS rows
FROM system.parts
WHERE database = currentDatabase() 
  AND table = 'transactions_optimized'
  AND active
GROUP BY table
FORMAT PrettyCompact"

echo ""
echo "Setup complete!"
echo "Kafka: http://localhost:8080"

