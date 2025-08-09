{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_person_businessentityaddress') }}

),

renamed as (

    select
        cast (businessentityid as int) as businessentityid
        , cast(addressid as int) as addressid
        , cast(addresstypeid as int) as addresstypeid
        -- As colunas rowguid e modifieddate não foram incluídas.

    from source

)

select
    businessentityid
    , addressid
    , addresstypeid
from renamed