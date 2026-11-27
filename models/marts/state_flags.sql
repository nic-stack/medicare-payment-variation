-- Each state's average against the national average, on actual and on standardized payment.
-- gap_* is the percent above or below the service-weighted national mean.
select s.procedure_id, s.place_of_service, s.geography_id, s.services, s.avg_payment, s.avg_standardized,
    s.avg_payment / r.mean_payment - 1 as gap_actual,
    s.avg_standardized / r.mean_standardized - 1 as gap_standardized
from {{ ref('state_payment') }} s
join {{ ref('procedure_spread') }} r using (procedure_id, place_of_service)
where s.comparable
