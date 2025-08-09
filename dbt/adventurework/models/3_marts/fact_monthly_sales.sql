{{ config(materialized='table') }}

with month_sales as (

    SELECT
        fact_sales.*
        , dim_sales.calendar_year
        , dim_sales.month_number_of_year

    from {{ ref('fact_sales') }} as fact_sales
    join {{ ref('dim_date') }} as dim_sales
        on fact_sales.date_key = dim_sales.date_key
)

select
    -- Chaves de dimensão para granularidade
    calendar_year
    , month_number_of_year
    , product_key
    , customer_key
    , sales_territory_key
    , store_key
    , currency_key

    -- Métricas agregadas
    , COUNT(DISTINCT sales_order_id) AS total_orders
    , SUM(order_quantity) AS total_order_quantity
    , SUM(linetotal) AS total_line_amount
    , SUM(sales_amount) AS total_sales_amount
    , AVG(sales_amount) AS average_sales_amount

from month_sales
group by
    calendar_year
    , month_number_of_year
    , product_key
    , customer_key
    , sales_territory_key
    , store_key
    , currency_key