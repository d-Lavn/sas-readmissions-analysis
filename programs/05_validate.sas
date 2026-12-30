%let path = /home/&sysuserid/readmissions;
libname readm "&path";

/* 1. Rebuild the index stays without using the analysis table */
proc sql;
  create table check_index as
  select distinct c.claim_id, c.member_id, c.discharge_date
  from readm.inpatient_clean as c, readm.members_clean as m, readm.eligibility_clean as e
  where c.member_id = m.member_id
    and c.member_id = e.member_id
    and not missing(c.discharge_date)
    and c.discharge_status in ("01", "03", "06")
    and e.coverage_start <= c.discharge_date
    and (e.coverage_end >= c.discharge_date + 30
         or (not missing(m.death_date) and e.coverage_end >= m.death_date));

  /* 2. Look for any admission 1-30 days after each discharge */
  create table check_readmit as
  select i.claim_id, max(not missing(r.claim_id)) as readmit_check
  from check_index as i
  left join readm.inpatient_clean as r
    on  i.member_id = r.member_id
    and r.admit_date >= i.discharge_date + 1
    and r.admit_date <= i.discharge_date + 30
  group by i.claim_id;
quit;

title "Method 2: self-join results";
proc sql;
  select count(*) as index_stays format=comma10.,
         sum(readmit_check) as readmissions format=comma10.,
         mean(readmit_check) as readmission_rate format=percent8.2
  from check_readmit;
quit;

title "Stay-by-stay comparison of the two methods";
proc sql;
  select sum(missing(a.claim_id)) as only_in_method_2,
         sum(missing(b.claim_id)) as only_in_method_1,
         sum(not missing(a.claim_id) and not missing(b.claim_id)
             and a.readmit_30d ne b.readmit_check) as disagreements
  from (select claim_id, readmit_30d from readm.analysis where index_stay = 1) as a
  full join check_readmit as b
    on a.claim_id = b.claim_id;
quit;

title "Inpatient payments: claims vs. member summary";
proc sql;
  select (select sum(paid_amount) from readm.inpatient_clean)
           as claims_total format=dollar18.2,
         (select sum(inpatient_paid) from readm.member_summary)
           as member_total format=dollar18.2
  from readm.providers_clean(obs=1);
quit;

title "Spot check: stays for three readmitted members";
proc sql outobs=3 nowarn;
  create table sample_ids as
  select distinct member_id from readm.analysis where readmit_30d = 1;
quit;
proc sort data=readm.analysis out=sorted;
  by member_id admit_date;
run;
data spot_check;
  merge sorted sample_ids(in=picked);
  by member_id;
  if picked;
run;
proc print data=spot_check noobs;
  var member_id admit_date discharge_date next_admit index_stay readmit_30d;
run;
title;