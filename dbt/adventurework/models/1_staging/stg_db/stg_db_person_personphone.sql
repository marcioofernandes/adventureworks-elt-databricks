{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_person_personphone') }}

),

renamed as (

    select
        cast(businessentityid as int) as businessentityid
        , cast(phonenumber as string) as phonenumber
        , cast(phonenumbertypeid as int) as phonenumbertypeid
        -- A coluna modifieddate não foi incluída.

    from source

)

select
    businessentityid
    , phonenumber
    , phonenumbertypeid
from renamed
