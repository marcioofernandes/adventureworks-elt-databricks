{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_sales_currency') }}

),

renamed as (

    select
        cast(currencycode as string) as currencycode
        , cast(name as string) as currency_name
        -- A coluna modifieddate não foi incluída.

    from source

)

select
    currencycode
    , currency_name
from renamed
