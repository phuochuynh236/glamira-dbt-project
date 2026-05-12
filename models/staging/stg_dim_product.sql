with stg_dim_product_all_product_id as
(
    select distinct cast(cart_products.product_id as int) as product_id
    from {{ source("raw", "events") }},
    unnest(cart_products) as cart_products
)
, stg_dim_product_rename as
(
    select
        a.product_id,
        cast(b.product_name as string) as product_name
    from stg_dim_product_all_product_id a
    left join {{ source("raw", "products")}} b on a.product_id = cast(b.product_id as int)
)
,  stg_dim_product_treatnull as
(
    select
        , product_id
        , case when product_name is null then "Unknown" else product_name end as product_name
    from stg_dim_product_rename
)
, stg_dim_product_addkey as
(
    select
        farm_fingerprint(cast(product_id as string)) as product_key
        , product_id
        , product_name
    from stg_dim_product_treatnull
)
select *
from stg_dim_product_addkey