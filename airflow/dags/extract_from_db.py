import os
import shutil
from datetime import datetime, timedelta
from airflow import DAG
from airflow.providers.docker.operators.docker import DockerOperator
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator
from dotenv import dotenv_values
from docker.types import Mount


# Caminho do .env
env_vars = dotenv_values("/opt/airflow/.env")
local_path = "/opt/airflow/data/extracted_from_db"


def clean_folder():
    folder_path = local_path
    for item in os.listdir(folder_path):
        item_path = os.path.join(folder_path, item)
        try:
            if os.path.isfile(item_path) or os.path.islink(item_path):
                os.unlink(item_path)
            elif os.path.isdir(item_path):
                shutil.rmtree(item_path)
            print(f"Removido: {item_path}")
        except Exception as e:
            print(f"Erro ao remover {item_path}: {e}")


default_args = {
    "depends_on_past": False,
    "start_date": datetime(2025, 7, 1),
    "email": ["marc.fernandes13@gmail.com"],
    "email_on_failure": True,
    "email_on_retry": False,
    "retries": 3,
    "retry_delay": timedelta(minutes=5),
}

with DAG(
    dag_id="meltano_db",
    description="Esta DAG executa o Meltano para extrair dados de um banco de dados SQLServer e armazená-los em parquet local.",
    default_args=default_args,
    schedule_interval="0 16 * * *",  # Executa diariamente às 13:00 UTC-3
    catchup=False,
    default_view="graph",
    tags=["meltano", "db", "extract"],
) as dag:

    # Task para executar o container Meltano que extrai dados do db e os armazena em parquet local
    run_meltano = DockerOperator(
        task_id="run_meltano",
        image="meltano-db",
        api_version="auto",
        auto_remove="force",
        command='["./entrypoint.sh"]',
        docker_url="tcp://docker-socket-proxy:2375",
        network_mode="bridge",
        force_pull=False,
        mount_tmp_dir=False,
        environment=env_vars,
        mounts=[
            Mount(
                source=env_vars["DB_LOCAL_PATH"],  # Caminho local no host
                target="/app/data/extracted_from_db",  # Caminho dentro do container
                type="bind",
            )
        ],
    )

    # Task para limpar o volume do Databricks
    clean_databricks_volume = BashOperator(
        task_id="clean_volume",
        bash_command=(
            "databricks fs rm dbfs:/Volumes/${DATABRICKS_CATALOG}/${DATABRICKS_SCHEMA}/${DATABRICKS_VOLUME_RAW}/extracted_from_db --recursive"
        ),
        env=env_vars,
    )

    upload_to_databricks = BashOperator(
        task_id="upload_files",
        bash_command=(
            "databricks fs cp /opt/airflow/data/extracted_from_db dbfs:/Volumes/${DATABRICKS_CATALOG}/${DATABRICKS_SCHEMA}/${DATABRICKS_VOLUME_RAW}/extracted_from_db --recursive"
        ),
        env=env_vars,
    )

    run_databricks_job = BashOperator(
        task_id="run_job_on_databricks",
        bash_command=("databricks jobs run-now ${DATABRICKS_JOB_ID_DB}"),
        env=env_vars,
    )

    clean_folder_task = PythonOperator(
        task_id="clean_folder",
        python_callable=clean_folder,
    )

(
    run_meltano
    >> clean_databricks_volume
    >> upload_to_databricks
    >> run_databricks_job
    >> clean_folder_task
)
