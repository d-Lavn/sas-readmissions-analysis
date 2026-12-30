# Methods

## Question

Which patients and hospitals have the highest 30-day readmission rates?

## Data

Five linked tables of synthetic Medicare-style data for 2024-2025: members, eligibility, providers, inpatient claims, and pharmacy claims. Errors were added on purpose so they could be found and cleaned.

## Definitions

**Index stay:** a hospital stay that counts in the rate. It must have:
- a known discharge date
- a discharge status other than died (20), transferred (02), or left against medical advice (07)
- coverage for 30 days after discharge, or until death if sooner

**Readmission:** any admission, for any reason, 1-30 days after an index discharge. A readmission can also be an index stay if it meets the same rules.

**Readmission rate:** readmissions divided by index stays.

This is a simplified measure. It is not the official CMS readmission measure, which has more exclusions and risk adjustment.

## Analysis

- **Patient groups:** rates by age, sex, race/ethnicity, dual eligibility, four conditions, and diagnosis.
- **Hospitals:** rates for hospitals with 30 or more index stays, compared with a 95% range around the average (normal approximation).
- **Logistic regression:** adjusted odds ratios for age, length of stay, sex, race/ethnicity, dual eligibility, diabetes, heart failure, COPD, and kidney disease. It used 8,820 of the 8,848 index stays; 28 had no valid age.

## Quality control

| Check | Result |
|---|---|
| Imported row counts match the source files | Passed for all 5 tables |
| Joins did not add rows | Passed: 10,007 before and after |
| Rate recalculated with a second method (SQL self-join) | Same result: 1,101 of 8,848 (12.44%) |
| Stay-by-stay comparison of both methods | 0 differences |
| Inpatient payments in claims vs. member summary | Same total: $101,541,322.06 |

## Limitations

- The data is synthetic, and many of the patterns were built in. The results show the method, not real healthcare findings.
- Some members have more than one index stay, but the regression treats stays as independent.
- Hospital rates are not risk-adjusted and rest on small numbers, so differences may reflect chance or patient mix.
- The model separates readmitted and non-readmitted stays only modestly (c-statistic 0.604), so it should not be used for prediction.
- Pharmacy fills were sampled to limit the file size, so they cannot be used to measure medication adherence.
