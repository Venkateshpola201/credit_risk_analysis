# Loan Credit Risk Analysis — German Credit Data

End-to-end credit risk analytics project: data cleaning, exploratory analysis, SQL analytics layer, and a Power BI dashboard build guide, using a real bank loan portfolio.

## Business Problem
A bank wants to understand which applicant and loan characteristics are associated with credit default, in order to inform underwriting policy and risk-based pricing.

## Dataset
**Statlog (German Credit Data)** — Hofmann, H. (1994). UCI Machine Learning Repository. https://doi.org/10.24432/C5NC77
- 1,000 real loan applicants from a German bank
- 20 attributes (7 numerical, 13 categorical)
- Target: Good (700) / Bad (300) credit risk
- License: CC BY 4.0

## Project Structure
```
credit_risk_project/
├── data/
│   ├── german_credit_raw.csv       # original dataset
│   └── german_credit_clean.csv     # cleaned, feature-engineered dataset
├── notebook/
│   └── credit_risk_analysis.ipynb  # full EDA + cleaning, fully executed
├── sql/
│   ├── 01_schema.sql               # MySQL table schema
│   └── 02_analytical_queries.sql   # 25 analytical queries (CTEs, window functions)
├── powerbi/
│   └── POWERBI_BUILD_GUIDE.md      # DAX measures + dashboard page layout
├── docs/                           # exported chart images from the notebook
└── README.md
```

## Tools Used
Python (pandas, NumPy, matplotlib, seaborn) · MySQL · Power BI · DAX

## Key Findings
- **Overall portfolio default rate: 30%** (300 of 1,000 applicants).
- **Checking account status is the single strongest risk signal**: applicants with a negative checking balance default ~49% of the time, vs. ~12% for applicants with no checking account on file at all — a counterintuitive pattern worth flagging as a selection-effect artifact rather than a causal safety signal.
- **Loan purpose matters**: retraining (44%), furniture/equipment (42%), and new-car loans (38%) show the highest default rates; radio/TV loans are comparatively lower risk (32%).
- **Employment stability shows a clear gradient**: applicants with under 1 year of tenure default at 41%, vs. 22-25% for those with 4+ years.
- **Bad-risk loans carry ~32% higher average credit amount** (₹3,938 DM vs ₹2,985 DM) than good-risk loans, and trend toward longer durations — larger, longer loans carry materially more risk.

## How to Reproduce
1. `notebook/credit_risk_analysis.ipynb` — run top to bottom to regenerate the cleaned CSV and all charts.
2. Load `data/german_credit_clean.csv` into MySQL using `sql/01_schema.sql`, then run `sql/02_analytical_queries.sql` for the full analytical layer.
3. Follow `powerbi/POWERBI_BUILD_GUIDE.md` to build the three-page dashboard in Power BI Desktop.

## Author
Venkatesh Pola
[GitHub](https://github.com/Venkateshpola201) · [LinkedIn](https://linkedin.com/in/venkateshpola)
