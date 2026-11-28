-- NEXORA Financial | NB00 | PostgreSQL draft; review before executing

BEGIN;

CREATE SCHEMA IF NOT EXISTS nexora;

CREATE TABLE nexora.dim_date (
    date_key INTEGER NOT NULL,
    full_date DATE NOT NULL,
    year INTEGER NOT NULL,
    month INTEGER NOT NULL,
    quarter INTEGER NOT NULL,
    year_month TEXT NOT NULL,
    is_month_end BOOLEAN NOT NULL,
    PRIMARY KEY (date_key),
    CHECK (month BETWEEN 1 AND 12),
    CHECK (quarter BETWEEN 1 AND 4)
);

CREATE TABLE nexora.dim_product (
    product_id TEXT NOT NULL,
    product_name TEXT NOT NULL,
    min_amount_mxn NUMERIC(18,2) NOT NULL,
    max_amount_mxn NUMERIC(18,2) NOT NULL,
    min_term_months INTEGER NOT NULL,
    max_term_months INTEGER NOT NULL,
    min_annual_rate DOUBLE PRECISION NOT NULL,
    max_annual_rate DOUBLE PRECISION NOT NULL,
    PRIMARY KEY (product_id),
    CHECK (min_amount_mxn > 0),
    CHECK (max_amount_mxn >= min_amount_mxn),
    CHECK (min_term_months > 0),
    CHECK (max_term_months >= min_term_months),
    CHECK (min_annual_rate >= 0),
    CHECK (max_annual_rate >= min_annual_rate)
);

CREATE TABLE nexora.dim_geography (
    geography_id TEXT NOT NULL,
    state_name TEXT NOT NULL,
    country TEXT NOT NULL,
    PRIMARY KEY (geography_id)
);

CREATE TABLE nexora.dim_scenario (
    scenario_id TEXT NOT NULL,
    scenario_name TEXT NOT NULL,
    pd_multiplier DOUBLE PRECISION NOT NULL,
    lgd_delta DOUBLE PRECISION NOT NULL,
    unemployment_delta DOUBLE PRECISION NOT NULL,
    policy_rate_delta DOUBLE PRECISION NOT NULL,
    PRIMARY KEY (scenario_id),
    CHECK (pd_multiplier >= 0)
);

CREATE TABLE nexora.dim_customer (
    customer_id TEXT NOT NULL,
    customer_type TEXT NOT NULL,
    PRIMARY KEY (customer_id),
    CHECK (customer_type IN ('PERSON','BUSINESS'))
);

CREATE TABLE nexora.fact_loan (
    loan_id TEXT NOT NULL,
    customer_id TEXT NOT NULL,
    product_id TEXT NOT NULL,
    geography_id TEXT NOT NULL,
    origination_date_key INTEGER NOT NULL,
    maturity_date DATE NOT NULL,
    principal_mxn NUMERIC(18,2) NOT NULL,
    term_months INTEGER NOT NULL,
    annual_rate DOUBLE PRECISION NOT NULL,
    monthly_income_mxn NUMERIC(18,2) NOT NULL,
    monthly_debt_payment_mxn NUMERIC(18,2) NOT NULL,
    origination_dti DOUBLE PRECISION NOT NULL,
    origination_score INTEGER NOT NULL,
    PRIMARY KEY (loan_id),
    FOREIGN KEY (customer_id) REFERENCES nexora.dim_customer (customer_id),
    FOREIGN KEY (product_id) REFERENCES nexora.dim_product (product_id),
    FOREIGN KEY (geography_id) REFERENCES nexora.dim_geography (geography_id),
    FOREIGN KEY (origination_date_key) REFERENCES nexora.dim_date (date_key),
    CHECK (principal_mxn > 0),
    CHECK (term_months > 0),
    CHECK (annual_rate >= 0),
    CHECK (monthly_income_mxn > 0),
    CHECK (monthly_debt_payment_mxn >= 0),
    CHECK (origination_dti >= 0),
    CHECK (origination_score BETWEEN 300 AND 850)
);

CREATE TABLE nexora.fact_monthly_performance (
    loan_id TEXT NOT NULL,
    customer_id TEXT NOT NULL,
    product_id TEXT NOT NULL,
    geography_id TEXT NOT NULL,
    origination_date_key INTEGER NOT NULL,
    reporting_date_key INTEGER NOT NULL,
    months_on_book INTEGER NOT NULL,
    opening_principal_mxn NUMERIC(18,2) NOT NULL,
    disbursement_mxn NUMERIC(18,2) NOT NULL,
    principal_paid_mxn NUMERIC(18,2) NOT NULL,
    interest_paid_mxn NUMERIC(18,2) NOT NULL,
    principal_writeoff_mxn NUMERIC(18,2) NOT NULL,
    closing_principal_mxn NUMERIC(18,2) NOT NULL,
    dpd INTEGER NOT NULL,
    ever_default BOOLEAN NOT NULL,
    first_default_date DATE,
    loan_status TEXT NOT NULL,
    PRIMARY KEY (loan_id, reporting_date_key),
    FOREIGN KEY (customer_id) REFERENCES nexora.dim_customer (customer_id),
    FOREIGN KEY (product_id) REFERENCES nexora.dim_product (product_id),
    FOREIGN KEY (geography_id) REFERENCES nexora.dim_geography (geography_id),
    FOREIGN KEY (origination_date_key) REFERENCES nexora.dim_date (date_key),
    FOREIGN KEY (loan_id) REFERENCES nexora.fact_loan (loan_id),
    FOREIGN KEY (reporting_date_key) REFERENCES nexora.dim_date (date_key),
    CHECK (months_on_book >= 0),
    CHECK (dpd >= 0),
    CHECK (opening_principal_mxn >= 0),
    CHECK (disbursement_mxn >= 0),
    CHECK (principal_paid_mxn >= 0),
    CHECK (interest_paid_mxn >= 0),
    CHECK (principal_writeoff_mxn >= 0),
    CHECK (closing_principal_mxn >= 0),
    CHECK (closing_principal_mxn = opening_principal_mxn + disbursement_mxn - principal_paid_mxn - principal_writeoff_mxn),
    CHECK (loan_status IN ('ACTIVE','PAID','WRITTEN_OFF')),
    CHECK (loan_status = 'ACTIVE' OR closing_principal_mxn = 0),
    CHECK ((ever_default AND first_default_date IS NOT NULL) OR (NOT ever_default AND first_default_date IS NULL))
);

