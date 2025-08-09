{{ config(materialized='view') }}

with orderdetail_db as (

    select
        salesorderid
        , salesorderdetailid
        , carriertrackingnumber
        , orderqty
        , productid
        , specialofferid
        , unitprice
        , unitpricediscount
        , linetotal

    from {{ ref('stg_db_sales_salesorderdetail') }}

),

orderdetail_api as (

    select
        salesorderid
        , salesorderdetailid
        , carriertrackingnumber
        , orderqty
        , productid
        , specialofferid
        , unitprice
        , unitpricediscount
        , linetotal

    from {{ ref('stg_api_salesorderdetail') }}

),

merged_table as (

    select DISTINCT * from orderdetail_db
    union
    select DISTINCT * from orderdetail_api

)

select * from merged_table
