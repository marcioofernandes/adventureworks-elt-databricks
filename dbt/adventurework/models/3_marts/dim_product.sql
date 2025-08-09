{{ config(materialized='table') }}

with product_source as (

    select
        productid
        , product_name
        , productnumber
        , color
        , product_standard_cost
        , selling_price
        , size
        , weight
        , class
        , style
        , product_subcategory_name
        , category_name
        , sellstartdate
        , sellenddate
        , discontinueddate
    from {{ ref('int_product_category_subcategory_enriched') }}
    ),

dim_product as (

    select
        {{ surrogate_key(['product_source.productid']) }} as product_sk
        , product_source.productid
        , product_source.product_name
        , product_source.productnumber
        , coalesce(product_source.color, 'N/A') as color
        , product_source.product_standard_cost
        , product_source.selling_price as suggested_price
        , (product_source.selling_price - product_source.product_standard_cost) as profit_margin
        , case
            when product_source.selling_price != 0 then
                (product_source.selling_price - product_source.product_standard_cost) / product_source.selling_price
            else null
        end as profit_margin_percentage
        , coalesce(product_source.size, 'N/A') as size
        , product_source.weight
        , case
            when product_source.class = 'H' then 'High'
            when product_source.class = 'M' then 'Medium'
            when product_source.class = 'L' then 'Low'
            else 'Unknown'
        end as class
        , case
            when upper(product_source.style) = 'U' then 'Universal'
            when upper(product_source.style) = 'M' then 'Mens'
            when upper(product_source.style) = 'W' then 'Womens'
            else 'Unknown'
        end as product_gender
        , coalesce(product_source.product_subcategory_name, 'Uncategorized') as product_subcategory
        , coalesce(product_source.category_name, 'Uncategorized') as product_category
        , product_source.sellstartdate
        , product_source.sellenddate
        , product_source.discontinueddate
        , case
            when product_source.discontinueddate is not null then 'Discontinued'
            when product_source.sellenddate is not null then 'Not_Available'
            else 'Available'
        end as product_status
    from product_source

)

select * from dim_product