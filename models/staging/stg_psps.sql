-- Billing detail for the two imaging procedures, non-facility only, with what was billed.
-- CMS counts off-campus hospital departments (place 19) as non-facility, so they stay in.
-- Cells CMS leaves blank for privacy have no service count and drop out here.
with p as (
    select HCPCS_CD as hcpcs_code, CARRIER_NUM as carrier, PLACE_OF_SERVICE_CD as place_code,
        coalesce(HCPCS_INITIAL_MODIFIER_CD, '') as m1, coalesce(HCPCS_SECOND_MODIFIER_CD, '') as m2,
        try_cast(PSPS_SUBMITTED_SERVICE_CNT as double) - coalesce(try_cast(PSPS_DENIED_SERVICES_CNT as double), 0) as services,
        try_cast(PSPS_NCH_PAYMENT_AMT as double) as paid
    from {{ source('cms', 'psps') }}
    -- CMS's facility place-of-service codes
    where PLACE_OF_SERVICE_CD not in ('21','22','23','24','26','31','34','41','42','51','52','53','56','61')
)
select *, place_code = '19' as off_campus_hospital,
    case when '26' in (m1, m2) then 'Reading only' when 'TC' in (m1, m2) then 'Scan only' else 'Full service' end as billed
from p where services > 0
