{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_person_address') }}

),

renamed as (

    select
        cast(addressid as int) as addressid
        , cast(addressline1 as string) as addressline1
        , cast(addressline2 as string) as addressline2
        , cast(city as string) as city
        , cast(stateprovinceid as int) as stateprovinceid
        , cast(postalcode as string) as postalcode
        -- As colunas modifieddate, rowguid e spatiallocation não foram incluídas.

    from source

)

select
    addressid
    , addressline1
    , addressline2
    , city
    , stateprovinceid
    , postalcode
from renamed
