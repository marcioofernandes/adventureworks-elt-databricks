FROM python:3.9-slim

# Define o diretório de trabalho dentro do container
WORKDIR /app/dbt_project

# Instala dependências do sistema, como o git, necessário para o 'dbt deps'
RUN apt-get update && apt-get install -y --no-install-recommends git && rm -rf /var/lib/apt/lists/*

# Copia os arquivos de dependências do Python e instala as bibliotecas
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copia todo o projeto dbt para o diretório de trabalho no container
COPY . .

# Informa ao dbt para usar o profiles.yml que está dentro do diretório do projeto
ENV DBT_PROFILES_DIR=.

# Executa o dbt deps para instalar os pacotes (como o dbt_utils)
RUN dbt deps

# O container executará 'dbt --help' por padrão. Você pode sobrescrever isso no comando 'docker run'.
CMD ["dbt", "--help"]