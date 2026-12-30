# Data Dictionary

All data is synthetic and covers January 1, 2024 through December 31, 2025. No real patients, hospitals, or claims are included.

## How the tables connect

- `member_id` links members, eligibility, inpatient claims, and pharmacy claims.
- `provider_id` links inpatient claims to providers.

## members_clean (10,000 rows, one per member)

| Variable | Type | Description |
|---|---|---|
| member_id | Text | Unique member identifier |
| birth_date | Date | Missing if the original value was impossible |
| death_date | Date | Date of death in hospital; blank if none recorded |
| sex | Text | F or M |
| race_ethnicity | Text | Asian, Black, Hispanic, Other, Unknown, White |
| state | Text | Two-letter state of residence |
| dual_eligible | Text | Y if enrolled in both Medicare and Medicaid |
| diabetes, chf, copd, ckd | Text | Y if the member has the condition (chf = heart failure, ckd = chronic kidney disease) |
| flag_birth_date | Number | 1 if an impossible birth date was removed |

## eligibility_clean (10,505 rows, one per coverage period)

| Variable | Type | Description |
|---|---|---|
| member_id | Text | Member identifier |
| plan_type | Text | FFS (fee-for-service) or MA (Medicare Advantage) |
| coverage_start, coverage_end | Date | First and last day of coverage |
| flag_dates_swapped | Number | 1 if the dates were reversed and corrected |

## providers_clean (150 rows, one per hospital)

| Variable | Type | Description |
|---|---|---|
| provider_id | Text | Unique hospital identifier |
| provider_name | Text | Fictional hospital name |
| state | Text | Two-letter state |
| ownership | Text | Nonprofit, For-profit, Government |
| bed_count | Number | Number of beds; 5 missing |
| teaching_hospital | Text | Y or N |

## inpatient_clean (10,007 rows, one per hospital stay)

| Variable | Type | Description |
|---|---|---|
| claim_id | Text | Unique claim identifier |
| member_id, provider_id | Text | Links to members and providers |
| admit_date, discharge_date | Date | Start and end of the stay |
| admission_type | Text | Elective, Emergency, Urgent |
| principal_dx | Text | ICD-10-CM code for the main diagnosis |
| discharge_status | Text | 01 home, 02 transfer, 03 skilled nursing facility, 06 home health, 07 left against medical advice, 20 died |
| allowed_amount, paid_amount | Dollars | Amount allowed and amount paid |
| flag_no_discharge | Number | 1 if the discharge date is missing |
| flag_dates_swapped | Number | 1 if the dates were reversed and corrected |
| flag_no_provider | Number | 1 if the hospital is unknown |
| flag_negative_paid | Number | 1 if a negative payment was made positive |

The 40 claims with an unknown member are stored separately in `inpatient_excluded`.

### Diagnosis codes

| Code | Meaning |
|---|---|
| A41.9 | Sepsis |
| E11.65 | Type 2 diabetes with high blood sugar |
| I21.4 | Heart attack (NSTEMI) |
| I50.9 | Heart failure |
| I63.9 | Stroke |
| J18.9 | Pneumonia |
| J44.1 | COPD flare-up |
| M17.11 | Osteoarthritis of the right knee |
| N17.9 | Acute kidney failure |
| S72.001A | Fracture of the right hip (neck of femur) |

## pharmacy_clean (89,953 rows, one per prescription fill)

| Variable | Type | Description |
|---|---|---|
| claim_id | Text | Unique claim identifier |
| member_id | Text | Member identifier |
| fill_date | Date | Date filled |
| drug_code, drug_name, drug_class | Text | Drug details; the codes are fictional |
| days_supply | Number | Missing if the original value was 0 or 999 |
| quantity | Number | Units dispensed |
| paid_amount | Dollars | Amount paid; 350 missing |
| flag_days_supply | Number | 1 if an invalid days supply was removed |
| flag_negative_qty | Number | 1 if a negative quantity was made positive |
| flag_no_payment | Number | 1 if the payment is missing |

## analysis (10,007 rows, one per hospital stay)

Contains the inpatient, member, and hospital fields above (member state is named `member_state`), plus:

| Variable | Type | Description |
|---|---|---|
| covered_30d | Number | 1 if covered for 30 days after discharge, or until death if sooner |
| next_admit | Date | The member's next admission date |
| length_of_stay | Number | Discharge date minus admission date, in days |
| age, age_group | Number, Text | Age at admission |
| index_stay | Number | 1 if the stay counts in the readmission rate |
| readmit_30d | Number | 1 if readmitted within 1-30 days, 0 if not; blank for non-index stays |

## member_summary (10,000 rows, one per member)

| Variable | Type | Description |
|---|---|---|
| member_id | Text | Member identifier |
| admissions, rx_fills | Number | Count of hospital stays and prescription fills |
| inpatient_paid, rx_paid | Dollars | Total payments |

## hospital_rates (one row per hospital with 30 or more index stays)

Contains the hospital ID, name, ownership, and teaching status, plus `index_stays`, `readmissions`, and `readmission_rate`.
