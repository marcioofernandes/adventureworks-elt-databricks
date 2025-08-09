{{ config(materialized='table') }}

with sales_person_enriched as (

    select
        businessentityid
        , sales_person_name
        , projected_sales_quota
        , bonus
        , commissionpct
        , salesytd
        , saleslastyear
        , quotadate
        , historical_sales_quota

    from {{ ref('int_sales_person_territory_enriched') }}

),

person as (

    select
        businessentityid
        , firstname
        , lastname

    from {{ ref('int_person_person') }}

),

dim_person as (

    select
        {{ surrogate_key(['person.businessentityid']) }} as sales_person_sk
        , person.businessentityid as person_id
        , sales_person_enriched.sales_person_name as sales_person_name
        , person.firstname as person_firstname
        , person.lastname as person_lastname
        , sales_person_enriched.projected_sales_quota as sales_quota
        , sales_person_enriched.bonus as bonus
        , sales_person_enriched.commissionpct as commission
        , sales_person_enriched.salesytd as sales_ytd
        , sales_person_enriched.saleslastyear as sales_last_year

    from person
    inner join sales_person_enriched
        on person.businessentityid = sales_person_enriched.businessentityid

)

select * from dim_person