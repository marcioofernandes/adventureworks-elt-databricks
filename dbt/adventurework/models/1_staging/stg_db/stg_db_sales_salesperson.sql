{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_sales_salesperson') }}

),

renamed as (

    select
        cast(businessentityid as int) as businessentityid
        , cast(territoryid as int) as territoryid
        , cast(salesquota as numeric) as salesquota
        , cast(bonus as float) as bonus
        , cast(commissionpct as float) as commissionpct
        , cast(salesytd as numeric) as salesytd
        , cast(saleslastyear as numeric) as saleslastyear
        -- As colunas rowguid e modifieddate não foram incluídas.

    from source

)

select
    businessentityid
    , territoryid
    , salesquota
    , bonus
    , commissionpct
    , salesytd
    , saleslastyear
from renamed