CREATE TABLE nexora.fact_macro_monthly (
    reporting_date_key INTEGER NOT NULL,
    unemployment_rate DOUBLE PRECISION NOT NULL,
    policy_rate DOUBLE PRECISION NOT NULL,
    inflation_yoy DOUBLE PRECISION NOT NULL,
    PRIMARY KEY (reporting_date_key),
    FOREIGN KEY (reporting_date_key) REFERENCES nexora.dim_date (date_key),
    CHECK (unemployment_rate BETWEEN 0 AND 1),
    CHECK (policy_rate >= 0)
);

CREATE TABLE nexora.fact_risk_estimate (
    loan_id TEXT NOT NULL,
    customer_id TEXT NOT NULL,
    product_id TEXT NOT NULL,
    geography_id TEXT NOT NULL,
    origination_date_key INTEGER NOT NULL,
    reporting_date_key INTEGER NOT NULL,
    model_version TEXT NOT NULL,
    pd_12m DOUBLE PRECISION NOT NULL,
    lgd DOUBLE PRECISION NOT NULL,
    ead_mxn NUMERIC(18,2) NOT NULL,
    expected_loss_mxn NUMERIC(18,2) NOT NULL,
    PRIMARY KEY (loan_id, reporting_date_key, model_version),
    FOREIGN KEY (customer_id) REFERENCES nexora.dim_customer (customer_id),
    FOREIGN KEY (product_id) REFERENCES nexora.dim_product (product_id),
    FOREIGN KEY (geography_id) REFERENCES nexora.dim_geography (geography_id),
    FOREIGN KEY (origination_date_key) REFERENCES nexora.dim_date (date_key),
    FOREIGN KEY (loan_id) REFERENCES nexora.fact_loan (loan_id),
    FOREIGN KEY (reporting_date_key) REFERENCES nexora.dim_date (date_key),
    FOREIGN KEY (loan_id, reporting_date_key) REFERENCES nexora.fact_monthly_performance (loan_id, reporting_date_key),
    CHECK (pd_12m BETWEEN 0 AND 1),
    CHECK (lgd BETWEEN 0 AND 1),
    CHECK (ead_mxn >= 0),
    CHECK (expected_loss_mxn >= 0)
);

CREATE TABLE nexora.fact_stress (
    loan_id TEXT NOT NULL,
    customer_id TEXT NOT NULL,
    product_id TEXT NOT NULL,
    geography_id TEXT NOT NULL,
    origination_date_key INTEGER NOT NULL,
    reporting_date_key INTEGER NOT NULL,
    model_version TEXT NOT NULL,
    scenario_id TEXT NOT NULL,
    pd_stress DOUBLE PRECISION NOT NULL,
    lgd_stress DOUBLE PRECISION NOT NULL,
    ead_stress_mxn NUMERIC(18,2) NOT NULL,
    expected_loss_stress_mxn NUMERIC(18,2) NOT NULL,
    PRIMARY KEY (loan_id, reporting_date_key, model_version, scenario_id),
    FOREIGN KEY (customer_id) REFERENCES nexora.dim_customer (customer_id),
    FOREIGN KEY (product_id) REFERENCES nexora.dim_product (product_id),
    FOREIGN KEY (geography_id) REFERENCES nexora.dim_geography (geography_id),
    FOREIGN KEY (origination_date_key) REFERENCES nexora.dim_date (date_key),
    FOREIGN KEY (loan_id) REFERENCES nexora.fact_loan (loan_id),
    FOREIGN KEY (reporting_date_key) REFERENCES nexora.dim_date (date_key),
    FOREIGN KEY (scenario_id) REFERENCES nexora.dim_scenario (scenario_id),
    FOREIGN KEY (loan_id, reporting_date_key, model_version) REFERENCES nexora.fact_risk_estimate (loan_id, reporting_date_key, model_version),
    CHECK (pd_stress BETWEEN 0 AND 1),
    CHECK (lgd_stress BETWEEN 0 AND 1),
    CHECK (ead_stress_mxn >= 0),
    CHECK (expected_loss_stress_mxn >= 0)
);

COMMIT;
