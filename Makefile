# Nomes e tags das imagens Docker. Centralizar aqui facilita a manutenção.
IMAGE_API := meltano-api
IMAGE_DB := meltano-db
IMAGE_AIRFLOW := airflow
IMAGE_DBT := dbt
IMAGE_SOCKET_PROXY := docker-socket-proxy
TAG := latest

# Define os alvos que não correspondem a nomes de arquivos.
.PHONY: all build build-api build-db build-airflow build-dbt build-socket-proxy run-socket-proxy run-airflow stop-airflow clean help

# O alvo padrão (executado com 'make') é o 'help'.
default: help

help:
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@echo "  all, build       Build all Docker images for the project."
	@echo "  build-api        Build the Meltano API extractor image."
	@echo "  build-db         Build the Meltano DB extractor image."
	@echo "  build-airflow    Build the custom Airflow image."
	@echo "  build-dbt        Build the dbt image."
	@echo "  build-socket-proxy Build the Docker Socket Proxy image."
	@echo "  run-socket-proxy Start only the Docker Socket Proxy service."
	@echo "  run-airflow      Start the Airflow services using docker-compose."
	@echo "  stop-airflow     Stop the Airflow services."
	@echo "  clean            Remove all Docker images built for this project."
	@echo "  help             Show this help message."

# Alvo para construir todas as imagens.
all: build

build: build-api build-db build-airflow build-dbt build-socket-proxy
	@echo "\n✅ All images built successfully!"

# Alvos individuais para cada imagem.
build-api:
	@echo "Building Meltano API image..."
	docker build -t $(IMAGE_API) ./meltano-api/tap-adventureworkapi

build-db:
	@echo "Building Meltano DB image..."
	docker build -t $(IMAGE_DB) ./meltano-db

build-airflow:
	@echo "Building custom Airflow image..."
	docker build -t $(IMAGE_AIRFLOW) ./airflow

build-dbt:
	@echo "Building dbt image..."
	docker build -t $(IMAGE_DBT) ./dbt

build-socket-proxy:
	@echo "Building Docker socket proxy image..."
	docker build -t $(IMAGE_SOCKET_PROXY) ./airflow/docker-socket-proxy

run-socket-proxy:
	@echo "Starting Docker socket proxy service..."
	docker-compose -f ./airflow/docker-compose.yml up -d docker-socket-proxy

run-airflow:
	@echo "Starting Airflow services in detached mode..."
	docker-compose -f ./airflow/docker-compose.yml up -d

stop-airflow:
	@echo "Stopping Airflow services..."
	docker-compose -f ./airflow/docker-compose.yml down

# Alvo para limpar as imagens geradas.
clean:
	@echo "Removing project Docker images..."
	@docker rmi $(IMAGE_API) $(IMAGE_DB) $(IMAGE_AIRFLOW) $(IMAGE_DBT) $(IMAGE_SOCKET_PROXY) || true