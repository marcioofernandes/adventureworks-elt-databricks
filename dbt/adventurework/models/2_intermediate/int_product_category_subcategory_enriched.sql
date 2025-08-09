{{ config(materialized='view') }}

with product as (

    select
        productid
        , product_name
        , productnumber
        , color
        , standardcost as product_standard_cost
        , selling_price
        , size
        , weight
        , class
        , style
        , productsubcategoryid
        , productmodelid
        , sellstartdate
        , sellenddate
        , discontinueddate

    from {{ ref('stg_db_production_product') }}

),

product_category as (

    select
        productcategoryid
        , category_name
    from {{ ref('stg_db_production_productcategory') }}

),

product_subcategory as (

    select
        productsubcategoryid
        , productcategoryid
        , subcategory_name as product_subcategory_name
    from {{ ref('stg_db_production_productsubcategory') }}

),

merged_table as (

    select
        product.productid
        , product.product_name
        , product.productnumber
        , product.color
        , product.product_standard_cost
        , product.selling_price
        , product.size
        , product.weight
        , product.class
        , product.style
        , product.sellstartdate
        , product.sellenddate
        , product.discontinueddate
        , product_subcategory.product_subcategory_name
        , product_category.category_name

    from product
    left join product_subcategory on product.productsubcategoryid = product_subcategory.productsubcategoryid
    left join product_category on product_subcategory.productcategoryid = product_category.productcategoryid

)

select * from merged_table


