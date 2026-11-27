select hcpcs_code as procedure_id, case when off_campus_hospital then 'Off-campus hospital' else 'Office and other' end as setting,
    billed, sum(services) as services, sum(services) / sum(sum(services)) over (partition by hcpcs_code) as share,
    sum(paid) / sum(services) as avg_payment
from {{ ref('stg_psps') }} group by hcpcs_code, setting, billed
