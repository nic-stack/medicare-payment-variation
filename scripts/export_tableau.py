"""Write the small summary tables Tableau reads. Run after `dbt build`."""
import duckdb, pathlib
root = pathlib.Path(__file__).resolve().parent.parent
out = root / "outputs"; out.mkdir(exist_ok=True)
c = duckdb.connect(str(root / "cms_claims.duckdb"), read_only=True)
queries = {
    "state_payment": """select g.state_name, g.region, s.geography_id as state, p.procedure_name, p.procedure_category,
        s.procedure_id, case s.place_of_service when 'O' then 'Non-facility (office and other)' else 'Facility' end as place_of_service,
        s.services, s.avg_allowed, s.avg_payment, s.avg_standardized, s.coverage
        from state_payment s join dim_geography g using (geography_id) join dim_procedure p using (procedure_id)
        where comparable order by s.procedure_id, place_of_service, state""",
    "procedure_spread": """select p.procedure_name, p.procedure_category, r.procedure_id,
        case r.place_of_service when 'O' then 'Non-facility (office and other)' else 'Facility' end as place_of_service,
        r.states, r.services, r.mean_payment, r.mean_standardized, r.cv_payment, r.cv_standardized, r.coverage
        from procedure_spread r join dim_procedure p using (procedure_id) order by cv_standardized desc""",
    "state_flags": """select g.state_name, g.region, p.procedure_name, case f.place_of_service when 'O' then 'Non-facility (office and other)' else 'Facility' end as place_of_service, f.services, f.avg_payment, f.avg_standardized, f.gap_actual, f.gap_standardized from state_flags f join dim_geography g using (geography_id) join dim_procedure p using (procedure_id) order by 3, 4, 1""",
    # Long format: one row per measure, so one Tableau view can switch between them.
    "dash_map": """with f as (select g.state_name, g.region, p.procedure_name, p.procedure_category, case f.place_of_service when 'O' then 'Non-facility (office and other)' else 'Facility' end as place_of_service, f.services, f.avg_payment, f.avg_standardized, f.gap_actual, f.gap_standardized
        from state_flags f join dim_geography g using (geography_id) join dim_procedure p using (procedure_id))
        select state_name, region, procedure_name, procedure_category, place_of_service, services, 'Actual payment' as measure, avg_payment as payment, gap_actual as gap_vs_national from f
        union all select state_name, region, procedure_name, procedure_category, place_of_service, services, 'After local cost adjustment', avg_standardized, gap_standardized from f order by 3, 5, 7, 1""",
    "dash_flags": """with f as (select case when p.procedure_id in ('99213','99214','99204') then 'Office visits' else 'Imaging' end as grp, s.* from state_flags s join dim_procedure p using (procedure_id)
        where s.place_of_service = 'O' and p.procedure_id in ('99213','99214','99204','93306','71046'))
        select grp as procedure_group, 'Actual payment' as measure, count(*) filter (gap_actual >= 0.10) as flags from f group by grp
        union all select grp, 'After local cost adjustment', count(*) filter (gap_standardized >= 0.10) from f group by grp order by 1, 2""",
    "dash_spread": """select p.procedure_name, p.procedure_category, case r.place_of_service when 'O' then 'Non-facility (office and other)' else 'Facility' end as place_of_service, x.measure, x.spread
        from procedure_spread r join dim_procedure p using (procedure_id), lateral (values ('Actual payment', r.cv_payment), ('After local cost adjustment', r.cv_standardized)) x(measure, spread) order by 1, 3, 4""",
    "imaging_billing": """select p.procedure_name, b.* exclude (procedure_id) from imaging_billing b join dim_procedure p using (procedure_id) order by 1, 2, 3""",
    "imaging_spread": """select p.procedure_name, s.* exclude (procedure_id) from imaging_spread s join dim_procedure p using (procedure_id) order by 1""",
}
for name, q in queries.items():
    df = c.sql(q).df(); df.to_csv(out / f"{name}.csv", index=False, float_format="%.6g"); print(name, len(df))
