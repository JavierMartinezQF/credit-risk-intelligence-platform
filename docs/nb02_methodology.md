# NB02 — Exploratory Data Analysis & Portfolio Risk Analytics

## Scope and reproducibility
This notebook consumes the exact synthetic NB01 CSV archive and the NB00 starter archive. It verifies input SHA-256 hashes, row counts, keys, monthly continuity and monetary reconciliation. It uses no new random draws. Run all cells; upload the two ZIP files when prompted. Python dependencies: pandas, numpy, matplotlib, IPython. The report records source and export hashes. The published run uses the original NB01 archive, not the user's separate Colab export.

## Methodology
- Descriptive statistics: quantiles, skewness, excess kurtosis, p99/median and empirical exceedance; not a fitted power law. Income is loan-weighted.
- Pearson and Spearman correlations: descriptive associations, confounded by simulated product mix.
- Month-end outstanding principal and balance-weighted 90+ DPD; first observed default is not identical to closing delinquency. Stock measures are semi-additive over time.
- Exposure HHI and effective group count; Lorenz curve and Gini across positive-balance borrowers.
- Vintage: fixed origination-cohort denominator, observed first-default MOB; immature cells omitted, paid loans remain in denominator.
- Roll rates: consecutive monthly snapshots only, terminal payoff/writeoff destinations included, no assumption of homogeneous Markov dynamics.
- Discrete Kaplan–Meier net risk vs Aalen–Johansen cumulative incidence with payoff as a competing event; administrative censoring and cohort heterogeneity limit interpretation.
- 12-MOB observed default: only mature origination cohorts; descriptive comparisons by score, DTI, and product. The horizon is based on reporting months, not exactly 365 days.
- Power BI executive fact grain: reporting month × product × geography. Separate analytical tables are not joined across incompatible grains.

## Limitations
The synthetic score strongly determines repayment behavior by construction. Separation between bands is not empirical proof of predictive power. No causal claims, real-market calibration, or IFRS 9 compliance. Later modeling must use temporal validation and address repeat borrowers and leakage. DAX provided as implementation guidance, not executed in Power BI Desktop.

## References
- [Microsoft Learn — Star schema](https://learn.microsoft.com/en-us/power-bi/guidance/star-schema)
- [Austin, Lee & Fine (2016) — Competing risks](https://pubmed.ncbi.nlm.nih.gov/26858290/), statistical method adapted from another application domain.
