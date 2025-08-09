{{ config(materialized='view') }}

with customer as (

    select
        customerid
        , personid
        , storeid
        , territoryid
        , accountnumber

    from {{ ref('stg_db_sales_customer') }}

),

addresstype as (

    select
        addresstypeid
        , address_type

    from {{ ref('stg_db_person_addresstype') }}

),

person as (

    select
        businessentityid
        , complete_name

    from {{ ref('int_person_person') }}

),

person_address as (

    select
        businessentityid
        , addressid
        , addresstypeid

    from {{ ref('stg_db_person_businessentityaddress') }}

),

address as (

    select
        addressid
        , addressline1
        , addressline2
        , city
        , stateprovinceid
        , postalcode

    from {{ ref('stg_db_person_address') }}

),

state_province as (

    select
        stateprovinceid
        , stateprovincecode
        , countryregioncode
        , isonlystateprovinceflag
        , state_province_name
        , territoryid
    from {{ ref('stg_db_person_stateprovince') }}

),

country_region as (

    select
        countryregioncode
        , country_name

    from {{ ref('stg_db_person_countryregion') }}

),

store as (

    select
        businessentityid
        , store_name
        , sales_person_id

    from {{ ref('stg_db_sales_store') }}

),

person_email as (

    select
        businessentityid
        , emailaddressid
        , emailaddress

    from {{ ref('stg_db_person_emailaddress') }}

),

person_phone as (

    select
        businessentityid
        , phonenumber
        , phonenumbertypeid

    from {{ ref('stg_db_person_personphone') }}

),

merged_table as (

    select
        customer.customerid
        , customer.personid
        , customer.storeid

        , coalesce(person.complete_name, store.store_name) as customer_name

        , case
            when customer.personid is null then 'cliente loja'
            when customer.storeid is null then 'cliente pessoa fisica'
            else 'cliente misto'
        end as customer_type

        , case when customer.personid is not null then person_email.emailaddress end as customer_email
        , case when customer.personid is not null then person_phone.phonenumber end as phonenumber

        , address.addressline1
        , address.addressline2
        , address.city
        , state_province.state_province_name
        , country_region.country_name
        , address.postalcode
        , store.store_name

from customer
left join person on customer.personid = person.businessentityid
left join person_email on customer.personid = person_email.businessentityid
left join person_phone on customer.personid = person_phone.businessentityid
left join person_address on customer.personid = person_address.businessentityid and person_address.addresstypeid = 2
left join address on person_address.addressid = address.addressid
left join state_province on address.stateprovinceid = state_province.stateprovinceid
left join country_region on state_province.countryregioncode = country_region.countryregioncode
left join store on customer.storeid = store.businessentityid

)

select * from merged_table