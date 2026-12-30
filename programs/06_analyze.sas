%let path = /home/&sysuserid/readmissions;
libname readm "&path";

data index_only;
  set readm.analysis;
  where index_stay = 1;
run;

/* 1. Rates by patient group */
title "30-day readmission rate by patient group";
proc means data=index_only n sum mean maxdec=4;
  class age_group;
  var readmit_30d;
run;

%macro rate(var);
  proc means data=index_only n sum mean maxdec=4;
    class &var;
    var readmit_30d;
  run;
%mend;
%rate(sex)
%rate(race_ethnicity)
%rate(dual_eligible)
%rate(diabetes)
%rate(chf)
%rate(copd)
%rate(ckd)
%rate(principal_dx)

/* 2. Hospital rates (30 or more index stays) */
proc sql;
  create table readm.hospital_rates as
  select provider_id, provider_name, ownership, teaching_hospital,
         count(*) as index_stays,
         sum(readmit_30d) as readmissions,
         mean(readmit_30d) as readmission_rate format=percent8.1
  from index_only
  where not missing(provider_id)
  group by provider_id, provider_name, ownership, teaching_hospital
  having count(*) >= 30
  order by readmission_rate desc;
quit;

title "10 hospitals with the highest readmission rates";
proc print data=readm.hospital_rates(obs=10) noobs;
  var provider_id provider_name index_stays readmissions readmission_rate;
run;

/* 3. Which factors matter after accounting for the others? */
title "Logistic regression: factors associated with 30-day readmission";
ods output OddsRatios=readm.odds_ratios;
proc logistic data=index_only;
  class sex(ref="F") race_ethnicity(ref="White") dual_eligible(ref="N")
        diabetes(ref="N") chf(ref="N") copd(ref="N") ckd(ref="N") / param=ref;
  model readmit_30d(event="1") = age length_of_stay sex race_ethnicity
        dual_eligible diabetes chf copd ckd;
run;
title;