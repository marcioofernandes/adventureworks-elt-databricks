{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_person_stateprovince') }}

),

renamed as (

    select
        cast(stateprovinceid as int) as stateprovinceid
        , cast(stateprovincecode as string) as stateprovincecode
        , cast(countryregioncode as string) as countryregioncode
        , cast(isonlystateprovinceflag as boolean) as isonlystateprovinceflag
        , cast(name as string) as state_province_name
        , cast(territoryid as int) as territoryid
        -- As colunas rowguid e modifieddate não foram incluídas.

    from source

)

select
    stateprovinceid
    , stateprovincecode
    , countryregioncode
    , isonlystateprovinceflag
    , state_province_name
    , territoryid
from renamed
