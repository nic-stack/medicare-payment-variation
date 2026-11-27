select * from {{ ref('state_payment') }} where provider_file_services > services * 1.0001
