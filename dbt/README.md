# dbt fraud analytics

## Реализовано

- staging: `stg_transactions` — очистка и нормализация сырых данных
- marts: 6 витрин с агрегациями
- macros: `amount_bucket` - сегментация сумм
- tests: 75 тестов (базовые + dbt_expectations + 4 singular)

Используются пакеты: dbt_utils, dbt_date, dbt_expectations

## Установка

```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
dbt deps
```

## Команды

```bash
dbt run
dbt test
dbt docs generate && dbt docs serve
```

через Makefile:
```bash
make run
make test
make docs
```

## Витрины

1. mart_daily_state_metrics - метрики по штатам за день
2. mart_fraud_by_category - процент фрода по категориям товаров
3. mart_fraud_by_state — география мошенничества
4. mart_customer_risk_profile — уровень риска
5. mart_hourly_fraud_pattern — в какие часы больше фрода
6. mart_merchant_analytics — подозрительные мерчанты
