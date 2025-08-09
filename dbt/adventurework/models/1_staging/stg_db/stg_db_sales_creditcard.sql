{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_sales_creditcard') }}

),

renamed as (

    select
        cast(creditcardid as int) as creditcardid
        , cast(cardtype as string) as creditcard_name
        , cast(cardnumber as string) as cardnumber
        , cast(expmonth as int) as expmonth
        , cast(expyear as int) as expyear
        -- A coluna modifieddate não foi incluída.

    from source

)

select
    creditcardid
    , creditcard_name
    , cardnumber
    , expmonth
    , expyear
from renamed
