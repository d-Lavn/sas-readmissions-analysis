# 30-Day Hospital Readmissions Analysis in SAS

An end-to-end SAS project that imports, cleans, validates, and analyzes about 100,000 synthetic Medicare-style claims to find which patients and hospitals have the highest 30-day readmission rates.

**All data is synthetic. No real patients, hospitals, or claims are included.**

## Key finding

12.4% of eligible hospital stays led to a readmission within 30 days. The rate was 18.0% for patients with heart failure and 11.1% for those without it (adjusted odds ratio 1.71, 95% CI 1.48-1.99).

![Readmission rates with and without each factor](charts/fig1_rates.png)

Read the [one-page report](report.md).

## Skills shown

- **Data preparation:** DATA steps, PROC SQL joins, date handling, and removing duplicates
- **Quality control:** data profiling, cross-table checks, and independent recalculation of the main result
- **Analysis:** descriptive statistics and logistic regression
- **Visualization:** PROC SGPLOT
- **Documentation:** data dictionary, cleaning log, and methods

## Programs

| Program | Purpose |
|---|---|
| `01_import.sas` | Load five CSV files |
| `02_profile.sas` | Find data quality problems |
| `03_clean.sas` | Fix and flag errors |
| `04_build.sas` | Join tables and build the readmission measure |
| `05_validate.sas` | Recalculate the rate with a second method |
| `06_analyze.sas` | Compare groups and hospitals; run the regression |
| `07_visualize.sas` | Create the charts |

## Documentation

- [Data dictionary](docs/data_dictionary.md)
- [Cleaning log](docs/cleaning_log.md)
- [Methods and limitations](docs/methods.md)

## How to run it

1. Create a free SAS OnDemand for Academics account and open SAS Studio.
2. Create a folder named `readmissions` under Files (Home).
3. Upload the CSV files from `data/` into that folder.
4. Run the programs in `programs/` in order.

## About this project

I used Claude, an AI assistant, to generate the synthetic data and to help draft the code and documentation. I ran the programs in SAS Studio and reviewed the results.
