select provider_id, procedure_id, place_of_service from {{ ref('fact_provider_service') }} group by all having count(*) > 1
