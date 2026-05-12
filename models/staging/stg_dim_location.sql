with stg_dim_location_clean as
(
  select
    ip as ip_location
    , nullif(regexp_replace(country, r"^'", ''),"-") as country_name
    , nullif(regexp_replace(region, r"^'", ''),"-") as region_name
    , nullif(regexp_replace(city, r"^'", ''),"-") as city_name
  from {{ source("raw", "locations") }}
)
, stg_dim_location_treatnull as
(
  select
    ip_location
    , case when country_name is null then "Unknown" else country_name end country_name
    , case when region_name is null then "Unknown" else region_name end region_name
    , case when city_name is null then "Unknown" else city_name end city_name
  from stg_dim_location_clean
)
, stg_dim_location_addkey as
(
  select
    farm_fingerprint(country_name||region_name||city_name) as location_key
    , ip_location
    , country_name
    , region_name
    , city_name
  from stg_dim_location_treatnull
)
select *
from stg_dim_location_addkey