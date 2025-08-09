{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_production_productsubcategory') }}

),

renamed as (

    select
        cast(productsubcategoryid as int) as productsubcategoryid
        , cast(productcategoryid as int) as productcategoryid
        , cast(name as string) as subcategory_name
        -- As colunas rowguid e modifieddate não foram incluídas.

    from source

)

select
    productsubcategoryid
    , productcategoryid
    , subcategory_name
from renamed
