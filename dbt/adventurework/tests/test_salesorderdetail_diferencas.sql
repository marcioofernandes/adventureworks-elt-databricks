
WITH ids_db AS (

    SELECT DISTINCT salesorderid FROM {{ ref('stg_db_sales_salesorderdetail') }}

),

ids_api AS (

    SELECT DISTINCT salesorderid FROM {{ ref('stg_api_salesorderdetail') }}

),

missing_in_db AS (

    SELECT salesorderid FROM ids_api
    WHERE salesorderid NOT IN (SELECT salesorderid FROM ids_db)

),


missing_in_api AS (

    SELECT salesorderid FROM ids_db
    WHERE salesorderid NOT IN (SELECT salesorderid FROM ids_api)

)

SELECT * FROM missing_in_db
UNION ALL
SELECT * FROM missing_in_api
