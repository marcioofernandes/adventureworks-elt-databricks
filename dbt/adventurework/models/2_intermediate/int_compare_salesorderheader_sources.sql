{{ config(materialized='view') }}

with orderheader_api as (

    select
        sales_order_id
        , order_date
        , duedate
        , shipdate
        , status
        , buy_online
        , sales_order_number
        , purchase_order_number
        , accountnumber
        , customer_id
        , sales_person_id
        , territory_id
        , billtoadressid
        , shiptoaddressid
        , shipmethodid
        , creditcardid
        , currencyrateid
        , subtotal
        , taxamt
        , freight
        , totaldue

    from {{ ref('stg_api_salesorderheader') }}

),

orderheader_db as (

    select
        sales_order_id
        , order_date
        , duedate
        , shipdate
        , status
        , buy_online
        , sales_order_number
        , purchase_order_number
        , accountnumber
        , customer_id
        , sales_person_id
        , territory_id
        , billtoaddressid
        , shiptoaddressid
        , shipmethodid
        , creditcardid
        , currencyrateid
        , subtotal
        , taxamt
        , freight
        , totaldue

    from {{ ref('stg_db_sales_salesorderheader') }}

),

merged_table as (

    select DISTINCT * from orderheader_api
    union
    select DISTINCT * from orderheader_db

)

select * from merged_table