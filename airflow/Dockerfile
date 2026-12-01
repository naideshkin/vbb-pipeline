FROM apache/airflow:3.3.2

RUN python -m venv /opt/airflow/dbt-venv \
    && /opt/airflow/dbt-venv/bin/pip install --no-cache-dir dbt-clickhouse==1.10.3