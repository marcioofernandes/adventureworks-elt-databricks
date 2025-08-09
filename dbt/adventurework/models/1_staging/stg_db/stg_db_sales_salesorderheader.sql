{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_sales_salesorderheader') }}

),

renamed as (

    select
        cast(salesorderid as int) as sales_order_id
        , cast(orderdate as timestamp) as order_date
        , cast(duedate as timestamp) as duedate
        , cast(shipdate as timestamp) as shipdate
        , cast(status as int) as status
        , cast(onlineorderflag as boolean) as buy_online
        , cast(salesordernumber as string) as sales_order_number
        , cast(purchaseordernumber as string) as purchase_order_number
        , cast(accountnumber as string) as accountnumber
        , cast(customerid as int) as customer_id
        , cast(salespersonid as int) as sales_person_id
        , cast(territoryid as int) as territory_id
        , cast(billtoaddressid as int) as billtoaddressid
        , cast(shiptoaddressid as int) as shiptoaddressid
        , cast(shipmethodid as int) as shipmethodid
        , cast(creditcardid as int) as creditcardid
        , cast(currencyrateid as int) as currencyrateid
        , cast(subtotal as numeric) as subtotal
        , cast(taxamt as numeric) as taxamt
        , cast(freight as numeric) as freight
        , cast(totaldue as numeric) as totaldue
        -- As colunas revisionnumber, comment, rowguid e modifieddate não foram incluídas.

    from source

)

select
    sales_order_id
    , order_date
    , duedate
    , shipdate
    , status
    , buy_online
    , sales_order_number
    , purchase_order_number
    , accountnumber
    , customer_id
    , sales_person_id
    , territory_id
    , billtoaddressid
    , shiptoaddressid
    , shipmethodid
    , creditcardid
    , currencyrateid
    , subtotal
    , taxamt
    , freight
    , totaldue
from renamed
