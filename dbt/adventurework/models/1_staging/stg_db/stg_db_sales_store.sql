{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_sales_store') }}

),

renamed as (

    select
        cast(businessentityid as int) as businessentityid
        , cast(name as string) as store_name
        , cast(salespersonid as int) as sales_person_id
        -- As colunas demographics, rowguid e modifieddate não foram incluídas.

    from source

)

select
    businessentityid
    , store_name
    , sales_person_id
from renamed
