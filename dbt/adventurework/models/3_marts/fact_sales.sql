{{ config(materialized='table') }}

with orders as (
    select * from {{ ref('int_orders_enriched') }}
),

dim_product as (
    select * from {{ ref('dim_product') }}
),

dim_customer as (
    select * from {{ ref('dim_customer') }}
),

dim_sales_territory as (
    select * from {{ ref('dim_sales_territory') }}
),

dim_credit_card as (
    select * from {{ ref('dim_credit_card') }}
),

dim_currency as (
    select * from {{ ref('dim_currency') }}
),

dim_sales_person as (
    select * from {{ ref('dim_sales_person') }}
),

dim_store as (
    select * from {{ ref('dim_store') }}
),

currency_rate as (
    select
        currencyrateid
        , fromcurrencycode
        , tocurrencycode
        , currencyratedate
        , averagerate
        , endofdayrate

    from {{ ref('stg_db_sales_currencyrate') }}
),

merged_table as (

    select
        -- Surrogate Keys
        cast(date_format(orders.order_date, 'yyyyMMdd') as int) as date_key
        , dim_product.product_sk as product_key
        , dim_customer.customer_sk as customer_key
        , dim_sales_territory.sales_territory_sk as sales_territory_key
        , dim_credit_card.credit_card_sk as credit_card_key
        , dim_currency.currency_sk as currency_key
        , dim_sales_person.sales_person_sk as sales_person_key
        , dim_store.store_sk as store_key

        -- Degenerate Dimensions
        , orders.salesorderid as sales_order_id
        , orders.salesorderdetailid as sales_order_detail_id
        , orders.sales_order_number
        , orders.purchase_order_number

        -- Measures
        , orders.orderqty as order_quantity
        , orders.unitprice
        , orders.unitpricediscount
        , orders.linetotal
        , orders.subtotal
        , orders.taxamt as tax_amount
        , orders.freight
        , orders.totaldue as sales_amount

        -- Other attributes
        , orders.order_date
        , orders.duedate
        , orders.shipdate
        , orders.status
        , orders.online_order

    from orders
    left join dim_product
        on orders.productid = dim_product.productid
    left join dim_customer
        on orders.customerid = dim_customer.customerid
    left join dim_sales_territory
        on orders.territory_id = dim_sales_territory.sales_territory_id
    left join dim_credit_card
        on orders.creditcardid = dim_credit_card.creditcard_id
    left join currency_rate
        on orders.currencyrateid = currency_rate.currencyrateid
    left join dim_currency
        on coalesce(currency_rate.fromcurrencycode, 'USD') = dim_currency.currency_code
    left join dim_sales_person
        on orders.sales_person_id = dim_sales_person.person_id
    left join dim_store
        on orders.storeid = dim_store.store_id

)

select * from merged_table
