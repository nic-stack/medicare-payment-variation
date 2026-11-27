-- CMS's own state and national totals, used as the benchmark.
select
    Rndrng_Prvdr_Geo_Lvl                      as geo_level,
    Rndrng_Prvdr_Geo_Desc                     as geo_name,
    HCPCS_Cd                                  as hcpcs_code,
    Place_Of_Srvc                             as place_of_service,
    cast(Tot_Rndrng_Prvdrs as integer)        as providers,
    cast(Tot_Srvcs as double)                 as services,
    cast(Avg_Mdcr_Alowd_Amt as double)        as avg_allowed,
    cast(Avg_Mdcr_Pymt_Amt as double)         as avg_payment,
    cast(Avg_Mdcr_Stdzd_Amt as double)        as avg_standardized
from {{ source('cms', 'geo') }}
where HCPCS_Cd in (select hcpcs_code from {{ ref('procedures') }})
