from kafka import KafkaProducer
import json
import pandas as pd
import time
import traceback


KAFKA_BROKER = 'localhost:9092'
TOPIC_NAME = 'transactions_topic'

producer = KafkaProducer(
    bootstrap_servers=[KAFKA_BROKER],
    value_serializer=lambda v: json.dumps(v).encode('utf-8'),
    max_request_size=10485760
)

print("Reading csv...")
df = pd.read_csv('train.csv')
print(f"Loaded {len(df)} rows from csv")

records = df.to_dict('records')

print(f"Sending messages to Kafka topic {TOPIC_NAME}")

batch_size = 1000
total_sent = 0

try:
    start_time = time.time()
    
    for idx, record in enumerate(records):
        message_data = {k: (None if pd.isna(v) else v) for k, v in record.items()}
        producer.send(TOPIC_NAME, value=message_data)
        total_sent += 1
        if (idx + 1) % batch_size == 0:
            elapsed = time.time() - start_time
            rate = total_sent / elapsed
            print(f"Sent {total_sent}/{len(records)} messages ({rate:.1f} msg/sec)")
    
    producer.flush()
    
    elapsed = time.time() - start_time
    print(f"Sent {total_sent} messages in {elapsed:.2f} seconds")

except Exception as e:
    print(f"Error: {e}")
    traceback.print_exc()

finally:
    producer.close()
    print("Producer closed")
