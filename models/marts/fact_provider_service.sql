-- Grain: provider + procedure + place of service, 2024, 50 states and DC.
select
    npi as provider_id, hcpcs_code as procedure_id, state as geography_id, place_of_service,
    beneficiaries, services, avg_allowed, avg_payment, avg_standardized,
    services * avg_payment       as total_payment,
    services * avg_standardized  as total_standardized
from {{ ref('stg_provider_services') }}
where state in (select state from {{ ref('states') }})
