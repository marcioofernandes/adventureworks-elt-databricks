{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_person_emailaddress') }}

),

renamed as (

    select
        cast (businessentityid as int) as businessentityid
        , cast(emailaddressid as int) as emailaddressid
        , cast(emailaddress as string) as emailaddress
        -- As colunas rowguid e modifieddate não foram incluídas.

    from source

)

select
    businessentityid
    , emailaddressid
    , emailaddress
from renamed
