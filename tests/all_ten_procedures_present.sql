select count(*) as n from {{ ref('stg_provider_services') }} having count(distinct hcpcs_code) <> 10
