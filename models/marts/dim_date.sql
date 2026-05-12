with dim_date_gen as 
(
    select *
    from unnest(generate_date_array('2020-01-01', '2020-12-31')) as date
)
select
    cast(format_date('%Y%m%d', date) as int64) as date_key,
    date,
    extract(year from date) as year,
    extract(month from date) as month,
    extract(week from date) as week,
    extract(dayofweek from date) as day_of_week,
    case when extract(dayofweek from date) in (1,7) then true else false end as is_weekend
from dim_date_gen