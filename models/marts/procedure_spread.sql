-- How much state averages vary before and after CMS standardization (service-weighted).
with m as (
    select *, sum(services * avg_payment) over w / sum(services) over w as mean_pay,
        sum(services * avg_standardized) over w / sum(services) over w as mean_std
    from {{ ref('state_payment') }} where comparable
    window w as (partition by procedure_id, place_of_service)
)
select procedure_id, place_of_service, count(*) as states, sum(services) as services,
    min(mean_pay) as mean_payment, min(mean_std) as mean_standardized,
    sqrt(sum(services * (avg_payment - mean_pay)^2) / sum(services)) / min(mean_pay) as cv_payment,
    sqrt(sum(services * (avg_standardized - mean_std)^2) / sum(services)) / min(mean_std) as cv_standardized,
    sum(provider_file_services) / sum(services) as coverage
from m group by all
