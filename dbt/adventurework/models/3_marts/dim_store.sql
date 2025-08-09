{{ config(materialized='table') }}

with store as (
    select
        businessentityid as store_id
        , store_name
        , sales_person_id as salespersonid


    from {{ ref('stg_db_sales_store') }}
),

sales_person as (
    select
        businessentityid as salespersonid
        , {{ surrogate_key(['businessentityid']) }} as sales_person_sk

    from {{ ref('stg_db_sales_salesperson') }}
)

select
    {{ surrogate_key(['store.store_id']) }} as store_sk
    , store.store_id
    , store.store_name
    , store.salespersonid
    , sales_person.sales_person_sk

from store
left join sales_person on store.salespersonid = sales_person.salespersonid