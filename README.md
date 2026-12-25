# Pipeline ELT de vendas · Adventure Works

Pipeline de ponta a ponta com Meltano, Airflow, Databricks, dbt e Docker.

## O problema

A Adventure Works, empresa fictícia que fabrica e vende bicicletas, tem dados em duas fontes: um banco SQL Server e uma API REST. Para analisar vendas por produto, cliente, território, loja e vendedor, é preciso trazer esses dados para um só lugar, tratá-los e modelá-los.

## Arquitetura

![Diagrama da arquitetura](img/diagramaArquitetura.png)

1. **Extração:** o Meltano lê o SQL Server (`tap-mssql`) e a API (`tap-adventureworkapi`, um conector próprio) e grava Parquet.
2. **Carga:** o Airflow envia os arquivos para um Volume do Databricks, e um job os transforma em tabelas Delta.
3. **Transformação:** o dbt organiza os dados em staging, intermediate e marts, e roda os testes.

## Modelo dimensional

A `fact_sales` tem uma linha por item de pedido. A `fact_monthly_sales` agrega as vendas por mês.

```mermaid
erDiagram
    dim_date ||--o{ fact_sales : date_key
    dim_product ||--o{ fact_sales : product_key
    dim_customer ||--o{ fact_sales : customer_key
    dim_sales_territory ||--o{ fact_sales : sales_territory_key
    dim_credit_card ||--o{ fact_sales : credit_card_key
    dim_currency ||--o{ fact_sales : currency_key
    dim_sales_person ||--o{ fact_sales : sales_person_key
    dim_store ||--o{ fact_sales : store_key
```

## Reconciliação entre as fontes

Os pedidos existem tanto no banco quanto na API. Dois testes do dbt comparam os identificadores de pedido das duas fontes, no cabeçalho e nos itens, e falham se algum existir em apenas um dos lados. Os modelos `int_compare_*` unem os registros das duas origens.

## Decisões de projeto

- **Conector próprio para a API:** feito com o Singer SDK, com autenticação e paginação por offset.
- **Camada raw separada:** os arquivos chegam ao Volume antes de virarem tabelas Delta.
- **Camadas no dbt:** staging em views, marts em tabelas.
- **Chaves substitutas:** hash gerado por uma macro (`surrogate_key`).
- **Execução isolada:** Meltano e dbt rodam em containers próprios, acionados pelo Airflow por meio de um Docker socket proxy.

## Tecnologias Principais

*   **Apache Airflow**: Orquestrador do pipeline, responsável por agendar e executar as tarefas de extração, carga e transformação.
*   **Meltano**: Ferramenta de ELT utilizada para a etapa de **Extração (Extract)** dos dados da API e do banco de dados.
*   **Databricks**: Plataforma unificada de dados e IA que atua como nosso **Data Lakehouse**. É utilizada para armazenar os dados brutos (Volumes) e processar as transformações com seu motor Spark, resultando em tabelas Delta otimizadas.
*   **dbt (data build tool)**: Ferramenta para a etapa de **Transformação (Transform)**. Executa modelos SQL para limpar, modelar e testar os dados diretamente no Databricks.
*   **Docker & Docker Compose**: Tecnologia de contêinerização para empacotar o projeto e suas dependências, garantindo um ambiente de execução consistente e facilmente reproduzível.

## Estrutura do Projeto

```
.
├── airflow/                # Contém a configuração e os arquivos do Apache Airflow.
│   ├── dags/               # Onde as DAGs (pipelines) do Airflow são definidas.
│   │   ├── extract_from_api.py # DAG para extrair dados da API.
│   │   ├── extract_from_db.py  # DAG para extrair dados do banco de dados.
│   │   └── dbt_dag.py          # DAG para executar as transformações do dbt.
│   ├── Dockerfile          # Define a imagem customizada do Airflow com dependências.
│   ├── docker-compose.yml  # Orquestra os serviços do Airflow (webserver, scheduler, etc.).
│   └── .env.example        # Template para as variáveis de ambiente.
│
├── data/                   # Diretório para armazenar os dados extraídos localmente.
│   ├── extracted_from_api/
│   └── extracted_from_db/
│
├── dbt/                    # Projeto dbt para as transformações de dados.
│   └── adventurework/
│       ├── models/         # Contém os modelos SQL (staging, intermediate, marts).
│       ├── dbt_project.yml # Arquivo de configuração principal do dbt.
│       └── Dockerfile      # Define a imagem do dbt para ser usada pelo Airflow.
│
├── Makefile                # Comandos para facilitar a construção e execução do projeto.
└── README.md
```


## Instalação e configuração inicial

