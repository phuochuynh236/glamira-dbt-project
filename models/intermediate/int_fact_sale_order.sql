with int_fact_sale_order_enrich as
(
    select
        f.sale_order_key
        , f.user_id
        , d3.user_key
        , f.device_id
        , f.ip_location
        , d1.location_key
        , f.store_id
        , f.order_id
        , f.order_date
        , cast(format_date('%Y%m%d', f.order_date) as int64) as order_date_key
        , f.local_order_time
        , f.product_id
        , d2.product_key
        , f.amount
        , f.price
        , upper(to_hex(cast(f.currency as bytes))) as currency_hex
    from staging.stg_fact_sale_order f
    left join staging.stg_dim_location d1 on f.ip_location = d1.ip_location
    left join staging.stg_dim_product d2 on f.product_id = d2.product_id
    left join staging.stg_dim_user d3 on f.user_id = d3.user_id and d3.is_current = "Y"
)
, int_fact_sale_order_enrich_currency_code as
(
    select
        f.*
        , r.currency_code
    from int_fact_sale_order_enrich f
    left join reference.bridge_currency_map r on f.currency_hex = r.currency_hex
)
select *
from int_fact_sale_order_enrich_currency_code