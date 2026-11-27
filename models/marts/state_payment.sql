-- CMS's published state averages for each procedure and place of service, plus how much of the
-- state's volume the provider file covers (it leaves out rows with 10 or fewer patients).
-- 'comparable' keeps combinations with at least 1 million services nationally and all 51 states.
with geo as (
    select s.state as geography_id, g.*
    from {{ ref('stg_geo_services') }} g
    join {{ ref('states') }} s on g.geo_name = s.state_name
    where g.geo_level = 'State'
),
prov as (
    select geography_id, procedure_id, place_of_service, sum(services) as provider_file_services,
           sum(total_payment) / sum(services) as provider_file_avg_payment
    from {{ ref('fact_provider_service') }} group by all
)
select
    g.geography_id, g.hcpcs_code as procedure_id, g.place_of_service, g.services, g.avg_allowed,
    g.avg_payment, g.avg_standardized,
    p.provider_file_services, p.provider_file_avg_payment,
    p.provider_file_services / g.services as coverage,
    sum(g.services) over w >= 1e6 and count(*) over w = 51 as comparable
from geo g
left join prov p on p.geography_id = g.geography_id and p.procedure_id = g.hcpcs_code
    and p.place_of_service = g.place_of_service
window w as (partition by g.hcpcs_code, g.place_of_service)
