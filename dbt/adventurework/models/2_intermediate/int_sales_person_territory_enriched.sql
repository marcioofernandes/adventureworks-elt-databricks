{{ config(materialized='view') }}

with sales_person as (

    select
        businessentityid
        , territoryid
        , salesquota as projected_sales_quota
        , bonus
        , commissionpct
        , salesytd
        , saleslastyear

    from {{ ref('stg_db_sales_salesperson') }}

),

person as (

    select
        businessentityid
        , complete_name

    from {{ ref('int_person_person') }}

),

sales_person_quota_history_ranked as (

    select
        businessentityid
        , quotadate
        , salesquota as historical_sales_quota
        , row_number() over (
            partition by businessentityid
            order by quotadate desc
        ) as row_num

    from {{ ref('stg_db_sales_salespersonquotahistory') }}

),

latest_quota_history as (

    select
        businessentityid
        , quotadate
        , historical_sales_quota

    from sales_person_quota_history_ranked
    where row_num = 1

),

sales_territory as (
    select
        territoryid,
        territory_description,
        region_group
    from {{ ref('stg_db_sales_salesterritory') }}
),

merged_table as (

    select
        sales_person.businessentityid,
        sales_territory.territory_description,
        sales_territory.region_group,
        person.complete_name as sales_person_name,
        sales_person.projected_sales_quota,
        sales_person.bonus,
        sales_person.commissionpct,
        sales_person.salesytd,
        sales_person.saleslastyear,
        latest_quota_history.quotadate,
        latest_quota_history.historical_sales_quota

    from sales_person
    left join person on sales_person.businessentityid = person.businessentityid
    left join latest_quota_history on sales_person.businessentityid = latest_quota_history.businessentityid
    left join sales_territory on sales_person.territoryid = sales_territory.territoryid

)

select * from merged_table
