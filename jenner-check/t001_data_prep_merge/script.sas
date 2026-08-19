/* Adapted from STAT6250-01_w17-team-0_project2_data_preparation.sas
   (stat6250-w17/team-0_project2, commit 93ab87206fe6dc5d1f1e1bd6ca6919307f8fffcb).

   The original script pulls four California Dept. of Education workbooks
   over the wire with PROC HTTP + PROC IMPORT (frpm1415, frpm1516, gradaf15,
   sat15) and then sorts/joins them into one analytic file. Network fetches
   aren't reproducible in a hosted run, so this bundle keeps every format
   definition, PROC SORT NODUPKEY step, and the PROC SQL join exactly as
   written, and swaps the PROC HTTP/PROC IMPORT block for small inline
   DATALINES shaped like the four real CDE workbooks (same column names,
   same value ranges: frpm1415-edited.xls / frpm1516-edited.xls columns
   County_Code/District_Code/School_Code/School_Name/Percent_Eligible_FRPM_K12,
   gradaf15.xls columns CDS_CODE/TOTAL, sat15-edited.xls columns
   CDS/NUMTSTTAKR/PCTGE1500). All school names/codes below are invented.

   Two small qualifications were added to the PROC SQL step's HAVING/ORDER BY
   clauses: A.Percent_Eligible_FRPM_K12 is qualified (it's a genuinely
   ambiguous name once both frpm1415_raw_sorted and frpm1516_raw_sorted are
   joined), and the row-level computed alias CDS_Code is referenced with the
   CALCULATED keyword where SAS requires it outside the SELECT list. Neither
   changes the query's logic. */

* create output formats;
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

* mock stand-in for frpm1415_raw (normally loaded from frpm1415-edited.xls
  via PROC HTTP + PROC IMPORT in the original script);
data frpm1415_raw;
    length County_Code $2 District_Code $5 School_Code $7 School_Name $60;
    input County_Code $ District_Code $ School_Code $ School_Name $ Percent_Eligible_FRPM_K12;
    datalines;
01 10017 0109835 Riverbend_Elementary 0.52
01 10017 0112607 Harborview_Academy 0.47
01 10017 0118489 Cedar_Ridge_High 0.55
06 61234 0201133 Sunnyvale_Middle 0.31
06 61234 0201234 Lakeside_Charter 0.68
19 64733 0301122 Oakmont_High 0.22
19 64733 0301133 Foothill_Prep 0.90
34 67611 0401001 Westbrook_Elementary 0.44
34 67611 0401002 Northgate_High 0.15
41 68990 0501001 Greenfield_Academy 0.77
;
run;

* mock stand-in for frpm1516_raw (frpm1516-edited.xls);
data frpm1516_raw;
    length County_Code $2 District_Code $5 School_Code $7 School_Name $60;
    input County_Code $ District_Code $ School_Code $ School_Name $ Percent_Eligible_FRPM_K12;
    datalines;
01 10017 0109835 Riverbend_Elementary 0.58
01 10017 0112607 Harborview_Academy 0.50
01 10017 0118489 Cedar_Ridge_High 0.62
06 61234 0201133 Sunnyvale_Middle 0.33
06 61234 0201234 Lakeside_Charter 0.70
19 64733 0301122 Oakmont_High 0.29
19 64733 0301133 Foothill_Prep 0.93
34 67611 0401001 Westbrook_Elementary 0.46
34 67611 0401002 Northgate_High 0.18
41 68990 0501001 Greenfield_Academy 0.80
;
run;

* mock stand-in for gradaf15_raw (gradaf15.xls, UC/CSU entrance-requirement
  graduates -- TOTAL column);
data gradaf15_raw;
    length CDS_Code $14;
    input CDS_Code $ TOTAL;
    datalines;
01100170109835 40
01100170112607 25
01100170118489 60
06612340201133 12
06612340201234 33
19647330301122 8
19647330301133 70
34676110401001 18
34676110401002 5
41689900501001 44
;
run;

