# NB01 | Synthetic credit data generation

**Status:** implemented; full-scale CSV simulation and 61 integrity checks passed in the reference environment. Parquet export is optional and was not exercised in that environment. The notebook has not been run in Google Colab by the author yet.

## Reproduce
Open `notebooks/01_Synthetic_Credit_Data_Generation.ipynb` in Colab or Jupyter. Supply the original NB00 starter ZIP if prompted, or set `PROJECT_ROOT` to the local repository. Execute all cells in order. Dependencies are in `requirements-nb01.txt`. The notebook reads NB00 configuration and reference files without modifying them. Generated data are ignored by Git. Keep the data ZIP locally or in private Drive for the next notebook.

## Methods
- Lognormal borrower income, beta debt burden and borrower-level latent fragility; score and loan pricing depend on borrower attributes.
- Monthly macro AR(1) factor; all values are synthetic.
- Fixed contractual amortization in integer cents; first due at the end of the month after origination. No fees, tax, penalty interest, capitalization or recalculation of interest in arrears.
- Monthly payments applied to oldest dues first (interest before principal); partial payment, nonpayment, prepayment and terminal writeoff. Defaults occur at 90 DPD before month-end payment; writeoff at 180 DPD after payment. No post-writeoff recovery.
- Month-end snapshots satisfy opening + disbursement − principal collections − writeoff = closing principal. DPD is checked against event-ledger due dates. The current controls do not independently replay every FIFO allocation from raw events.

## Outputs (reference run)
| Table | Grain | Rows |
|---|---|---:|
| dim_customer | Borrower | 35,000 |
| fact_loan | Loan | 50,000 |
| fact_macro_monthly | Month | 36 |
| fact_monthly_performance | Loan/month | 588,777 |
| loan_payment_events | Loan/month | 588,777 |

The auxiliary event ledger uses integer cents (`*_cents`), ISO dates and YYYYMMDD reporting keys; it is not an additional Power BI relationship. Its columns include scheduled principal and interest, FIFO cash, prepayment, allocated principal and interest, writeoff, waived interest, oldest unpaid dates before/after payment, and before/after DPD. The contracted facts use MXN and decimal fraction rates. The event ledger records the monthly allocation totals rather than a transaction-level payment history. Reference report: `reports/nb01_validation.json`.

## Limitations and next steps
No external calibration, real borrower data, empirical default forecasts, affordability aggregation across simultaneous loans or IFRS 9 compliance. 5,315 observed defaults are not a 12-month PD; 90+ DPD balance ratio is an operational metric. NB02 will profile distributions, vintage and censoring; NB03 requires point-in-time labels and leakage-aware temporal validation. The historical window may need expansion for a robust independent holdout.
