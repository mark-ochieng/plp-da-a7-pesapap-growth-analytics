# PesaPap Growth Analytics

## Project Overview

This project analyzes PesaPap fintech user activity, transaction performance, customer segments, cohort retention and an A/B experiment using Python, SQL and statistical analysis.

The objective is to identify growth opportunities and provide data-driven recommendations for improving customer conversion and engagement.

## Dataset Description

The project uses three generated datasets.

| Table | Description | Primary Key | Foreign Key |
|---|---|---|---|
| users | User registration, county and acquisition channel | user_id | None |
| transactions | User transactions, dates, products and amounts | txn_id | user_id references users |
| experiment | Experiment group and conversion outcome | user_id | user_id references users |

## Project Files

- `generate_data.py`: Generates the datasets using seed 77.
- `pesapap_analysis.ipynb`: Data validation, SQL execution, KPI scorecard, RFM segmentation, cohort retention and experiment analysis.
- `sql/queries.sql`: SQL validation and business analysis queries.
- `reports/growth_memo.md`: Business findings and growth recommendations.
- `requirements.txt`: Required Python libraries.
- `.gitignore`: Excludes generated datasets and database files.

## How to Run

1. Clone or download this repository.
2. Install dependencies:

   `pip install -r requirements.txt`

3. Run the data generator:

   `python generate_data.py`

4. Open `pesapap_analysis.ipynb` in Google Colab or Jupyter Notebook.
5. Run all cells from top to bottom.

The notebook creates the SQLite database and executes the SQL analysis.

## Headline Findings

- 3,000 registered users were analyzed.
- 2,716 users completed at least one valid transaction.
- 8,263 valid transactions generated KES 10,956,778.
- The user activity rate was 90.53%.
- Group B achieved a 13.81% conversion rate compared with 10.46% for Group A.
- The experiment showed a statistically significant conversion improvement (p = 0.0052).

## Headline Recommendation

Consider a controlled rollout of the Group B treatment while monitoring conversion performance. Prioritize re-engagement campaigns for customers in the Needs Attention and At Risk segments.

## Data Quality Limitation

A total of 3,737 transactions occurred before the corresponding users' signup dates. These transactions were excluded from transaction-based analysis, leaving 8,263 valid transactions.

See `reports/growth_memo.md` for the detailed findings, recommendations and caveats.
