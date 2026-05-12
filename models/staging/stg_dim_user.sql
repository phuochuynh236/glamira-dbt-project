with stg_dim_user_rename as
(
    select distinct
        cast(user_id_db as string) as user_id
        , cast(email_address as string) as email_address
        , cast(timestamp_seconds(time_stamp) as datetime) as time_stamp 
    from {{ source("raw", "events") }}
    where 1=1
    and collection = "checkout_success"
)
, stg_dim_user_scd_preprocess as
(
    select 
        user_id
        , email_address
        , cast(time_stamp as date) valid_from
        , cast(lead(time_stamp) over(partition by user_id order by time_stamp asc) as date) valid_to
    from stg_dim_user_rename
)
, stg_dim_user_scd_status as
(
    select
        user_id
        , email_address
        , valid_from
        , valid_to
        , case when valid_to is null then "Y" else "N" end as is_current
    from stg_dim_user_scd_preprocess
)
, stg_dim_user_addkey as
(
    select
        farm_fingerprint(user_id||valid_from) as user_key
        , user_id
        , email_address
        , valid_from
        , valid_to
        , is_current
    from stg_dim_user_scd_status
)
select *
from stg_dim_user_addkey