%let path = /home/&sysuserid/readmissions;
libname readm "&path";

data readm.members_raw;
  infile "&path/members.csv" dsd truncover firstobs=2;
  length member_id $7 sex $6 race_ethnicity $8 state $12
         dual_eligible diabetes chf copd ckd $1;
  input member_id birth_date :yymmdd10. death_date :yymmdd10. sex
        race_ethnicity state dual_eligible diabetes chf copd ckd;
  format birth_date death_date yymmdd10.;
run;

data readm.eligibility_raw;
  infile "&path/eligibility.csv" dsd truncover firstobs=2;
  length member_id $7 plan_type $3;
  input member_id plan_type coverage_start :yymmdd10. coverage_end :yymmdd10.;
  format coverage_start coverage_end yymmdd10.;
run;

data readm.providers_raw;
  infile "&path/providers.csv" dsd truncover firstobs=2;
  length provider_id $5 provider_name $50 state $2 ownership $10 teaching_hospital $1;
  input provider_id provider_name state ownership bed_count teaching_hospital;
run;

data readm.inpatient_raw;
  infile "&path/inpatient_claims.csv" dsd truncover firstobs=2;
  length claim_id $9 member_id $7 provider_id $5 admission_type $9
         principal_dx $8 discharge_status $2;
  input claim_id member_id provider_id admit_date :yymmdd10.
        discharge_date :yymmdd10. admission_type principal_dx
        discharge_status allowed_amount paid_amount;
  format admit_date discharge_date yymmdd10. allowed_amount paid_amount dollar12.2;
run;

/* fill_date stays as text for now because its format needs checking */
data readm.pharmacy_raw;
  infile "&path/pharmacy_claims.csv" dsd truncover firstobs=2;
  length claim_id $9 member_id $7 fill_date_raw $10 drug_code $5
         drug_name $15 drug_class $25;
  input claim_id member_id fill_date_raw drug_code drug_name drug_class
        days_supply quantity paid_amount;
  format paid_amount dollar12.2;
run;

title "Imported row counts";
proc sql;
  select memname label="Table", nobs label="Rows" format=comma10.
  from dictionary.tables
  where libname = "READM";
quit;
title;