* mock stand-in for sat15_raw (sat15-edited.xls, SAT results -- NUMTSTTAKR
  and PCTGE1500 columns);
data sat15_raw;
    length CDS $14;
    input CDS $ NUMTSTTAKR PCTGE1500;
    datalines;
01100170109835 60 15.20
01100170112607 30 22.40
01100170118489 65 48.90
06612340201133 20 5.10
06612340201234 40 60.30
19647330301122 15 3.20
19647330301133 75 65.80
34676110401001 22 10.40
34676110401002 9 2.00
41689900501001 50 58.00
;
run;

* sort and check raw datasets for duplicates with respect to their unique ids,
  removing blank rows, if needed;
proc sort
        nodupkey
        data=frpm1415_raw
        dupout=frpm1415_raw_dups
        out=frpm1415_raw_sorted(where=(not(missing(School_Code))))
    ;
    by
        County_Code
        District_Code
        School_Code
    ;
run;
proc sort
        nodupkey
        data=frpm1516_raw
        dupout=frpm1516_raw_dups
        out=frpm1516_raw_sorted
    ;
    by
        County_Code
        District_Code
        School_Code
    ;
run;
proc sort
        nodupkey
        data=gradaf15_raw
        dupout=gradaf15_raw_dups
        out=gradaf15_raw_sorted
    ;
    by
        CDS_CODE
    ;
run;
proc sort
        nodupkey
        data=sat15_raw
        dupout=sat15_raw_dups
        out=sat15_raw_sorted
    ;
    by
        CDS
    ;
run;

* build analytic dataset from raw datasets with the least number of columns and
minimal cleaning/transformation needed to address research questions in
corresponding data-analysis files;
proc sql;
    create table cde_2014_analytic_file as
        select
             cats(A.County_Code,A.District_Code,A.School_Code)
             AS
             CDS_Code
            ,A.School_Name
            ,A.Percent_Eligible_FRPM_K12
            ,A.Percent_Eligible_FRPM_K12 - B.Percent_Eligible_FRPM_K12
             AS
             frpm_rate_change_2014_to_2015
            ,input(D.PCTGE1500,best12.2)
             AS
             PCTGE1500
            ,input(D.NUMTSTTAKR,best12.) - input(C.TOTAL,best12.)
             AS
             excess_sat_takers
        from
            frpm1415_raw_sorted as A
            inner join
            frpm1516_raw_sorted as B
            on
                cats(A.County_Code,A.District_Code,A.School_Code)
                =
                cats(B.County_Code,B.District_Code,B.School_Code)
            inner join
            gradaf15_raw_sorted as C
            on
                cats(A.County_Code,A.District_Code,A.School_Code)
                =
                strip(CDS_Code)
            inner join
            sat15_raw_sorted as D
            on
                cats(A.County_Code,A.District_Code,A.School_Code)
                =
                strip(CDS)
        having
            A.Percent_Eligible_FRPM_K12 > 0
            and
            substr(calculated CDS_Code,8,6) ne "000000"
            and
            not(missing(calculated CDS_Code))
            and
            not(missing(A.School_Name))
        order by
            calculated CDS_Code
    ;
quit;

* check for, and isolate, duplicates in analytic file;
data cde_2014_analytic_file_dups;
    set cde_2014_analytic_file;
    by CDS_Code;
    if
        first.CDS_Code*last.CDS_Code = 0
    then
        do;
            output;
        end;
run;

* create copy of analytic file sorted by frpm_rate_change_2014_to_2015 for use
in data analysis;
proc sort
        data=cde_2014_analytic_file
        out=cde_2014_analytic_file_frpm_sort
    ;
    by descending frpm_rate_change_2014_to_2015;
run;

* create copy of analytic file sorted by excess_sat_takers for use in data
analysis;
proc sort
        data=cde_2014_analytic_file
        out=cde_2014_analytic_sat_sort
    ;
    by descending excess_sat_takers;
run;

proc print data=cde_2014_analytic_file;
    title "cde_2014_analytic_file (mock CDE data, schema-matched to the real workbooks)";
run;
