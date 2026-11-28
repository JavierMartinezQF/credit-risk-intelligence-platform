# Data architecture | v0.1.0

## Pipeline
Synthetic event generation (NB01) → quality checks → feature/label construction → model estimates → stress scenarios → Power BI exports. Reference data and machine-readable contracts are versioned; generated facts are rebuilt from seed and configuration.

```mermaid
flowchart LR
  Config[Configuration and reference data] --> Sim[NB01 loan and payment simulation]
  Sim --> QA[Quality checks]
  QA --> Model[NB03-NB05 risk models]
  QA --> BI[Power BI star schema]
  Model --> BI
  BI --> Portfolio[Portfolio reports]
```

## Semantic model
```mermaid
flowchart LR
  C[DimCustomer] --> L[FactLoan]
  P[DimProduct] --> L
  G[DimGeography] --> L
  O[DimOriginationDate] --> L
  C --> M[FactMonthlyPerformance]
  P --> M
  G --> M
  O --> M
  R[DimReportingDate] --> M
  R --> Macro[FactMacroMonthly]
  C --> E[FactRiskEstimate]
  P --> E
  G --> E
  O --> E
  R --> E
  C --> S[FactStress]
  P --> S
  G --> S
  O --> S
  R --> S
  X[DimScenario] --> S
```
All arrows indicate single-direction dimension filters, 1:many. Use two physical copies/references of dim_date for the date roles. Do not add direct fact-to-fact relationships in Power BI. SQL foreign keys are integrity rules rather than BI filter rules. Filter one reporting date, model version and (for stress) scenario before aggregating stock metrics. Loan-level drill-through dimension is deferred.

## Grain and temporal rules
- FactLoan: loan ID; attributes observed at origination. Maturity may extend past cutoff.
- FactMonthlyPerformance: loan ID and month-end; includes terminal paid/writeoff month and excludes subsequent months. Balance roll-forward must reconcile to cents. DPD is measured from oldest unpaid due date; first default is the first observed day with DPD >= 90. Preserve history even if cured; paid DPD=0 and writeoff retains pre-close DPD.
- FactMacroMonthly: national month-end, synthetic rates in decimal fractions.
- FactRiskEstimate: loan, reporting month and model version; only positive outstanding exposures; PD=1 for already-defaulted exposure is a loss-proxy convention, not a model forecast.
- FactStress: risk estimate key plus scenario; scenario parameters are sensitivity assumptions, not forecasts.
- Point-in-time features must precede or equal score date. First-default labels require a full 12-month follow-up window in the initial experiment; exclude previously defaulted exposures and use temporal, leakage-aware validation. Paid loans without default count as non-events. A longer simulation may be needed for independent validation windows.

## Quality gates for future data
1. Unique primary keys, foreign keys and matching copied loan attributes.
2. Valid observation dates and chronological event order; no post-closure snapshots.
3. Principal reconciliation, nonnegative balances, contract terms within product ranges.
4. DPD recomputed from due/payment events; monotonic ever-default and stable first-default date.
5. Probability bounds, nonnegative exposure and loss formula reconciliation; baseline stress equals baseline loss (within rounding tolerance).
6. Point-in-time feature availability and temporal split audit.
7. Power BI relationship, total, month-end and scenario filter tests.

## Limitations
No real data or empirical calibration. No post-writeoff recovery ledger, discounted cash flows, IFRS 9 staging, regulatory capital, or production scoring. DDL and semantic model specifications are generated but not tested in PostgreSQL or Power BI at this stage. The simulation assumptions are subject to revision. See data_dictionary.csv for field-level definitions.
