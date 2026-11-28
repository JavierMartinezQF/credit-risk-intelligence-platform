# Power BI — Executive Risk Overview

## Setup
Extract `NEXORA_NB02_Analytics.zip` locally. Import only `tables/fact_executive_monthly.csv`, `tables/dim_date.csv`, `tables/dim_product.csv`, `tables/dim_geography.csv` for the first page. Use Import mode; CSV locale English (United States) for decimal-point numbers. Keep IDs as text except date keys as whole numbers; full_date as Date; is_month_end as Boolean; monetary fields as decimal/fixed decimal. Mark dim_date as a date table using full_date. Create active 1:* single-direction relationships from dim_date[date_key] to fact_executive_monthly[reporting_date_key], dim_product[product_id] to fact[product_id], dim_geography[geography_id] to fact[geography_id] (fact = fact_executive_monthly). Disable automatic ambiguous relationships. Import `themes/nexora_executive.json` via View > Themes > Browse for themes. Create each measure from `dax/nb02_executive_measures.dax` individually. If local DAX settings use semicolons, adapt separators.

## Layout
16:9 page, title NEXORA Financial | Executive Risk Overview, subtitle synthetic portfolio. Top row: Outstanding Balance, 90+ DPD Ratio, Active Loans, Originated Loans, Observed New Defaults. Add year/month, product and state slicers. Date slicer should select complete months. Trend: year_month on X, Outstanding Balance on Y; second chart 90+ DPD Ratio. Bar chart product_name vs Outstanding Balance; state_name vs Outstanding Balance. Lower chart year_month vs Disbursed MXN and Principal Writeoffs MXN. Use reporting cutoff card or subtitle. Originated Loans and Observed New Defaults refer to selected period, while balances/active loans refer to last visible month end. Do not sum ratios or balances across months. Separate vintage and survival tables for future pages.

## Acceptance test — no filters (all months, all products, all states)
- Reporting Cutoff: 20251231
- Outstanding Balance: 920,112,476.91 MXN
- 90+ DPD Ratio: 2.5969%
- Active Loans: 25,437
- Originated Loans: 50,000
- Observed New Defaults: 5,315

Verify December 2025 filter keeps the first three snapshot KPIs and changes the two period counts. Product/state filters must change balances and counts without changing the selected month-end cutoff. The DAX has not been run in Desktop; validate in the local installation before publication. No PBIX is included.
