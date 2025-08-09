{{ config(materialized='table') }}

with currency as (
    select
        currencycode
        , currency_name
    from {{ ref('stg_db_sales_currency') }}
),

currency_rate as (
    select
        fromcurrencycode
        , averagerate
        , endofdayrate
        , currencyratedate
        , row_number() over (partition by fromcurrencycode order by currencyratedate desc) as rn
    from {{ ref('stg_db_sales_currencyrate') }}
),

latest_rate as (
    select
        fromcurrencycode
        , averagerate
        , endofdayrate
        , currencyratedate
    from currency_rate
    where rn = 1
),

dim_currency as (
    select
        {{ surrogate_key(['currency.currencycode']) }} as currency_sk
        , currency.currencycode as currency_code
        , currency.currency_name
        , coalesce(latest_rate.averagerate, 1.0) as latest_average_rate
        , coalesce(latest_rate.endofdayrate, 1.0) as latest_endofday_rate
        , latest_rate.currencyratedate as latest_rate_date
    from currency
    left join latest_rate on currency.currencycode = latest_rate.fromcurrencycode
),

-- Adiciona linha default para registros sem moeda aplicável
unioned as (
    select * from dim_currency
    union all
    select
        {{ surrogate_key(["'N/A'"]) }} as currency_sk
        , cast('N/A' as string) as currency_code
        , cast('Not Applicable' as string) as currency_name
        , cast(1.0 as float) as latest_average_rate
        , cast(1.0 as float) as latest_endofday_rate
        , cast(null as date) as latest_rate_date
)

select * from unioned
