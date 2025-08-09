{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_sales_currencyrate') }}

),

renamed as (

    select
        cast(currencyrateid as int) as currencyrateid
        , cast(currencyratedate as timestamp) as currencyratedate
        , cast(fromcurrencycode as string) as fromcurrencycode
        , cast(tocurrencycode as string) as tocurrencycode
        , cast(averagerate as float) as averagerate
        , cast(endofdayrate as float) as endofdayrate
        -- A coluna modifieddate não foi incluída.

    from source

)

select
    currencyrateid
    , currencyratedate
    , fromcurrencycode
    , tocurrencycode
    , averagerate
    , endofdayrate
from renamed
