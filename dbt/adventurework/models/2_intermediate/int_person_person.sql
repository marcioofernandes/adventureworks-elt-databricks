{{ config(materialized='ephemeral') }}

with person as (

    select
        businessentityid
        , firstname
        , middlename
        , lastname
        , suffix
        , trim(concat_ws(' ', firstname, middlename, lastname, suffix)) as complete_name

    from {{ ref('stg_db_person_person') }}

)

select * from person