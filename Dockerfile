FROM python:3.12-slim

RUN apt-get update && apt-get install -y \
    gcc \
    libpq-dev \
    curl \
    && rm -rf /var/lib/apt/lists/*

ENV AIRFLOW_HOME=/opt/airflow
RUN pip install --no-cache-dir \
    apache-airflow==2.9.3 \
    --constraint "https://raw.githubusercontent.com/apache/airflow/constraints-2.9.3/constraints-3.12.txt"

RUN pip install --no-cache-dir \
    pandas \
    sqlalchemy \
    psycopg2-binary \
    requests \
    dbt-postgres

COPY scripts/ /opt/airflow/scripts/
COPY dbt/     /opt/airflow/dbt/

WORKDIR /opt/airflow