{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_sales_salespersonquotahistory') }}

),

renamed as (

    select
        cast(businessentityid as int) as businessentityid
        , cast(quotadate as timestamp) as quotadate
        , cast(salesquota as numeric) as salesquota
        -- As colunas rowguid e modifieddate não foram incluídas.

    from source

)

select
    businessentityid
    , quotadate
    , salesquota
from renamed