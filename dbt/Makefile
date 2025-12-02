.PHONY: setup deps run test lint docs all clean

setup:
	python3 -m venv venv
	. venv/bin/activate && pip install -r requirements.txt
	. venv/bin/activate && dbt deps
	. venv/bin/activate && pre-commit install

deps:
	dbt deps

run:
	dbt run --profiles-dir . --project-dir .

test:
	dbt test --profiles-dir . --project-dir .

lint:
	sqlfluff lint models/ macros/ tests/ --dialect clickhouse

fix:
	sqlfluff fix models/ macros/ tests/ --dialect clickhouse --force

docs:
	dbt docs generate --profiles-dir . --project-dir .
	dbt docs serve --port 8080 --profiles-dir . --project-dir .

all: deps run test

clean:
	rm -rf target/ dbt_packages/ logs/
