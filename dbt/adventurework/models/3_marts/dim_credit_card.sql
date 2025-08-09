{{ config(materialized='table') }}

with credit_card as (

    select
        creditcardid
        , creditcard_name
        , cardnumber
        , expmonth
        , expyear
    from {{ ref('stg_db_sales_creditcard') }}

)

select
    {{ surrogate_key(['credit_card.creditcardid']) }} as credit_card_sk
    , credit_card.creditcardid as creditcard_id
    , credit_card.creditcard_name
    , credit_card.cardnumber as creditcard_number
    , credit_card.expmonth as creditcard_expmonth
    , credit_card.expyear as creditcard_expyear

from credit_card