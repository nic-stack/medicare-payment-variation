select hcpcs_code as procedure_id, procedure_name, procedure_category from {{ ref('procedures') }}
