{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_sales_salesterritory') }}

),

renamed as (

    select
        cast(territoryid as int) as territoryid
        , cast(name as string) as territory_description
        , cast(countryregioncode as string) as countryregioncode
        , cast("group" as string) as region_group
        , cast(salesytd as numeric) as salesytd
        , cast(saleslastyear as numeric) as saleslastyear
        , cast(costytd as numeric) as costytd
        , cast(costlastyear as numeric) as costlastyear
        -- As colunas rowguid e modifieddate não foram incluídas.

    from source

)

select
    territoryid
    , territory_description
    , countryregioncode
    , region_group
    , salesytd
    , saleslastyear
    , costytd
    , costlastyear
from renamed
