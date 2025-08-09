{{ config(materialized='table') }}

with date as (

    select explode(sequence(to_date('2010-01-01'), to_date('2015-12-31'), interval 1 day)) as date_day

),

dim_date as (

    select
        cast(date_format(date_day, 'yyyyMMdd') as int) as date_key
        , date_day as full_date_alternate_key
        , dayofweek(date_day) as day_number_of_week
        , date_format(date_day, 'EEEE') as day_name_of_week
        , day(date_day) as day_number_of_month
        , dayofyear(date_day) as day_number_of_year
        , weekofyear(date_day) as week_number_of_year
        , month(date_day) as month_number_of_year
        , date_format(date_day, 'MMMM') as month_name
        , quarter(date_day) as calendar_quarter
        , year(date_day) as calendar_year
        , case when month(date_day) <= 6 then 1 else 2 end as calendar_semester
        , quarter(date_day) as fiscal_quarter
        , year(date_day) as fiscal_year
        , case when month(date_day) <= 6 then 1 else 2 end as fiscal_semester

    from date

)

select * from dim_date
