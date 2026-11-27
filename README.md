# Where Does Medicare Pay More for the Same Procedure? (2024)

**Adjusting for local cost clears every high-payment flag for office visits (14 to 0), but only 4 of 13 for imaging.**

**Real, public data:** CMS Medicare Physician & Other Practitioners, 2024. A dbt + DuckDB pipeline reads the full 9.78 million-row provider file and keeps 1.73 million rows for ten common procedures in the 50 states and DC.

📊 **[Open the live dashboard on Tableau Public](https://public.tableau.com/views/medicare_dashboard/Dashboard)** · workbook file: [`tableau/medicare_dashboard.twbx`](tableau/medicare_dashboard.twbx)

[![Tableau dashboard comparing Medicare payments across states](docs/dashboard.png)](https://public.tableau.com/views/medicare_dashboard/Dashboard)

## The question

A health plan's analytics manager (an illustrative scenario) wants to compare Medicare payments across states without mistaking local costs for high prices. Where does Medicare pay more for the same procedure, and how much of the gap is just local cost adjustment?

| High-payment visit flags | High-payment imaging flags | Imaging billed in part | Automated data tests |
|:-:|:-:|:-:|:-:|
| **14 → 0** | **13 → 9** | **55%** of chest X-rays, **20%** of heart ultrasounds | **19**, all passing |

📄 **[One-page brief](docs/brief.md)**

*Flag = a state 10% or more above the national average, before → after local cost adjustment (non-facility; three visit procedures and two imaging). Spread = how much state average payments vary (standard deviation ÷ mean, weighted by services). Imaging shares are for services CMS counts as non-facility.*

## What this shows

- **For visits and therapy, most of the state gap is local cost adjustment.** Once CMS removes geographic adjustments, the spread for an established patient visit falls from 8.7% to 3.1%, and for physical therapy from 6.1% to 1.6%.
- **Non-facility imaging is the exception.** The spread stays at 13.2% for chest X-rays and 10.0% for heart ultrasounds.
- **Much of that is what was billed.** A provider can bill for the scan, the reading, or both. Chest X-rays average about $7 for the reading, $15 for the scan and $22 for both. Areas with more partial bills have lower averages (r = −0.87 and −0.90).
- **"Non-facility" isn't the same as "office".** CMS counts off-campus hospital departments as non-facility. They are 10% of these heart ultrasounds, all billed as reading only.
- **Comparing only full-service bills outside hospitals shrinks the gap:** from 19.3% to 10.8% for chest X-rays, and from 15.6% to 9.1% for heart ultrasounds. Those figures use actual payments, so local cost adjustment is still in them. For rough comparison, actual payments for office visits vary by 8.7% across states.

## Where Medicare pays most and least

Average Medicare payment (non-facility). The last two columns compare each state with the national average, before and after local cost adjustment.

| Procedure | State | Actual | Adjusted | vs. national, actual | vs. national, adjusted |
|---|---|--:|--:|--:|--:|
| Established patient visit (moderate) | Alaska (highest) | $101.38 | $81.98 | +21.0% | −3.4% |
| | Maine (lowest) | $67.83 | $73.81 | −19.0% | −13.0% |
| Physical therapy | Alaska (highest) | $22.78 | $17.60 | +29.9% | +2.0% |
| | Alabama (lowest) | $15.82 | $16.84 | −9.8% | −2.4% |
| Chest X-ray | New Jersey (highest) | $21.69 | $19.39 | +34.2% | +20.2% |
| | Maine (lowest) | $10.50 | $10.47 | −35.0% | −35.1% |
| Heart ultrasound | DC (highest) | $161.43 | $139.80 | +25.4% | +13.1% |
| | Vermont (lowest) | $66.67 | $68.34 | −48.2% | −44.7% |

## Recommendation

1. **Flag visits on the standardized amount,** not raw averages.
2. **Don't flag imaging on an average.** Separate full, reading-only and scan-only bills first.
3. **Don't set rates with the standardized amount.** It removes real local costs, so use it to compare places and use local Medicare rates when pricing.

## How I checked the numbers

- **Two CMS files agree:** non-facility imaging services match to 99.5% (chest X-ray) and 99.8% (heart ultrasound). The build fails if the gap passes 1%.
- **Provider totals never exceed CMS's state totals.** CMS hides rows with 10 or fewer patients, so the provider file holds 92–99.7% of published services, except facility new-patient visits at 81%.
- **19 data tests** cover keys, relationships, allowed values, payment ranges and the checks above.
- **An explanation that failed:** I first tested whether radiologists' share of imaging explained the gap. It didn't (r = −0.12 and −0.28), so I went to the billing modifiers instead.

## Limits

- Associations between areas don't prove why providers bill the way they do.
- Payments exclude the patient's share, so deductibles may affect some differences.
- The imaging test uses Medicare's 57 carrier areas, not states, and may include territories.
- Medicare Advantage is not included, and a provider's state comes from its registration, not from where care happened.
- Services with 10 or fewer patients per provider are hidden by CMS.

## How it's built

| Layer | What it does |
|---|---|
| `scripts/` | Download CMS files; export summary tables for Tableau |
| `seeds/` | The ten procedures (plain-language labels) and the states |
| `models/staging/` | Filter, rename and cast three CMS files |
| `models/marts/` | Star schema (`fact_provider_service`, `dim_provider`, `dim_procedure`, `dim_geography`) and summary tables |
| `tests/` | Business-rule checks |
| `outputs/` | Summary tables used by the dashboard |
| `tableau/` | The Tableau dashboard (packaged workbook with its data) |

Provider names and addresses are left out because the question doesn't need them.

**To run it** (needs about 3.5 GB of disk):

```
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
./scripts/download_cms.sh
python3 scripts/pull_psps.py
.venv/bin/dbt build --profiles-dir .
.venv/bin/python scripts/export_tableau.py
```

**Tools:** SQL, dbt, DuckDB, Python, Tableau Public.

**Sources:** CMS [by provider and service](https://data.cms.gov/provider-summary-by-type-of-service/medicare-physician-other-practitioners/medicare-physician-other-practitioners-by-provider-and-service), [by geography and service](https://data.cms.gov/provider-summary-by-type-of-service/medicare-physician-other-practitioners/medicare-physician-other-practitioners-by-geography-and-service) and Physician/Supplier Procedure Summary, 2024. CPT is a registered trademark of the American Medical Association.

**Author:** Nicolette Mtisi. Not affiliated with CMS.
