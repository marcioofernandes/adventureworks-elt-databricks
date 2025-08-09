{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_api_salesorderheader') }}

),

casting_columns as (

    select
        cast(salesorderid as INT) as sales_order_id
        , cast(orderdate as TIMESTAMP) as order_date
        , cast(duedate as TIMESTAMP) as duedate
        , cast(shipdate as TIMESTAMP) as shipdate
        , cast(status as INT) as status
        , cast(onlineorderflag as BOOLEAN) as buy_online
        , cast(salesordernumber as STRING) as sales_order_number
        , cast(purchaseordernumber as STRING) as purchase_order_number
        , cast(accountnumber as STRING) as accountnumber
        , cast(customerid as INT) as customer_id
        , cast(salespersonid as INT) as sales_person_id
        , cast(territoryid as INT) as territory_id
        , cast(billtoaddressid as INT) as billtoadressid
        , cast(shiptoaddressid as INT) as shiptoaddressid
        , cast(shipmethodid as INT) as shipmethodid
        , cast(creditcardid as INT) as creditcardid
        , cast(currencyrateid as INT) as currencyrateid
        , cast(subtotal as decimal(10,2)) as subtotal
        , cast(taxamt as decimal(10,2)) as taxamt
        , cast(freight as decimal(10,2)) as freight
        , cast(totaldue as decimal(10,2)) as totaldue

    from source

)

select * from casting_columns

