from datetime import datetime, timedelta

from airflow.models.dag import DAG
from airflow.providers.docker.operators.docker import DockerOperator
from dotenv import dotenv_values

# Carrega as variáveis de ambiente do arquivo .env que já está montado no Airflow
env_vars = dotenv_values("/opt/airflow/.env")

default_args = {
    "owner": "airflow",
    "depends_on_past": False,
    "start_date": datetime(2025, 7, 1),
    "email": ["marc.fernandes13@gmail.com"],
    "email_on_failure": True,
    "email_on_retry": False,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
}

with DAG(
    dag_id="dbt_adventurework",
    description="DAG para executar os modelos e testes do dbt para o projeto AdventureWorks.",
    default_args=default_args,
    schedule_interval="0 18 * * *",  # Executa diariamente às 15:00 UTC-3
    catchup=False,
    tags=["dbt", "transform"],
) as dag:

    dbt_run_task = DockerOperator(
        task_id="dbt_run",
        image="dbt:latest",
        command=["dbt", "run"],
        api_version="auto",
        auto_remove="force",
        docker_url="tcp://docker-socket-proxy:2375",
        network_mode="bridge",
        environment=env_vars,
    )

    dbt_test_task = DockerOperator(
        task_id="dbt_test",
        image="dbt:latest",
        command=["dbt", "test"],
        api_version="auto",
        auto_remove="force",
        docker_url="tcp://docker-socket-proxy:2375",
        network_mode="bridge",
        environment=env_vars,
    )

    dbt_run_task >> dbt_test_task
