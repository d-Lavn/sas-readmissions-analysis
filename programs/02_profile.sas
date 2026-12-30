%let path = /home/&sysuserid/readmissions;
libname readm "&path";

title "Members: category values";
proc freq data=readm.members_raw;
  tables sex race_ethnicity state / missing;
run;

title "Date ranges and missing dates";
proc sql;
  select "Birth date" as field length=20, min(birth_date) as earliest format=yymmdd10.,
         max(birth_date) as latest format=yymmdd10., nmiss(birth_date) as missing
    from readm.members_raw
  union all
  select "Admit date", min(admit_date), max(admit_date), nmiss(admit_date)
    from readm.inpatient_raw
  union all
  select "Discharge date", min(discharge_date), max(discharge_date), nmiss(discharge_date)
    from readm.inpatient_raw;
quit;

title "Inpatient claims: numeric ranges";
proc means data=readm.inpatient_raw n nmiss min mean max;
  var allowed_amount paid_amount;
run;

title "Inpatient claims: diagnosis codes";
proc freq data=readm.inpatient_raw;
  tables principal_dx / missing;
run;

title "Pharmacy claims: numeric ranges";
proc means data=readm.pharmacy_raw n nmiss min mean max;
  var days_supply quantity paid_amount;
run;

title "Rows vs. unique claim IDs";
proc sql;
  select "Inpatient" as source length=10, count(*) as total_rows,
         count(distinct claim_id) as unique_ids from readm.inpatient_raw
  union all
  select "Pharmacy", count(*), count(distinct claim_id) from readm.pharmacy_raw;
quit;
title;

title "Cross-column and cross-table checks";
proc sql;
  select "Discharge before admission" as issue length=45, count(*) as rows
    from readm.inpatient_raw
    where not missing(discharge_date) and discharge_date < admit_date
  union all
  select "Missing provider ID", count(*)
    from readm.inpatient_raw where missing(provider_id)
  union all
  select "Inpatient member not in members table", count(*)
    from readm.inpatient_raw
    where member_id not in (select member_id from readm.members_raw)
  union all
  select "Coverage ends before it starts", count(*)
    from readm.eligibility_raw where coverage_end < coverage_start
  union all
  select "Fill date in MM/DD/YYYY format", count(*)
    from readm.pharmacy_raw where index(fill_date_raw, '/') > 0
  union all
  select "Missing bed count", count(*)
    from readm.providers_raw where missing(bed_count);
quit;

title "Claims with a missing discharge date";
proc sql;
  select count(*) as claims,
         sum(not missing(discharge_status)) as with_discharge_status,
         min(admit_date) as first_admit format=yymmdd10.,
         max(admit_date) as last_admit format=yymmdd10.
  from readm.inpatient_raw
  where missing(discharge_date);
quit;
title;