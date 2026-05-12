with revenue_by_product as
(
    select
        e.product_name
        , sum(a.price * a.amount * b.usd_rate_2020_12_31) as total_revenue_usd
    from marts.fact_sale_order a
    left join marts.dim_currency b on a.currency_code = b.currency_code
    -- left join marts.dim_location c on a.location_key = c.location_key
    -- left join marts.dim_date d on a.order_date_key = d.date_key
    left join marts.dim_product e on a.product_key = e.product_key
    group by e.product_name
    order by total_revenue_usd desc
)
select *
from revenue_by_product
limit 10