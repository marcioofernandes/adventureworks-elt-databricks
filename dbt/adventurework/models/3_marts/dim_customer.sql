{{ config(materialized='table') }}

with customer as (

    select
        customerid
        , personid
        , storeid
        , customer_name
        , customer_type
        , customer_email
        , phonenumber
        , addressline1
        , addressline2
        , city
        , state_province_name
        , country_name
        , postalcode
        , store_name

    from {{ ref('int_customer_address_enriched') }}

)

select
    {{ surrogate_key(['customerid']) }} as customer_sk
    , customerid
    , personid
    , storeid
    , customer_name
    , customer_type
    , customer_email
    , phonenumber
    , addressline1
    , addressline2
    , city
    , state_province_name
    , country_name
    , postalcode
    , store_name

from customer
