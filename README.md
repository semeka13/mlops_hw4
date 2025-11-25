# ClickHouse + Kafka

Загрузка данных о транзакциях из CSV в Kafka, обработка их через ClickHouse с оптимизированным хранением и выполнение аналитических запросы для поиска категории наибольшей транзакции по каждому штату.

Данные: https://www.kaggle.com/competitions/teta-ml-1-2025/data?select=train.csv

Файл `train.csv` положить в директорию проекта

## Архитектура

```
CSV файл (train.csv)
    ->
Python скрипт (load_kafka.py)
    ->
Kafka (Топик: transactions_topic)
    ->
ClickHouse Kafka Engine таблица
    ->
Materialized View (автоматический трансфер данных)
    ->
ClickHouse MergeTree таблица (оптимизированное хранение)
    ->
SQL запрос (обработка)
    ->
Результирующий CSV файл (result.csv)
```

## Требования

- Docker: 20.10+
- Docker Compose: 2.0+
- Python 3.10: протестировано и работает на Python 3.10

## Автоматическая настройка 

```bash
chmod +x setup_and_run.sh
./setup_and_run.sh
```

Этот скрипт автоматически:
1. Запустит все Docker контейнеры
2. Создаст оптимизированные таблицы ClickHouse
3. Создаст виртуальное окружение Python 3.10
4. Установит зависимости
5. Загрузит данные из CSV в Kafka
6. Дождется обработки данных
7. Выполнит аналитический запрос
8. Сохранит результаты в `result.csv`

###

### Ручная настройка

#### Шаг 1: Запуск Docker контейнеров

```bash
docker compose up -d
```

Проверьте статус:

```bash
docker compose ps
```

Все сервисы должны показывать статус healthy или running

#### Шаг 2: venv & requirements.txt

```bash
python3.10 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

#### Шаг 3: Создание таблиц ClickHouse

**Базовые таблицы**

```bash
docker exec -i clickhouse clickhouse-client --user=click --password=click --multiquery < create_tables.sql
```

**Оптимизированные таблицы**

```bash
docker exec -i clickhouse clickhouse-client --user=click --password=click --multiquery < create_tables_optimized.sql
```

Оптимизированная версия:
- LowCardinality для категориальных колонок
- Decimal(10,2) вместо Float64
- PARTITION BY toYYYYMM(transaction_time) для эффективного партиционирования по месяцам
- ORDER BY (us_state, transaction_time, cat_id) оптимизирован под запросы по штатам
- FixedString(1) для поля gender
- ZSTD(3) сжатие для больших текстовых полей

#### Шаг 4: Загрузка данных в Kafka

```bash
source venv/bin/activate
python load_kafka.py
```

#### Шаг 5: Проверка данных в ClickHouse

```bash
docker exec -i clickhouse clickhouse-client --user=click --password=click --query="SELECT count() FROM transactions_optimized"
```

#### Шаг 6: Выполнение аналитического запроса

```bash
chmod +x run_query.sh
./run_query.sh
```

## Мониторинг

UI Kafka: http://localhost:8080
