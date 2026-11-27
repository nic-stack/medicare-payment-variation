select * from {{ ref('fact_provider_service') }} where beneficiaries <= 10
