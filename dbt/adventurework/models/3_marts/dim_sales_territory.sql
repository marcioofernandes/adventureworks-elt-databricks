{{ config(materialized='table') }}

with sales_territory as (

    select
        territoryid
        , territory_description
        , countryregioncode
        , region_group
        , salesytd as territory_sales_ytd
        , saleslastyear as territory_sales
        , costytd as territory_cost_ytd
        , costlastyear as territory_cost_last_year

    from {{ ref('stg_db_sales_salesterritory') }}

)

select
    {{ surrogate_key(['territoryid']) }} as sales_territory_sk
    , territoryid as sales_territory_id
    , territory_description
    , countryregioncode
    , region_group
    , territory_sales_ytd
    , territory_sales
    , territory_cost_ytd
    , territory_cost_last_year

from sales_territory