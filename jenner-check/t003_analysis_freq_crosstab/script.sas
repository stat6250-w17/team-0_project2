/* Adapted from STAT6250-01_w17-team-0_project2_data_analysis_by_IL.sas
   (stat6250-w17/team-0_project2, commit 93ab87206fe6dc5d1f1e1bd6ca6919307f8fffcb),
   second research question: "Can FRPM eligibility rate be used to predict
   the proportion of high school graduates earning a combined score of at
   least 1500 on the SAT?"

   The two custom formats below are copied verbatim from the data-prep
   script's PROC FORMAT step (they're small enough to inline rather than
   %include the whole prep file). cde_2014_analytic_file is inlined here as
   a dozen mock rows with the two columns this step actually reads
   (Percent_Eligible_FRPM_K12, PCTGE1500); the PROC FREQ step itself --
   table request, WHERE, FORMAT, LABEL -- is unmodified. */

proc format;
    value Percent_Eligible_FRPM_K12_bins
        low-<.39="Q1 FRPM"
        .39-<.69="Q2 FRPM"
        .69-<.86="Q3 FRPM"
        .86-high="Q4 FRPM"
    ;
    value PCTGE1500_bins
        low-20="Q1 SAT_Scores_GE_1500"
        20-<37="Q2 SAT_Scores_GE_1500"
        37-<56.3="Q3 SAT_Scores_GE_1500"
        56.3-high="Q4 SAT_Scores_GE_1500"
    ;
run;

data cde_2014_analytic_file;
    input Percent_Eligible_FRPM_K12 PCTGE1500;
    datalines;
0.52 15.20
0.47 22.40
0.55 48.90
0.31 5.10
0.68 60.30
0.22 3.20
0.90 65.80
0.44 10.40
0.15 2.00
0.77 58.00
0.33 12.10
0.61 41.50
;
run;

*******************************************************************************;
* Research Question Analysis Starting Point;
*******************************************************************************;

title1
"Research Question: Can free/reduced-price meals (FRPM) eligibility rate be used to predict the proportion of high school graduates earning a combined score of at least 1500 on the SAT?"
;

title2
"Rationale: This would help inform whether child-poverty levels are associated with college-preparedness rates, providing a strong indicator for the types of schools most in need of college-preparation outreach."
;

footnote1
"As can be seen, there was an extremely high correlation between student poverty and SAT scores in AY2014-15, with lower-poverty schools much more likely to have high proportions of students with combined SAT scores exceeding 1500."
;

footnote2
"Possible explanations for this correlation include child-poverty rates tending to be higher at schools with lower overall academic performance and quality of instruction. In addition, students in non-poverish conditions are more likely to have parents able to pay for SAT preparation."
;

*
Note: This compares the column "Percent (%) Eligible Free (K-12)" from frpm1415
to the column PCTGE1500 from sat15.

Methodology: Use proc freq to create a cross-tab of the two variables with
respect to formats created in the data-prep file.
;

proc freq data=cde_2014_analytic_file;
    table
             Percent_Eligible_FRPM_K12
            *PCTGE1500
            / missing nocol nopercent
    ;
    where
        not(missing(PCTGE1500))
    ;
    format
        Percent_Eligible_FRPM_K12 Percent_Eligible_FRPM_K12_bins.
        PCTGE1500 PCTGE1500_bins.
    ;
    label
        Percent_Eligible_FRPM_K12="Percent Eligible for free/reduced-price meals"
        PCTGE1500="Percent with combined SAT scores exceeding 1500"
    ;
run;

title;
footnote;
