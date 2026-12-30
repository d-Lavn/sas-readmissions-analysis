%let path = /home/&sysuserid/readmissions;
libname readm "&path";

/* STEP 8: One row per hospital stay, with member, hospital, and coverage info */
proc sql;
  create table joined as
  select c.*,
         m.birth_date, m.death_date, m.sex, m.race_ethnicity,
         m.state as member_state, m.dual_eligible,
         m.diabetes, m.chf, m.copd, m.ckd,
         p.provider_name, p.ownership, p.bed_count, p.teaching_hospital,
         (not missing(e.member_id)) as covered_30d
  from readm.inpatient_clean as c
  left join readm.members_clean as m
    on c.member_id = m.member_id
  left join readm.providers_clean as p
    on c.provider_id = p.provider_id
  left join readm.eligibility_clean as e
    on  c.member_id = e.member_id
    and e.coverage_start <= c.discharge_date
    and e.coverage_end   >= min(c.discharge_date + 30, m.death_date);
quit;

/* STEP 9: Find each member's next admission, then build the measures */
proc sort data=joined;
  by member_id descending admit_date;
run;

data readm.analysis;
  set joined;
  by member_id;
  length age_group $8;

  next_admit = lag(admit_date);
  if first.member_id then next_admit = .;
  format next_admit yymmdd10.;

  if not missing(discharge_date) then length_of_stay = discharge_date - admit_date;

  if not missing(birth_date) then age = int(yrdif(birth_date, admit_date, 'AGE'));
  if missing(age)   then age_group = "Unknown";
  else if age < 65  then age_group = "Under 65";
  else if age < 75  then age_group = "65-74";
  else if age < 85  then age_group = "75-84";
  else                   age_group = "85+";

  index_stay = (not missing(discharge_date)
                and discharge_status not in ("20", "02", "07")
                and covered_30d = 1);

  if index_stay then do;
    readmit_30d = 0;
    if not missing(next_admit) then
      if 1 <= next_admit - discharge_date <= 30 then readmit_30d = 1;
  end;
run;

/* Member-level cost and utilization */
proc sql;
  create table readm.member_summary as
  select m.member_id,
         coalesce(i.admissions, 0)     as admissions,
         coalesce(i.inpatient_paid, 0) as inpatient_paid format=dollar14.2,
         coalesce(r.rx_fills, 0)       as rx_fills,
         coalesce(r.rx_paid, 0)        as rx_paid format=dollar14.2
  from readm.members_clean as m
  left join (select member_id, count(*) as admissions, sum(paid_amount) as inpatient_paid
             from readm.inpatient_clean group by member_id) as i
    on m.member_id = i.member_id
  left join (select member_id, count(*) as rx_fills, sum(paid_amount) as rx_paid
             from readm.pharmacy_clean group by member_id) as r
    on m.member_id = r.member_id;
quit;

/* Results to check */
title "Readmission summary";
proc sql;
  select count(*)          as total_stays      format=comma10.,
         sum(index_stay)   as index_stays      format=comma10.,
         sum(readmit_30d)  as readmissions     format=comma10.,
         mean(readmit_30d) as readmission_rate format=percent8.2
  from readm.analysis;
quit;

title "Length of stay and age";
proc means data=readm.analysis n nmiss min mean max maxdec=1;
  var length_of_stay age;
run;

title "Member-level summary";
proc means data=readm.member_summary n min mean max maxdec=2;
  var admissions inpatient_paid rx_fills rx_paid;
run;
title;