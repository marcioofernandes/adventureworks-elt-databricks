{{ config(materialized='view') }}

with sales_order_header as (

    select * from {{ ref('stg_db_sales_salesorderheader') }}

),

sales_order_detail as (

    select * from {{ ref('stg_db_sales_salesorderdetail') }}

),

customers as (

    select * from {{ ref('stg_db_sales_customer') }}

),

persons as (

    select * from {{ ref('stg_db_person_person') }}

),

enriched as (

    select
        -- From sales_order_header
        sales_order_header.sales_order_id as salesorderid
        , sales_order_header.order_date
        , sales_order_header.duedate
        , sales_order_header.shipdate
        , case
            when sales_order_header.status = 1 then 'In process'
            when sales_order_header.status = 2 then 'Approved'
            when sales_order_header.status = 3 then 'Backordered'
            when sales_order_header.status = 4 then 'Rejected'
            when sales_order_header.status = 5 then 'Shipped'
            when sales_order_header.status = 6 then 'Cancelled'
            else 'Unknown'
        end as status
        , case
            when sales_order_header.buy_online = true then 'Online'
            else 'Offline'
        end as online_order
        , sales_order_header.sales_order_number
        , sales_order_header.purchase_order_number
        , sales_order_header.accountnumber
        , sales_order_header.customer_id as customerid
        , sales_order_header.sales_person_id
        , sales_order_header.territory_id
        , sales_order_header.subtotal
        , sales_order_header.taxamt
        , sales_order_header.freight
        , sales_order_header.totaldue
        , sales_order_header.creditcardid
        , sales_order_header.currencyrateid

        -- From sales_order_detail
        , sales_order_detail.salesorderdetailid
        , sales_order_detail.orderqty
        , sales_order_detail.productid
        , sales_order_detail.unitprice
        , sales_order_detail.unitpricediscount
        , sales_order_detail.linetotal

        -- From customer
        , customers.storeid
        , customers.territoryid as customer_territory_id

    from sales_order_header
    left join sales_order_detail on sales_order_header.sales_order_id = sales_order_detail.salesorderid
    left join customers on sales_order_header.customer_id = customers.customerid

)

select * from enriched