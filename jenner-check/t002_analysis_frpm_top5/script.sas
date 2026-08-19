/* Adapted from STAT6250-01_w17-team-0_project2_data_analysis_by_IL.sas
   (stat6250-w17/team-0_project2, commit 93ab87206fe6dc5d1f1e1bd6ca6919307f8fffcb),
   first research question: "top five schools experiencing the biggest
   increase in percent eligible for free/reduced-price meals between
   AY2014-15 and AY2015-16".

   The original %include's the data-prep file to build
   cde_2014_analytic_file_frpm_sort at runtime. This bundle inlines a small
   mock version of that dataset (same columns/shapes produced by the prep
   script's PROC SQL join: School_Name, frpm_rate_change_2014_to_2015) sorted
   descending exactly as the prep script does, so the PROC PRINT step below
   -- titles, footnotes, ID/VAR statements -- runs unmodified. */

data cde_2014_analytic_file_frpm_sort;
    length School_Name $40;
    input School_Name $ frpm_rate_change_2014_to_2015;
    datalines;
Foothill_Prep 0.55
Oakmont_High 0.41
Cedar_Ridge_High 0.31
Greenfield_Academy 0.28
Lakeside_Charter 0.22
Sunnyvale_Middle 0.12
Riverbend_Elementary 0.06
Harborview_Academy 0.03
Northgate_High 0.03
Westbrook_Elementary 0.02
;
run;

proc sort data=cde_2014_analytic_file_frpm_sort;
    by descending frpm_rate_change_2014_to_2015;
run;

*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;

title1
"Research Question: What are the top five schools experiencing the biggest increase in percent eligible for free/reduced-price meals between AY2014-15 and AY2015-16?"
;

title2
"Rationale: This should help identify schoos to consider for new outreach based upon increasing child-poverty levels."
;

footnote1
"Of the five schools with the greatest increases in percent eligible for free/reduced-price meals between AY2014-15 and AY2015-16, the increase in percent eligible ranges from about 41% to about 55%."
;

footnote2
"Given the magnitude of these changes, further investigation should be performed to ensure no data errors are involved."
;

footnote3
"However, assuming there are no data issues underlying this analysis, possible explanations for such large increases include changing CA demographics and recent loosening of the rules under which students qualify for free/reduced-price meals."
;

*
Note: This compares the column "Percent (%) Eligible Free (K-12)" from frpm1415
to the column of the same name from frpm1516.

Methodology: Proc print is used to display the first five rows of a dataset
that was sorted by frpm_rate_change_2014_to_2015 in descending order in the
data-prep file.
;

proc print data=cde_2014_analytic_file_frpm_sort(obs=5);
    id School_Name;
    var frpm_rate_change_2014_to_2015;
run;

title;
footnote;
