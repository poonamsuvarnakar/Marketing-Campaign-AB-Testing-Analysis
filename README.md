# Marketing Campaign Performance & A/B Testing Analysis

## Overview
A MySQL and Python historical comparison of Facebook Ads and Google AdWords campaigns to evaluate conversion performance, advertising efficiency and the relationship between clicks and conversions.

## Business problem
Which advertising channel generates more conversions and offers better cost-effectiveness? The analysis supports evidence-informed campaign optimization and budget planning.

## Dataset
`marketing_campaign.csv` contains 365 daily observations and 17 columns covering January–December 2019. Features include campaign labels, dates, views, clicks, conversions, advertising costs, CTR, conversion rate and cost per click for both platforms. The supplied CSV has no missing values. Original dataset provenance and redistribution permissions should be confirmed before public publication.

## Tools
MySQL 8.0, SQL, Python, Pandas, NumPy, Matplotlib, Seaborn, SciPy, Scikit-learn, Statsmodels and Jupyter Notebook.

## Methodology
0. Import raw CSV into MySQL, profile missing values and duplicates, standardize types, validate records, reshape platform data and calculate aggregate KPIs. Export a notebook-compatible cleaned CSV.
1. Inspect data structure and descriptive statistics; parse dates.
2. Explore click and conversion distributions and daily conversion categories.
3. Calculate Pearson correlations between clicks and conversions.
4. Compare mean daily conversions using Welch's independent-samples t-test.
5. Fit a simple linear regression model for Facebook conversions using clicks.
6. Convert Facebook currency and percentage strings to numeric values and examine weekday, monthly and cost-per-conversion trends.
7. Explore the relationship between advertising spend and conversions using a cointegration test.

## Key findings

| Metric | Facebook | AdWords |
|---|---:|---:|
| Average daily conversions | 11.74 | 5.98 |
| Total conversions | 4,286 | 2,183 |
| Total clicks | 16,078 | 22,040 |
| Total advertising cost | $32,040 | $49,266 |
| Aggregate cost per conversion | $7.48 | $22.57 |
| Click–conversion correlation | 0.87 | 0.45 |

The aggregate cost and total metrics above were calculated directly from the supplied CSV as supplementary descriptive checks; the original notebook does not report all of these comparisons.

- Facebook recorded approximately 96% more conversions and a substantially lower aggregate cost per conversion.
- Welch's t-test returned t = 32.88 and a two-sided p-value of 9.35e-134.
- The Facebook linear regression achieved an in-sample R² of 0.7635 and MSE of 2.02.
- The fitted model estimates approximately 13 conversions for 50 clicks.

## Business recommendations
- Consider testing incremental budget allocation toward Facebook given its historical conversion efficiency.
- Investigate AdWords targeting, creative and landing-page performance.
- Monitor cost per conversion, conversion quality and revenue before scaling.
- Validate findings with a controlled experiment and evaluate regression on held-out data.

## Limitations and future improvements
- This is a historical campaign comparison, not a confirmed randomized A/B experiment; causal conclusions are not supported.
- Observations share dates. A paired analysis and checks for temporal dependence would be more appropriate than assuming independent groups. The notebook's Welch test is two-sided despite its directional alternative hypothesis.
- R² and MSE are training-set metrics, not out-of-sample accuracy. The 80-click prediction extrapolates beyond the observed 15–73 click range.
- Correct weekday labels to Monday–Sunday to match Pandas `dt.weekday`; distinguish cost per conversion (CPA) from cost per click (CPC).
- Cointegration requires appropriate stationarity/integration-order checks before interpreting long-run equilibrium.
- Revenue and profit are not provided, so actual ROI/ROAS cannot be established.

## Repository structure
```text
Marketing-Campaign-AB-Testing-Analysis/
├── AB Testing (Marketing Campaigns).ipynb
├── marketing_campaign.csv
├── marketing_campaign_analysis.sql
├── marketing_campaign_cleaned.csv (generated after SQL export)
├── requirements.txt
└── README.md
```

## SQL data preparation (MySQL 8.0)
1. Open `marketing_campaign_analysis.sql` in MySQL Workbench and run section 1.
2. Right-click `marketing_raw` in the schema and select Table Data Import Wizard. Import `marketing_campaign.csv` into the existing table, mapping all 17 columns. Import once only.
3. Run the remaining sections. Review missing values, invalid records and conflicting dates before export. The source CSV contains no missing values or duplicate dates.
4. Run `SELECT * FROM marketing_python_export ORDER BY Date;` and export the result grid with column headers as `marketing_campaign_cleaned.csv`.
5. Change the notebook's `pd.read_csv('marketing_campaign.csv')` to `pd.read_csv('marketing_campaign_cleaned.csv')`. The export preserves original column names and currency/percentage strings for notebook compatibility.
6. Run all notebook cells and verify results. SQL views also expose numeric values and aggregate KPIs independently.

The SQL script was prepared against the supplied CSV schema; execution in MySQL and notebook rerun are pending.

## How to run
```bash
git clone https://github.com/poonamsuvarnakar/Marketing-Campaign-AB-Testing-Analysis.git
cd Marketing-Campaign-AB-Testing-Analysis
python -m pip install -r requirements.txt
python -m notebook
```
Open `AB Testing (Marketing Campaigns).ipynb` and select **Run All**. Keep the cleaned CSV in the same directory as the notebook after completing the SQL steps.

## Author
Poonam Suvarnakar | [GitHub](https://github.com/poonamsuvarnakar)

## Acknowledgments
If this project is based on a tutorial or third-party dataset, add the original creator, source link and applicable license here before publishing.
