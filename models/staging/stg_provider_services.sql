-- Provider file, limited to the ten procedures in scope. One row per provider + procedure + place of service.
select
    Rndrng_NPI                                as npi,
    Rndrng_Prvdr_Type                         as specialty,
    Rndrng_Prvdr_Ent_Cd                       as entity_code,
    Rndrng_Prvdr_State_Abrvtn                 as state,
    HCPCS_Cd                                  as hcpcs_code,
    Place_Of_Srvc                             as place_of_service,
    cast(Tot_Benes as integer)                as beneficiaries,
    cast(Tot_Srvcs as double)                 as services,
    cast(Avg_Mdcr_Alowd_Amt as double)        as avg_allowed,
    cast(Avg_Mdcr_Pymt_Amt as double)         as avg_payment,
    cast(Avg_Mdcr_Stdzd_Amt as double)        as avg_standardized
from {{ source('cms', 'prov_svc') }}
where HCPCS_Cd in (select hcpcs_code from {{ ref('procedures') }})
