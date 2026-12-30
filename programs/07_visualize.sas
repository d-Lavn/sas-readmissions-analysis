%let path = /home/&sysuserid/readmissions;
libname readm "&path";
ods listing gpath="&path";
footnote "Synthetic data created for demonstration only";

/* Chart 1: Rates with and without each factor */
%macro grp(var, label);
  select "&label" as factor length=20,
         case when &var = "Y" then "Yes" else "No" end as status length=3,
         mean(readmit_30d) as rate format=percent8.1
  from readm.analysis where index_stay = 1
  group by &var
%mend;
proc sql;
  create table chart1 as
  %grp(chf, Heart failure)        union all
  %grp(ckd, Kidney disease)       union all
  %grp(copd, COPD)                union all
  %grp(dual_eligible, Dual eligible) union all
  %grp(diabetes, Diabetes);
quit;

ods graphics / reset width=8in height=5in imagename="fig1_rates" imagefmt=png;
title "Heart failure patients had the highest readmission rate";
proc sgplot data=chart1;
  styleattrs datacolors=(CXB8C4CE CX1F5A99);
  vbarparm category=factor response=rate / group=status groupdisplay=cluster datalabel nooutline;
  xaxis display=(nolabel) discreteorder=data;
  yaxis label="30-day readmission rate" min=0 grid;
  keylegend / title="Has factor";
run;

/* Chart 2: Odds ratios */
data chart2;
  set readm.odds_ratios;
  length label $30;
  select (lowcase(scan(effect, 1, ' ')));
    when ("chf")            label = "Heart failure";
    when ("ckd")            label = "Kidney disease";
    when ("copd")           label = "COPD";
    when ("dual_eligible")  label = "Dual eligible";
    when ("diabetes")       label = "Diabetes";
    when ("length_of_stay") label = "Length of stay (per day)";
    when ("age")            label = "Age (per year)";
    when ("sex")            label = "Male vs. female";
    otherwise               label = catx(" ", scan(effect, 2, ' '), "vs. White");
  end;
run;
proc sort data=chart2; by descending OddsRatioEst; run;

ods graphics / reset width=8in height=6in imagename="fig2_odds_ratios" imagefmt=png;
title "Heart failure had the strongest association with readmission";
title2 "Adjusted odds ratios with 95% confidence intervals";
proc sgplot data=chart2 noautolegend;
  refline 1 / axis=x lineattrs=(pattern=dash color=gray);
  scatter x=OddsRatioEst y=label / xerrorlower=LowerCL xerrorupper=UpperCL
          markerattrs=(symbol=circlefilled color=CX1F5A99 size=9)
          errorbarattrs=(color=CX1F5A99);
  xaxis type=log logbase=2 values=(0.5 1 2) label="Odds ratio (log scale)";
  yaxis display=(nolabel) discreteorder=data reverse;
run;

/* Chart 3: Hospitals compared with the range expected by chance */
proc sql noprint;
  select sum(readmissions) / sum(index_stays) into :avg trimmed
  from readm.hospital_rates;
quit;
data limits;
  do n = 35 to 85;
    lower = max(0, &avg - 1.96 * sqrt(&avg * (1 - &avg) / n));
    upper = &avg + 1.96 * sqrt(&avg * (1 - &avg) / n);
    output;
  end;
run;
data chart3;
  set readm.hospital_rates limits;
  length tag $5;
  if not missing(provider_id) then
    if readmission_rate > &avg + 1.96 * sqrt(&avg * (1 - &avg) / index_stays)
      then tag = provider_id;
run;

ods graphics / reset width=8in height=5in imagename="fig3_hospitals" imagefmt=png;
title "Most hospitals fall within the range expected by chance";
proc sgplot data=chart3;
  band x=n lower=lower upper=upper / transparency=0.6 fillattrs=(color=CXB8C4CE)
       legendlabel="95% expected range" name="band";
  refline &avg / axis=y lineattrs=(pattern=dash color=gray);
  scatter x=index_stays y=readmission_rate / datalabel=tag
          markerattrs=(symbol=circlefilled color=CX1F5A99 size=7)
          legendlabel="Hospital" name="hosp";
  xaxis label="Number of index stays";
  yaxis label="30-day readmission rate" min=0 grid valuesformat=percent8.0;
  keylegend "hosp" "band";
run;

title; footnote;
ods listing close;