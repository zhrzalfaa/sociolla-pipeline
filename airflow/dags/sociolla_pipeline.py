import sys
import os
sys.path.insert(0, "/opt/airflow")
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator
from datetime import datetime, timedelta

from scripts.extract import extract_all
from scripts.load import (
    create_schemas,
    load_to_postgres
)

default_args = {
    "owner": "zahra",
    "depends_on_past": False,
    "start_date": datetime(2026, 5, 9),
    "email_on_failure": False,
    "email_on_retry": False,
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
}

# DAG
dag = DAG(
    dag_id="sociolla_pipeline",
    default_args=default_args,
    description="Sociolla ELT Pipeline with Airflow + dbt + PostgreSQL",
    schedule_interval="@weekly",
    catchup=False,
    tags=[
        "sociolla",
        "ecommerce",
        "etl",
        "dbt",
    ],
)

# EXTRACT
def extract_sociolla_data(**context):

    data = extract_all()

    context["task_instance"].xcom_push(
        key="extract_status",
        value="success"
    )


# CREATE SCHEMA
def create_postgres_schemas(**context):

    create_schemas()

    context["task_instance"].xcom_push(
        key="schema_status",
        value="success"
    )

# LOAD
def load_sociolla_to_postgres(**context):

    load_to_postgres()

    context["task_instance"].xcom_push(
        key="load_status",
        value="success"
    )

# TASKS
create_schema_task = PythonOperator(
    task_id="create_schemas",
    python_callable=create_postgres_schemas,
    dag=dag,
)

extract_task = PythonOperator(
    task_id="extract_sociolla_api",
    python_callable=extract_sociolla_data,
    dag=dag,
)

load_task = PythonOperator(
    task_id="load_to_postgres",
    python_callable=load_sociolla_to_postgres,
    dag=dag,
)

dbt_run_task = BashOperator(
    task_id="dbt_run",
    bash_command="""
    cd /opt/airflow/dbt &&
    dbt run --profiles-dir .
    """,
    dag=dag,
)

dbt_test_task = BashOperator(
    task_id="dbt_test",
    bash_command="""
    cd /opt/airflow/dbt &&
    dbt test --profiles-dir .
    """,
    dag=dag,
)

# Pipeline flow
create_schema_task \
    >> extract_task \
    >> load_task \
    >> dbt_run_task \
    >> dbt_test_task

    