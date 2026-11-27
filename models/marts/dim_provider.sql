-- Names and addresses are left out on purpose: the question does not need them.
select distinct npi as provider_id, specialty, entity_code, state as geography_id
from {{ ref('stg_provider_services') }}
where state in (select state from {{ ref('states') }})
