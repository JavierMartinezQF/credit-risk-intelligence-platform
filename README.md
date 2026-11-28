# NEXORA Financial — Credit Risk Intelligence Platform

**Author:** Javier Martínez González | Javier Martínez QF  
**Status:** v0.3.0 — Exploratory data analysis and portfolio risk analytics completed. Power BI implementation pending.

## Business problem
Design a reproducible credit risk analytics platform for a fictional Mexican fintech. The platform will combine synthetic loan-level origination and monthly performance, quantitative risk modeling, and Power BI reporting to support portfolio monitoring and scenario analysis.

**Scope:** 35,000 synthetic borrowers and 50,000 originated loans (targets), January 2023–December 2025, MXN, four fixed-rate products. No real customer data or lender affiliation. Product parameters are illustrative, not market estimates.

## Current deliverables
- Executable NB00 notebook: project configuration, reference dimensions, data contracts, formulas, validation and documentation.
- Four generated reference tables (calendar, products, geography, scenarios).
- Data dictionary, Power BI relationship specification and optional PostgreSQL DDL.
- Validation report for architecture and reference dimensions; no loan-level observations or trained models yet.

## Planned roadmap
| Module | Scope | Status |
|---|---|---|
| NB00 | Project setup and architecture | Complete |
| NB01 | Synthetic credit data generation | Planned |
| NB02 | Exploratory analysis and data quality | Planned |
| NB03 | Probability of default and validation | Planned |
| NB04 | LGD, EAD and expected loss proxy | Planned |
| NB05 | Stress testing | Planned |
| NB06 | Power BI exports and integration tests | Planned |
| Power BI | Six report pages and PBIP project | Planned |

## Reproduce NB00
1. Clone or download this repository. Open `notebooks/00_Project_Setup.ipynb` in Jupyter, or upload it to Google Colab.
2. Run all cells. Python 3.10+ and its standard library are sufficient for notebook code; Jupyter/Colab provides the execution environment.
3. The notebook writes reference CSVs, configuration, documentation and validation results. Existing files with differing content are not silently overwritten. If you modify a contract, review and version the change explicitly.
4. In Colab, download the generated ZIP from the Files panel before ending the session. The standalone notebook is supplied separately and belongs in `notebooks/` if the ZIP was created from an uploaded notebook.

## Repository layout
```
config/         project parameters and machine-readable contracts
data/reference/ small reference CSVs tracked in Git
data/raw/       generated source events (not tracked)
data/processed/ generated facts (not tracked)
data/exports/   Power BI exports (not tracked)
docs/           architecture, dictionary, relationship map and roadmap
notebooks/      executable research notebooks
sql/            optional PostgreSQL schema
src/            reusable Python modules (planned)
tests/          automated data tests (planned)
powerbi/        Power BI project definitions (planned)
dax/            measures (planned)
themes/         report themes (planned)
assets/         portfolio screenshots (planned)
reports/        validation evidence
```

## Analytical design
Independent fact tables share conformed dimensions. Origination and reporting dates use separate date roles. Balance and loss estimates are semi-additive over time. The default event is first 90+ DPD in this educational simulation. PD uses a 12-month horizon; EAD is a current-principal proxy and LGD is initially synthetic. The simplified PD × LGD × EAD measure is not an IFRS 9 or CNBV provision estimate.

See [architecture](docs/architecture.md), [data dictionary](docs/data_dictionary.csv), [relationships](docs/powerbi_relationships.csv), and [validation report](reports/nb00_validation.json).

## References
- [Microsoft Learn: Star schema](https://learn.microsoft.com/power-bi/guidance/star-schema)
- [Microsoft Learn: Power BI Desktop projects (PBIP)](https://learn.microsoft.com/power-bi/developer/projects/projects-overview)

The synthetic portfolio generator is available in [Notebook 01](notebooks/01_Synthetic_Credit_Data_Generation.ipynb). See [methodology and reproduction instructions](docs/nb01_methodology.md) and the [reference validation report](reports/nb01_validation.json). Full-scale reference run: 35,000 borrowers, 50,000 loans, 588,777 month-end snapshots and 61 passed integrity checks. CSV tested; optional Parquet not tested in the reference environment. All data are synthetic. NB02 and subsequent model stages remain pending.


| Metric | Value |
|---|---:|
| Outstanding principal at 2025-12-31 | MXN 920,112,476.91 |
| Balance-weighted 90+ DPD | 2.60% |
| Active loans | 25,437 |
| Observed defaults (full history) | 5,315 |
| Exposure Gini (active borrowers) | 0.6038 |
| Mature-cohort observed 12-MOB default | 11.25% |

## Disclaimer
Educational research and portfolio demonstration only. Not a production lending, accounting, investment or regulatory system. No reuse license has been selected yet.
