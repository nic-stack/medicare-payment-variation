# Adjusting for local cost clears every high-payment flag for visits, but few for imaging

*An illustrative scenario, written for an analytics manager at a health plan. The data is real; the manager is not.*

**The decision:** which states to flag for a closer look when comparing Medicare payments, and which measure to flag them on.

## Answer

A "flag" is a state paying 10% or more above the national average for a procedure.

| Non-facility services | Flags on actual payment | Flags after local cost adjustment |
|---|:-:|:-:|
| Office visits (3 procedures) | 14 | **0** |
| Imaging (chest X-ray, heart ultrasound) | 13 | **9** |

- **Visits:** high-payment states mostly look high because of local cost. Alaska pays 21% above average for an established patient visit, and 3% below after adjustment.
- **Imaging:** adjustment doesn't settle it, because the average mixes different bills. Only 45% of chest X-rays and 80% of heart ultrasounds are full-service bills outside hospitals. The rest cover the scan or the reading only.

## What to do

1. **Flag visits on the standardized amount.** Raw averages would raise 14 flags that disappear once local cost is removed.
2. **Don't flag imaging on an average.** Split full, reading-only and scan-only bills first. That cuts the spread across Medicare's carrier areas from 19.3% to 10.8% for chest X-rays and from 15.6% to 9.1% for heart ultrasounds.
3. **Don't set rates with the standardized amount.** It removes real local costs. Use it to compare places, and use local Medicare rates when pricing a contract.

## How sure

- **Measured:** the flags, the adjustment and the billing shares. Two CMS files agree on imaging services within 0.5%.
- **Judgment:** the 10% threshold. At 5%, visit flags go 19 to 0, but imaging flags go 17 to 21, so the imaging point gets stronger.
- **Not shown:** why providers bill in parts, or whether any state is overpaid. Seven low-payment visit flags remain after adjustment, including Maine and North Dakota, and aren't explained yet.
- **Not the plan's own claims:** this is traditional Medicare, 2024. A plan's contracts may differ.
