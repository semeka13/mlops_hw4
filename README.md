# Fraud Analytics

Данные загружаются через Kafka в ClickHouse, затем dbt строит витрины

Данные: https://www.kaggle.com/competitions/teta-ml-1-2025/data?select=train.csv

## Что реализовано

Data pipeline:
- Загрузка CSV => Kafka => ClickHouse (оптимизированные таблицы с партиционированием)
- `transactions_db.transactions` для dbt

dbt проект:
- Слой staging с нормализацией данных
- 6 аналитических витрин
- макрос `amount_bucket`
- 75 тестов (not_null, unique, accepted_values, dbt_expectations, singular)
- Пакеты: dbt_utils, dbt_date, dbt_expectations
- SQLFluff + pre-commit hooks
- Makefile

## Запуск

```bash
# train.csv должен лежать в корне
./setup_and_run.sh

# запуск dbt
./setup_dbt.sh
```

## Витрины

| Витрина | Описание |
|---------|----------|
| mart_daily_state_metrics | Дневные метрики по штатам |
| mart_fraud_by_category | Фрод по категориям товаров |
| mart_fraud_by_state | Фрод по штатам |
| mart_customer_risk_profile | Профили риска клиентов (HIGH/MEDIUM/LOW) |
| mart_hourly_fraud_pattern | Паттерны фрода по часам |
| mart_merchant_analytics | Аналитика по мерчантам |

## Структура

```
├── docker-compose.yml
├── setup_and_run.sh
├── setup_dbt.sh
├── load_kafka.py
├── create_tables_optimized.sql
└── dbt/
    ├── models/
    │   ├── sources/
    │   ├── staging/
    │   └── marts/
    ├── macros/ 
    ├── tests/
    ├── .sqlfluff
    ├── .pre-commit-config.yaml 
    └── Makefile
```
