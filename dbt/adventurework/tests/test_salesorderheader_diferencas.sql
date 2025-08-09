WITH ids_db AS (

    SELECT DISTINCT sales_order_id FROM {{ ref('stg_db_sales_salesorderheader') }}

),

ids_api AS (

    SELECT DISTINCT sales_order_id FROM {{ ref('stg_api_salesorderheader') }}
),

missing_in_db AS (

    SELECT sales_order_id FROM ids_api
    WHERE sales_order_id NOT IN (SELECT sales_order_id FROM ids_db)

),

missing_in_api AS (

    SELECT sales_order_id FROM ids_db
    WHERE sales_order_id NOT IN (SELECT sales_order_id FROM ids_api)

)

SELECT * FROM missing_in_db
UNION ALL
SELECT * FROM missing_in_api
