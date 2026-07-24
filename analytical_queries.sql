-- =====================================================================
-- Loan Credit Risk Analysis — 25 Analytical Queries (MySQL syntax)
-- Database: credit_risk_db | Table: loan_applicants
-- =====================================================================

-- 1. Overall portfolio default rate
SELECT
    COUNT(*) AS total_applicants,
    SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) AS bad_risk_count,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants;

-- 2. Default rate by loan purpose, ranked
SELECT
    purpose,
    COUNT(*) AS applicants,
    SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) AS defaults,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants
GROUP BY purpose
ORDER BY default_rate_pct DESC;

-- 3. Default rate by checking account status
SELECT
    status AS checking_account_status,
    COUNT(*) AS applicants,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants
GROUP BY status
ORDER BY default_rate_pct DESC;

-- 4. Default rate by employment stability
SELECT
    employment_stability,
    COUNT(*) AS applicants,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants
GROUP BY employment_stability
ORDER BY default_rate_pct DESC;

-- 5. Default rate by age band
SELECT
    age_band,
    COUNT(*) AS applicants,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants
GROUP BY age_band
ORDER BY age_band;

-- 6. Default rate by housing type
SELECT
    housing,
    COUNT(*) AS applicants,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants
GROUP BY housing
ORDER BY default_rate_pct DESC;

-- 7. Average credit amount: Good vs Bad risk
SELECT
    risk_label,
    ROUND(AVG(credit_amount_dm), 2) AS avg_credit_amount,
    ROUND(AVG(loan_duration_months), 1) AS avg_duration_months
FROM loan_applicants
GROUP BY risk_label;

-- 8. Loan purpose x risk cross-tab (portfolio exposure)
SELECT
    purpose,
    SUM(CASE WHEN risk_label = 'Good' THEN credit_amount_dm ELSE 0 END) AS good_risk_exposure_dm,
    SUM(CASE WHEN risk_label = 'Bad' THEN credit_amount_dm ELSE 0 END) AS bad_risk_exposure_dm,
    SUM(credit_amount_dm) AS total_exposure_dm
FROM loan_applicants
GROUP BY purpose
ORDER BY total_exposure_dm DESC;

-- 9. High-risk segment identification (default rate > overall average), using CTE
WITH portfolio_avg AS (
    SELECT AVG(CASE WHEN credit_risk = 0 THEN 1.0 ELSE 0 END) * 100 AS avg_default_rate
    FROM loan_applicants
),
purpose_risk AS (
    SELECT purpose,
           COUNT(*) AS applicants,
           ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
    FROM loan_applicants
    GROUP BY purpose
)
SELECT pr.purpose, pr.applicants, pr.default_rate_pct, pa.avg_default_rate
FROM purpose_risk pr, portfolio_avg pa
WHERE pr.default_rate_pct > pa.avg_default_rate
ORDER BY pr.default_rate_pct DESC;

-- 10. Applicants with multiple existing credits and their default rate
SELECT
    existing_credits_count,
    COUNT(*) AS applicants,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants
GROUP BY existing_credits_count
ORDER BY existing_credits_count;

-- 11. Foreign worker vs non-foreign worker default comparison
SELECT
    foreign_worker,
    COUNT(*) AS applicants,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants
GROUP BY foreign_worker;

-- 12. Installment burden (% of income) vs risk
SELECT
    installment_pct_of_income,
    COUNT(*) AS applicants,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct,
    ROUND(AVG(credit_amount_dm), 2) AS avg_credit_amount
FROM loan_applicants
GROUP BY installment_pct_of_income
ORDER BY installment_pct_of_income;

-- 13. Credit amount decile analysis using window function (NTILE)
SELECT
    applicant_id,
    credit_amount_dm,
    risk_label,
    NTILE(10) OVER (ORDER BY credit_amount_dm) AS credit_amount_decile
FROM loan_applicants
ORDER BY credit_amount_dm DESC
LIMIT 20;

-- 14. Default rate by credit amount decile (uses query 13 logic as subquery)
SELECT
    decile,
    COUNT(*) AS applicants,
    ROUND(AVG(credit_amount_dm), 2) AS avg_amount_in_decile,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM (
    SELECT
        credit_amount_dm,
        credit_risk,
        NTILE(10) OVER (ORDER BY credit_amount_dm) AS decile
    FROM loan_applicants
) t
GROUP BY decile
ORDER BY decile;

-- 15. Rank applicants within each purpose by credit amount (window function)
SELECT
    applicant_id,
    purpose,
    credit_amount_dm,
    risk_label,
    RANK() OVER (PARTITION BY purpose ORDER BY credit_amount_dm DESC) AS rank_within_purpose
FROM loan_applicants
ORDER BY purpose, rank_within_purpose
LIMIT 30;

-- 16. Running cumulative exposure ordered by credit amount (window function)
SELECT
    applicant_id,
    credit_amount_dm,
    SUM(credit_amount_dm) OVER (ORDER BY credit_amount_dm ROWS UNBOUNDED PRECEDING) AS cumulative_exposure_dm
FROM loan_applicants
ORDER BY credit_amount_dm
LIMIT 20;

-- 17. Credit history vs risk label
SELECT
    credit_history,
    COUNT(*) AS applicants,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants
GROUP BY credit_history
ORDER BY default_rate_pct DESC;

-- 18. Savings account level vs risk
SELECT
    savings,
    COUNT(*) AS applicants,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants
GROUP BY savings
ORDER BY default_rate_pct DESC;

-- 19. Personal status/sex segment analysis
SELECT
    personal_status_sex,
    COUNT(*) AS applicants,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants
GROUP BY personal_status_sex
ORDER BY default_rate_pct DESC;

-- 20. Job category vs risk and average credit amount
SELECT
    job,
    COUNT(*) AS applicants,
    ROUND(AVG(credit_amount_dm), 2) AS avg_credit_amount,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants
GROUP BY job
ORDER BY default_rate_pct DESC;

-- 21. Applicants with no checking account AND short employment (compound high-risk segment)
SELECT
    COUNT(*) AS segment_applicants,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct,
    ROUND(AVG(credit_amount_dm), 2) AS avg_credit_amount
FROM loan_applicants
WHERE has_no_checking_account = 0
  AND employment_stability IN ('Under 1 year', 'Unemployed');

-- 22. Top 10 highest-risk-exposure applicants (Bad risk, largest amounts)
SELECT
    applicant_id, purpose, credit_amount_dm, loan_duration_months,
    employment_stability, age, risk_label
FROM loan_applicants
WHERE risk_label = 'Bad'
ORDER BY credit_amount_dm DESC
LIMIT 10;

-- 23. Loan-to-duration ratio (monthly burden proxy) distribution by risk
SELECT
    risk_label,
    ROUND(AVG(loan_to_duration_ratio), 2) AS avg_monthly_burden,
    ROUND(MIN(loan_to_duration_ratio), 2) AS min_monthly_burden,
    ROUND(MAX(loan_to_duration_ratio), 2) AS max_monthly_burden
FROM loan_applicants
GROUP BY risk_label;

-- 24. Dependents count vs default rate
SELECT
    dependents_count,
    COUNT(*) AS applicants,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants
GROUP BY dependents_count;

-- 25. Property type vs risk (collateral quality signal)
SELECT
    property,
    COUNT(*) AS applicants,
    ROUND(AVG(credit_amount_dm), 2) AS avg_credit_amount,
    ROUND(SUM(CASE WHEN credit_risk = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM loan_applicants
GROUP BY property
ORDER BY default_rate_pct DESC;
