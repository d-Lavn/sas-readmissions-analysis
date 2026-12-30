%let path = /home/&sysuserid/readmissions;
libname readm "&path";

/* 1. Remove exact duplicates */
proc sort data=readm.members_raw     out=mem  nodupkey; by _all_; run;
proc sort data=readm.eligibility_raw out=elig nodupkey; by _all_; run;
proc sort data=readm.providers_raw   out=prov nodupkey; by _all_; run;
proc sort data=readm.inpatient_raw   out=inp  nodupkey; by _all_; run;
proc sort data=readm.pharmacy_raw    out=rx   nodupkey; by _all_; run;

/* 2. Members */
data readm.members_clean;
  set mem;
  sex = upcase(substr(sex, 1, 1));
  if missing(race_ethnicity) then race_ethnicity = "Unknown";
  state = upcase(state);
  select (state);
    when ("ARIZONA")      state = "AZ";
    when ("CALIFORNIA")   state = "CA";
    when ("FLORIDA")      state = "FL";
    when ("GEORGIA")      state = "GA";
    when ("ILLINOIS")     state = "IL";
    when ("NEW YORK")     state = "NY";
    when ("OHIO")         state = "OH";
    when ("PENNSYLVANIA") state = "PA";
    when ("TENNESSEE")    state = "TN";
    when ("TEXAS")        state = "TX";
    otherwise;
  end;
  flag_birth_date = (birth_date < '01JAN1900'd or birth_date > '01JAN2024'd);
  if flag_birth_date then birth_date = .;
run;

/* 3. Eligibility */
data readm.eligibility_clean;
  set elig;
  flag_dates_swapped = (coverage_end < coverage_start);
  if flag_dates_swapped then do;
    temp = coverage_start;
    coverage_start = coverage_end;
    coverage_end = temp;
  end;
  drop temp;
run;

/* 4. Providers */
data readm.providers_clean;
  set prov;
  provider_name = tranwrd(propcase(provider_name),
                  " " || propcase(state) || " ", " " || state || " ");
run;

/* 5. Inpatient claims */
data inp_fixed;
  set inp;
  length dx $8;
  dx = compress(upcase(principal_dx), ".");
  principal_dx = catx(".", substr(dx, 1, 3), substr(dx, 4));
  flag_no_discharge  = missing(discharge_date);
  flag_dates_swapped = (not missing(discharge_date) and discharge_date < admit_date);
  if flag_dates_swapped then do;
    temp = admit_date;
    admit_date = discharge_date;
    discharge_date = temp;
  end;
  flag_no_provider   = missing(provider_id);
  flag_negative_paid = (. < paid_amount < 0);
  paid_amount = abs(paid_amount);
  drop dx temp;
run;

proc sql;
  create table readm.inpatient_clean as
    select * from inp_fixed
    where member_id in (select member_id from readm.members_clean);
  create table readm.inpatient_excluded as
    select * from inp_fixed
    where member_id not in (select member_id from readm.members_clean);
quit;

/* 6. Pharmacy claims */
data readm.pharmacy_clean;
  set rx;
  if index(fill_date_raw, "/") then fill_date = input(fill_date_raw, mmddyy10.);
  else fill_date = input(fill_date_raw, yymmdd10.);
  format fill_date yymmdd10.;
  drug_name = propcase(drug_name);
  flag_days_supply = (days_supply in (0, 999));
  if flag_days_supply then days_supply = .;
  flag_negative_qty = (. < quantity < 0);
  quantity = abs(quantity);
  if not missing(paid_amount) then flag_no_payment = 0;
  else flag_no_payment = 1;
  drop fill_date_raw;
run;

/* 7. Summary */
title "Clean row counts";
proc sql;
  select memname label="Table", nobs label="Rows" format=comma10.
  from dictionary.tables
  where libname = "READM"
    and (memname like '%CLEAN' or memname like '%EXCLUDED');
quit;

title "Category check after cleaning";
proc freq data=readm.members_clean;
  tables sex race_ethnicity state;
run;
proc freq data=readm.inpatient_clean;
  tables principal_dx flag_dates_swapped flag_no_discharge
         flag_no_provider flag_negative_paid;
run;
title;