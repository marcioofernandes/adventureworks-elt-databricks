{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_person_addresstype') }}

),

renamed as (

    select
        cast(addresstypeid as int) as addresstypeid
        , cast(name as string) as address_type
        -- As colunas rowguid e modifieddate não foram incluídas.

    from source

)

select
    addresstypeid
    , address_type
from renamed