Para executar este projeto, você precisará ter as ferramentas **Docker** e **Docker Compose** instalados em sua máquina. Caso utilize o sistema operacional Windows talvez seja necessário a instalação da ferramenta `Makefile` para automatizar o processo de contrução das imagens Docker.


1. **Clone o Repositório:**
```bash
git clone https://github.com/marcioofernandes/adventureworks-elt-databricks.git
cd adventureworks-elt-databricks
```

2. **Configurar Variáveis de Ambiente (Importante):**

Para rodar este projeto é necessário configurar as variaveis de ambientes descritas no arquivo `.env.example` dentro do diretório `airflow`, neste arquivo estão todas as variaveis de ambientes necessárias para o projeto.

```text
# configurações do Airflow
AIRFLOW_UID=
AIRFLOW_IMAGE_NAME=

# Configurações para a tap-adventureworkapi
TAP_ADVENTUREWORKAPI_USERNAME=
TAP_ADVENTUREWORKAPI_PASSWORD=
TAP_ADVENTUREWORKAPI_API_URL=

# Configurações para a tap-mssql
TAP_MSSQL_HOST=
TAP_MSSQL_PORT=
TAP_MSSQL_USER=
TAP_MSSQL_PASSWORD=
TAP_MSSQL_DATABASE=

# DATABRICKS
DATABRICKS_HOST=
DATABRICKS_TOKEN=
DATABRICKS_CATALOG=
DATABRICKS_SCHEMA=
DATABRICKS_VOLUME_RAW=
DATABRICKS_JOB_ID_API=
DATABRICKS_JOB_ID_DB=

# Caminhos da pasta Data
API_LOCAL_PATH=
DB_LOCAL_PATH=


# Configurações para o dbt
DBT_CATALOG=
DBT_SCHEMA=
DBT_HOST=
DBT_HTTP_PATH=
DBT_TOKEN=

# Configurações de SMTP para envio de e-mail
SMTP_HOST=
SMTP_PORT=
SMTP_USER=
SMTP_PASSWORD=
SMTP_MAIL_FROM=
```

*Importante: Para a variável `API_LOCAL_PATH=` e `DB_LOCAL_PATH=` será necessário que cole o caminho absoluto da pasta onde deseja salvar os arquivos localmente no seu computador, se quiser seguir o padrão do projeto, basta copiar o caminho absoluto das pastas já criadas.*

*Lembre-se de não commitar o arquivo `.env`para o controle de versão (adicione-o ao `.gitignore`).*

## Executando o Projeto com Makefile (Método Recomendado)

A forma mais simples e recomendada para executar o projeto é utilizando o `Makefile`, que automatiza a construção das imagens e a inicialização do ambiente Airflow.

1.  **Configurar Variáveis de Ambiente:**
    Antes de tudo, certifique-se de que o arquivo `.env` foi criado e preenchido corretamente a partir do `.env.example`, conforme descrito na seção de configuração.

2.  **Construir as Imagens Docker:**
    Na raiz do projeto, execute o seguinte comando. Ele irá construir todas as imagens customizadas (Airflow, dbt, Meltano API, Meltano DB) de uma só vez.

    ```bash
    make build
    ```

    Se preferir, pode instalar uma de cada vez, seguindo os comandos:

    ```bash
    make build-airflow
    make build-dbt
    make build-meltano-api
    make build-meltano-db
    make build-socket-proxy
    ```

3.  **Iniciar o Ambiente Airflow:**
    Após a construção das imagens, suba todo o ambiente do Airflow com um único comando:

    ```bash
    make run-airflow
    ```
    Este comando iniciará todos os serviços do `docker-compose.yml` (webserver, scheduler, worker, etc.) em background.

4.  **Acessar e Executar as DAGs:**
    - Acesse a interface do Airflow em seu navegador: http://localhost:8080
    - Use as credenciais padrão para login: `usuário: airflow`, `senha: airflow`, em alguns casos os usuários podem ser:  `usuário: admin`, `senha: admin`.
    - Na interface, você encontrará as DAGs do projeto (`meltano_api`, `meltano_db` e `dbt_adventurework`). Ative-as no botão de toggle e, em seguida, acione-as manualmente clicando no botão "Play" (`Trigger DAG`) para executar o pipeline.

*Atualmente as DAGS estão configuradas para rodar diariamente, para mudar a frequência você pode alterar diretamente nas DAGs no campo:

    ```python
    schedule_interval="0 15 * * *" #alterando o CRON para maneira desejada, também é aceito 'None'
   ```

5.  **Parar o Ambiente:**
    Quando terminar de usar o projeto, você pode parar todos os contêineres de forma segura com o comando:

    ```bash
    make stop-airflow
    ```


## Configurações Avançada

