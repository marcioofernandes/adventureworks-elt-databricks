{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_api_salesorderdetail') }}

),

casting_columns as (

    select
        cast(salesorderid as int) as salesorderid
        , cast(salesorderdetailid as int) as salesorderdetailid
        , cast(carriertrackingnumber as string) as carriertrackingnumber
        , cast(orderqty as int) as orderqty
        , cast(productid as int) as productid
        , cast(specialofferid as int) as specialofferid
        , cast(unitprice as decimal(10,2)) as unitprice
        , cast(unitpricediscount as decimal(10,2)) as unitpricediscount
        , cast(linetotal as decimal(10,2)) as linetotal

    from source

)

select * from casting_columns

