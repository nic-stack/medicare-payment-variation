-- The two CMS files should agree on non-facility services to within 1%.
select p.hcpcs_code, p.s, g.services
from (select hcpcs_code, sum(services) as s from {{ ref('stg_psps') }} group by 1) p
join {{ ref('stg_geo_services') }} g on g.hcpcs_code = p.hcpcs_code and g.geo_level = 'National' and g.place_of_service = 'O'
where abs(p.s / g.services - 1) > 0.01