*   **Meltano**: Para adicionar novas fontes de dados (taps) ou destinos (targets), edite o arquivo `meltano.yml`. Consulte a [documentação do Meltano](https://docs.meltano.com/ ) para mais detalhes.

É possivel escolher manualmente os `endpoints` que quer extrair tanto da API quanto do banco de dados da Adventure Works, para isso, procure o arquivo `meltano.yml` dentro dos respectivos diretórios, e comente todas as linhas que **não** quer realizar a extração, como exemplo abaixo:

```yaml
select:
    - Sales-Currency.*
    - Sales-Customer.*
    - Sales-CountryRegionCurrency.*
    - Sales-CreditCard.*
    # - Sales-CurrencyRate.*
    # - Sales-PersonCreditCard.*
    # - Sales-SalesOrderDetail.*
    # - Sales-SalesOrderHeader.*
    # - Sales-SalesOrderHeaderSalesReason.*
    # - Sales-SalesPerson.*
    # - Sales-SalesPersonQuatoHistory.
```

*Sempre que alterar o arquivo `meltano.yml` não esqueça de criar a imagem Docker novamente através do `Makefile`.*

*   **dbt (Data Build Tool)**: O dbt é responsável por toda a camada de transformação (o 'T' do ELT) após os dados brutos serem carregados no Databricks.
    *   **Modelos**: As transformações são escritas em SQL e estão localizadas em `dbt/adventurework/models/`. O projeto segue uma estrutura de camadas para organizar a lógica de transformação:
        *   `1_staging`: Modelos que fazem a limpeza, tipagem e renomeação básica dos dados brutos.
        *   `2_intermediate`: Modelos que unem ou agregam dados de diferentes fontes de staging, preparando-os para a camada de consumo.
        *   `3_marts`: Modelos de dados finais, otimizados e prontos para serem consumidos por ferramentas de BI ou análises.
    *   **Execução**: A DAG `dbt_adventurework` no Airflow orquestra a execução dos comandos `dbt run` (para materializar os modelos como tabelas Delta) e `dbt test` (para validar a qualidade e as regras de negócio dos dados).
    *   **Desenvolvimento**: Para adicionar uma nova transformação, basta criar um novo arquivo `.sql` na pasta de modelos apropriada (`staging`, `intermediate`, etc.). Para adicionar testes de dados (ex: `not_null`, `unique`, testes de relacionamento), edite ou crie um arquivo de schema `.yml` correspondente.

*Sempre que alterar os modelos dbt, é necessário reconstruir a imagem Docker do dbt para que o Airflow utilize a versão mais recente. Use o comando `make build-dbt` ou o `make build` geral.*

*   **Databricks**: As transformações e o esquema das tabelas Delta são definidos nos scripts Python através de notebooks dentro do Databricks. Certifique-se de que seu ambiente Databricks esteja configurado para receber os dados e que as permissões de acesso estejam corretas.

No projeto você encontrará um diretório `scripts` e nele terá um modelo base do notebook usado no databricks, sinta-se a vontade para utiliza-lo, basta substituir os parâmetros para o caminho correto no seu databricks

```python
dbutils.widgets.text("catalog", "", "Catalog")
dbutils.widgets.text("schema", "", "Schema")
dbutils.widgets.text("volume", "", "Volume")
dbutils.widgets.text("source_folder", "", "Source Folder")
```

*No Databricks será necessário a criação de um job com a função de rodar o notebook criado, para mais informações sobre "JOBS" consulte as instruções da [documentação do Databricks](https://docs.databricks.com/aws/pt/jobs/jobs-quickstart).

Siga as instruções para criação do job:

* Na plataforma do Databricks, vá na guia `Execução de jobs` e clique em `criar job`
* De um nome para a tarefa. ex: executar_notebook
* Escolha o tipo `notebook`
* Origem: Espaço de trabalho
* Caminho: O caminho onde seu notebook está salvo.
* Compute: Serveless ou o cluster de sua preferência.
* Clique em `criar tarefa` e copie o id do job.

Informe os IDs dos jobs nas variáveis `DATABRICKS_JOB_ID_API` e `DATABRICKS_JOB_ID_DB` do arquivo `.env`.

Feito essas alterações, seu projeto está todo configurado para realizar a extração e carga dos dados provenientes da API e banco de dados da Adventure Works de maneira automatizada.

## Contribuição

Sinta-se à vontade para contribuir com este projeto. Para isso, siga os passos:

1.  Faça um fork do repositório.
2.  Crie uma nova branch (`git checkout -b feature/minha-nova-feature`).
3.  Faça suas alterações e commite-as (`git commit -m 'Adiciona nova feature'`).
4.  Envie para a branch original (`git push origin feature/minha-nova-feature`).
5.  Abra um Pull Request.
