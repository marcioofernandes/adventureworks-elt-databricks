{{ config(materialized='view') }}

with source as (

    select * from {{ source('dev_marcio_fernandes', 'raw_db_production_product') }}

),

renamed as (

    select
        cast(productid as int) as productid
        , cast(name as string) as product_name
        , cast(productnumber as string) as productnumber
        , cast(makeflag as boolean) as makeflag
        , cast(finishedgoodsflag as boolean) as finishedgoodsflag
        , cast(color as string) as color
        , cast(safetystocklevel as int) as safetystocklevel
        , cast(reorderpoint as int) as reorderpoint
        , cast(standardcost as numeric) as standardcost
        , cast(listprice as numeric) as selling_price
        , cast(size as string) as size
        , cast(weight as float) as weight
        , cast(productline as string) as productline
        , cast(class as string) as class
        , cast(style as string) as style
        , cast(productsubcategoryid as int) as productsubcategoryid
        , cast(productmodelid as int) as productmodelid
        , cast(sellstartdate as timestamp) as sellstartdate
        , cast(sellenddate as timestamp) as sellenddate
        , cast(discontinueddate as timestamp) as discontinueddate
        -- As colunas rowguid e modifieddate não foram incluídas.

    from source

)

select
    productid
    , product_name
    , productnumber
    , makeflag
    , finishedgoodsflag
    , color
    , safetystocklevel
    , reorderpoint
    , standardcost
    , selling_price
    , size
    , weight
    , productline
    , class
    , style
    , productsubcategoryid
    , productmodelid
    , sellstartdate
    , sellenddate
    , discontinueddate
from renamed
