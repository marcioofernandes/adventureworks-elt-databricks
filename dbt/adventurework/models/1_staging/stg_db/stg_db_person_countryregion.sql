{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_person_countryregion') }}

),

renamed as (

    select
        cast(countryregioncode as string) as countryregioncode
        , cast(name as string) as country_name
        -- A coluna modifieddate não foi incluída.

    from source

)

select
    countryregioncode
    , country_name
from renamed
