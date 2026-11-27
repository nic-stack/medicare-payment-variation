-- Variation in actual payment across Medicare's carrier areas: all bills, then full-service bills outside hospitals.
-- The payments here are not standardized, so local cost adjustment is still included.
with t as (
    select hcpcs_code, carrier, sum(services) as s, sum(paid) as p,
        sum(services) filter (not off_campus_hospital and billed = 'Full service') as sg,
        sum(paid) filter (not off_campus_hospital and billed = 'Full service') as pg
    from {{ ref('stg_psps') }} group by hcpcs_code, carrier
),
u as (
    select *, p / s as x, pg / sg as xg, sum(p) over w / sum(s) over w as m, sum(pg) over w / sum(sg) over w as mg
    from t window w as (partition by hcpcs_code)
)
select hcpcs_code as procedure_id, count(*) as areas,
    sqrt(sum(s * (x - m)^2) / sum(s)) / min(m) as cv_all_bills,
    sqrt(sum(sg * (xg - mg)^2) / sum(sg)) / min(mg) as cv_full_service_only,
    corr(x, 1 - sg / s) as r_payment_vs_partial_share
from u group by hcpcs_code
