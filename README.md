# PesaPap Growth Analytics

## Project Overview

This project analyses synthetic PesaPap user, transaction and A/B
experiment data to identify growth opportunities and support
data-driven product decisions.

The analysis covers data validation, SQL business questions, KPI
measurement, RFM customer segmentation, cohort retention and
statistical A/B experiment evaluation.

## Headline Recommendation

The experiment results favour Group B. Its observed relative conversion
lift is **31.96%**, with a p-value of **0.005168**
and a 95% confidence interval for absolute lift of
**1.00% to 5.67%**.

Proceed with a controlled rollout of the Group B experience, subject
to operational checks and continued monitoring. The data is synthetic,
so these results should be validated using real customer data before
making a production decision.

## Dataset Description

The project uses three generated CSV datasets.

| Table | Description | Primary Key | Foreign Key |
|---|---|---|---|
| users | Registered users, signup dates, counties and acquisition channels | user_id | None |
| transactions | User transactions, dates, products and amounts | txn_id | user_id references users.user_id |
| experiment | A/B experiment assignment and conversion outcome | user_id | user_id references users.user_id |

### Important Fields

- `users.user_id`: unique registered user identifier.
- `users.signup_date`: date the user registered.
- `users.county`: user's assigned county.
- `users.acquisition_channel`: channel attributed to acquisition.
- `transactions.txn_id`: unique transaction identifier.
- `transactions.user_id`: user who made the transaction.
- `transactions.txn_date`: transaction date.
- `transactions.product`: product used.
- `transactions.amount`: transaction amount.
- `experiment.group`: assigned experiment group A or B.
- `experiment.converted`: binary conversion indicator (1 = converted, 0 = did not convert).

## Project Structure

```text
plp-da-a7-pesapap-growth-analytics/
├── README.md
├── generate_data.py
├── pesapap_analysis.ipynb
├── requirements.txt
├── .gitignore
├── sql/
│   └── queries.sql
├── reports/
│   ├── growth_memo.md
│   ├── kpi_scorecard.csv
│   ├── rfm_segments.csv
│   ├── cohort_retention.csv
│   ├── experiment_group_balance.csv
│   └── experiment_summary.csv
└── figures/
    ├── rfm_segments.png
    ├── cohort_retention.png
    └── experiment_conversion.png
```

## Analysis Performed

1. **Data validation:** checks transaction dates against user signup dates and excludes pre-signup transactions from post-signup analysis.
2. **SQL analysis:** answers business questions about user acquisition, transaction products, spending, monthly trends and changes over time.
3. **KPI scorecard:** measures registered users, active users, transaction counts, transaction value and average transaction value.
4. **RFM segmentation:** groups customers using recency, frequency and monetary value.
5. **Cohort analysis:** measures monthly customer retention and flags incomplete observation periods.
6. **A/B testing:** compares conversion rates, group balance, relative lift, chi-square significance and a 95% confidence interval.

## Key Results

- Registered users: **3,000**
- Active users: **2,716**
- Active user rate: **90.53%**
- Valid post-signup transactions: **8,263**
- Total transaction value: **KES 10,956,778**
- Average transaction value: **KES 1,326.00**
- Group A conversion rate: **10.46%**
- Group B conversion rate: **13.81%**

## How to Run

1. Clone or download this repository.
2. Install the required libraries:

   ```bash
   pip install -r requirements.txt
   ```

3. Run the data generator:

   ```bash
   python generate_data.py
   ```

4. Open `pesapap_analysis.ipynb` in Google Colab or Jupyter Notebook.
5. Run all notebook cells from top to bottom.
6. The notebook creates `pesapap.db`, executes the SQL analysis,
   calculates the KPIs, performs segmentation and cohort analysis,
   and evaluates the experiment.

The generated CSV files and SQLite database are excluded from Git
because they can be recreated using the generator and notebook.

## Main Deliverables

- `sql/queries.sql`: validation and business analysis SQL queries.
- `pesapap_analysis.ipynb`: complete reproducible analysis.
- `reports/growth_memo.md`: executive growth memo.
- `reports/`: exported analysis tables.
- `figures/`: saved analysis charts.

## Limitations

The data is synthetically generated using a fixed random seed and
does not represent actual PesaPap customers or transactions.
The experiment findings demonstrate statistical analysis on simulated
data and should not be treated as proof of real-world product impact.
Cohort periods with partial or future observation coverage are flagged
and should not be interpreted as complete retention measurements.

## Author

PLP Data Analysis Assignment - PesaPap Growth Analytics.
