with stg_fact_sale_order_cast_rename as
(
    select
        cast(user_id_db as string) as user_id
        , cast(device_id as string) as device_id
        , cast(ip as string) as ip_location
        , cast(store_id as string) as store_id
        , cast(replace(order_id, ".", "") as int) as order_id
        , cast(timestamp_seconds(time_stamp) as date) as order_date
        , cast(local_time as datetime) as local_order_time
        , cast(cart_products.product_id as int) as product_id
        , cast(cart_products.amount as int) as amount
        , safe_cast(regexp_replace(replace(replace(cart_products.price, ".", ""), ",", ""), r'[^0-9.-]', "") as numeric) as price
        , cast(cart_products.currency as string) as currency
    from {{ source("raw", "events") }},
    unnest(cart_products) as cart_products
    where 1=1
    and collection = "checkout_success"
)
, stg_fact_sale_order_row_number as
(
select t.*
    , row_number() over(partition by order_id, product_id order by coalesce(price, 0) desc) as rn
from stg_fact_sale_order_cast_rename t
)
, stg_fact_sale_order_addkey as
(
    select
        farm_fingerprint(order_id||product_id) as sale_order_key
        , user_id
        , device_id
        , ip_location
        , store_id
        , order_id
        , order_date
        , local_order_time
        , product_id
        , amount
        , price
        , currency
    from stg_fact_sale_order_row_number
    where rn = 1
)
select *
from stg_fact_sale_order_addkey