{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_sales_salesorderdetail') }}

),

renamed as (

    select
        cast(salesorderid as int) as salesorderid
        , cast(salesorderdetailid as int) as salesorderdetailid
        , cast(carriertrackingnumber as string) as carriertrackingnumber
        , cast(orderqty as int) as orderqty
        , cast(productid as int) as productid
        , cast(specialofferid as int) as specialofferid
        , cast(unitprice as numeric) as unitprice
        , cast(unitpricediscount as numeric) as unitpricediscount
        , cast(linetotal as numeric) as linetotal
        -- As colunas rowguid e modifieddate não foram incluídas.

    from source

)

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
from renamed
