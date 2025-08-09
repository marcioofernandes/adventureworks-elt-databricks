{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_person_person') }}

),

renamed as (

    select
        cast(businessentityid as int) as businessentityid
        , cast(persontype as string) as persontype
        , cast(firstname as string) as firstname
        , cast(middlename as string) as middlename
        , cast(lastname as string) as lastname
        , cast(suffix as string) as suffix
        -- As colunas namestyle, title, emailpromotion, additionalcontactinfo, demographics, rowguid, e modifieddate não foram incluídas.

    from source

)

select
    businessentityid
    , persontype
    , firstname
    , middlename
    , lastname
    , suffix
from renamed
