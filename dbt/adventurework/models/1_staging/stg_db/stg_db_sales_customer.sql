{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_sales_customer') }}

),

renamed as (

    select
        cast(customerid as int) as customerid
        , cast(personid as int) as personid
        , cast(storeid as int) as storeid
        , cast(territoryid as int) as territoryid
        , cast(accountnumber as string) as accountnumber
        -- As colunas rowguid e modifieddate não foram incluídas.

    from source

)

select
    customerid
    , personid
    , storeid
    , territoryid
    , accountnumber
from renamed
