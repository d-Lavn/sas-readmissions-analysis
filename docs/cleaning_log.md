# Data Cleaning Log

Cleaning is done in `03_clean.sas`. The raw tables were not changed. Corrections to dates, amounts, and quantities are marked with a flag variable.

## Row counts

| Table | Raw | Duplicates removed | Moved out | Clean |
|---|---|---|---|---|
| Members | 10,100 | 100 | 0 | 10,000 |
| Eligibility | 10,585 | 80 | 0 | 10,505 |
| Providers | 153 | 3 | 0 | 150 |
| Inpatient claims | 10,197 | 150 | 40 | 10,007 |
| Pharmacy claims | 90,653 | 700 | 0 | 89,953 |

## Issues and actions

Counts are after duplicates were removed.

| Table | Issue | Rows | Action |
|---|---|---|---|
| Members | Sex recorded as "Female" or "male" | 400 | Standardized to F or M |
| Members | State as a full name or in lowercase | 250 | Standardized to two-letter codes |
| Members | Missing race/ethnicity | 300 | Labeled "Unknown" |
| Members | Impossible birth date (1885 or 2031) | 30 | Set to missing |
| Eligibility | Coverage ends before it starts | 40 | Swapped the dates |
| Providers | Name in all caps | 12 | Standardized |
| Providers | Missing bed count | 5 | Left missing |
| Inpatient | Discharge before admission | 60 | Swapped the dates |
| Inpatient | Missing discharge date | 75 | Kept; cannot be an index stay |
| Inpatient | Missing provider ID | 70 | Kept; excluded from hospital comparisons |
| Inpatient | Negative payment | 45 | Changed to positive |
| Inpatient | Member not in the members table | 40 | Moved to `inpatient_excluded` |
| Inpatient | Diagnosis code in lowercase with no decimal | 300 | Standardized |
| Pharmacy | Fill date as MM/DD/YYYY | 800 | Converted to a SAS date |
| Pharmacy | Days supply of 0 or 999 | 200 | Set to missing |
| Pharmacy | Negative quantity | 120 | Changed to positive |
| Pharmacy | Drug name in all caps | 400 | Standardized |
| Pharmacy | Missing payment | 350 | Left missing |

## Assumptions

- **Reversed dates** were treated as entry errors. After swapping, all lengths of stay fell between 1 and 29 days.
- **Negative payments** were treated as sign errors because the allowed amounts were positive and there were no matching original claims. In real claims, a negative payment can be a valid reversal and should be checked with the data source.
- **Missing discharge dates** were treated as errors, not ongoing stays. All 75 claims had a discharge status, and their admissions ran from January 2024 to December 2025.
