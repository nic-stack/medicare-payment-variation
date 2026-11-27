-- Zero payments are allowed: the patient's deductible can absorb the whole allowed amount (28 rows in 2024).
select * from {{ ref('fact_provider_service') }}
where avg_payment < 0 or avg_allowed <= 0 or avg_payment > avg_allowed + 0.01 or services <= 0
