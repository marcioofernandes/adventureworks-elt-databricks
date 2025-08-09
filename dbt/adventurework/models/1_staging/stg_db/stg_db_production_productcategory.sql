{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_production_productcategory') }}

),

renamed as (

    select
        cast(productcategoryid as int) as productcategoryid
        , cast(name as string) as category_name
        -- As colunas rowguid e modifieddate não foram incluídas.

    from source

)

select
    productcategoryid
    , category_name
from renamed
