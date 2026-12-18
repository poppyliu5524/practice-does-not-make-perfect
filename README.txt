===============================================================================
README: REPLICATION CODE FOR

  Practice Does Not Make Perfect: Experimental Evidence on the
  Effectiveness of Coaching Beginning Teachers
===============================================================================

Last updated: December 2026


-------------------------------------------------------------------------------
1. CITATION
-------------------------------------------------------------------------------

If you use this code, please cite:

  Cohen, J., Wong, V., Liu, Q., Wilson, K., Yonas, A., & Parten, H. (2025).
  Practice does not make perfect: Experimental evidence on the effectiveness
  of coaching beginning teachers. Journal of Educational Psychology, 117(7),
  1137-1177. https://doi.org/10.1037/edu0000960

BibTeX:

  @article{cohen2025practice,
    title   = {Practice does not make perfect: Experimental evidence on the
               effectiveness of coaching beginning teachers},
    author  = {Cohen, J. and Wong, V. and Liu, Q. and Wilson, K. and
               Yonas, A. and Parten, H.},
    journal = {Journal of Educational Psychology},
    volume  = {117},
    number  = {7},
    pages   = {1137--1177},
    year    = {2025},
    doi     = {10.1037/edu0000960}
  }


-------------------------------------------------------------------------------
2. OVERVIEW
-------------------------------------------------------------------------------

This package contains the Stata code that reproduces the main tables and
appendix tables reported in the paper, together with the resulting output
tables (Results/).

The paper reports a multi-site randomized controlled trial of beginning
teachers practicing in a mixed-reality classroom simulator. Within each
site, novices were randomly assigned by course section to receive directive
coaching or to complete a self-reflection protocol between practice
sessions. A switching replication design means every novice completed two
teaching tasks, receiving coaching on one and self-reflecting on the other.
This yields six experimental estimates (3 sites x 2 tasks). Site names are
pseudonyms.

  Study         Site              Task
  (study_comb)  (site)            (scenario)
  ------------  ----------------  ---------------------------------------------
  1             Lambeth (1)       Feedback for text-focused instruction, QF (1)
  2             Lambeth (1)       Redirecting off-task behavior, CN (2)
  3             Wesley  (2)       Redirecting off-task behavior, CN (2)
  4             Wesley  (2)       Feedback for text-focused instruction, QF (1)
  5             Thomson (3)       Feedback for text-focused instruction, QF (1)
  6             Thomson (3)       Redirecting off-task behavior, CN (2)


-------------------------------------------------------------------------------
3. DATA AVAILABILITY
-------------------------------------------------------------------------------

This package does NOT include any data. The code requires two de-identified
analytic files:

  Final_Analytic_Files/final_analysis_outcomes.dta
      Cross-sectional analysis file (Tables 1-6, Appendices B1, D1-D6, E1)

  Final_Analytic_Files/difindif_ready.dta
      Long (pre/post) file for difference-in-differences (Appendices F1, F2)

Data access: [TO BE COMPLETED - describe how researchers can request access
to the data, e.g., repository link, data use agreement, or contact person.]


-------------------------------------------------------------------------------
4. COMPUTATIONAL REQUIREMENTS
-------------------------------------------------------------------------------

Software:
  - Stata 14 or later (code developed in Stata 17). The formatting options of
    -putexcel- require Stata 14 or later.

User-written Stata packages:
  - igenerate   (effect coding in the Appendix F programs)
                Install with:  ssc install igenerate
                If unavailable on SSC:  search igenerate

All other commands used (regress, ivregress, putexcel) are built into Stata.


-------------------------------------------------------------------------------
5. DIRECTORY STRUCTURE
-------------------------------------------------------------------------------

The repository is organized as follows:

  <project>/
      README.txt                This file
      Do_files/                 Stata programs (see Section 7)
      Results/                  Output tables produced by the programs
      Final_Analytic_Files/     Analytic .dta files (NOT included; add
                                this folder after obtaining the data)

Results/ contains the tables as produced for the published paper (column
headers in Tables 4-6, B1, and E1 were relabeled so site names match the
paper). Running the code overwrites these files.


-------------------------------------------------------------------------------
6. INSTRUCTIONS TO REPLICATORS
-------------------------------------------------------------------------------

  1. Download or clone this repository, and place the analytic data files
     in a folder named Final_Analytic_Files/ inside it (see Section 5).
  2. Open Do_files/01masterfile.do and set the global -direct- to the full
     path of the repository folder, e.g.:
         global direct "C:/Users/yourname/project"
  3. Install the required user-written package (see Section 4).
  4. Run the master file:
         do Do_files/01masterfile.do

The master file runs all other programs in order. Each program writes a
formatted Excel table to the Results/ folder.


-------------------------------------------------------------------------------
7. LIST OF PROGRAMS AND OUTPUTS
-------------------------------------------------------------------------------

  Program                      Table in paper            Output (Results/)
  ---------------------------  ------------------------  ----------------------
  01masterfile.do              Runs all programs below   --
  02table_1.do                 Table 1                   table1.xlsx
  03table_2.do                 Table 2                   table2.xlsx
  04table_3.do                 Table 3                   table3.xlsx
  05table_4_regressQF.do       Table 4                   table4_regressQF.xlsx
  06table_5_regressCN.do       Table 5                   table5_regressCN.xlsx
  07table_6_regress_survey.do  Table 6                   table6_regress_survey.xlsx
  08appendix_b1.do             Appendix Table B1         appendix_b1.xlsx
  09appendix_d16.do            Appendix Tables D1-D6     appendix_d1_balance.xlsx
                                                         ... appendix_d6_balance.xlsx
  10appendix_e1.do             Appendix Table E1         appendix_e1_tot.xlsx
  11appendix_f1s1.do           Appendix Table F1         appendix_f1.xlsx
  11appendix_f1s2.do             (sheets: Lambeth,
  11appendix_f1s3.do              Wesley, Thomson)
  12appendix_f2s1.do           Appendix Table F2         appendix_f2.xlsx
  12appendix_f2s2.do             (sheets: Lambeth,
  12appendix_f2s3.do              Wesley, Thomson)

Description of tables:

  Table 1    Demographic characteristics of novice teachers by site
  Table 2    Descriptive statistics for outcome measures
  Table 3    Attrition and treatment non-compliance rates by study
  Table 4    Intent-to-treat (ITT) effects on performance outcomes,
             Feedback task (QF)
  Table 5    ITT effects on performance outcomes, Redirection task (CN)
  Table 6    ITT effects on survey outcomes
  Table B1   Attitudes, experiences, and personality measures by site
  Tables     Baseline balance by study, full and analytic samples
   D1-D6
  Table E1   Treatment-on-the-treated (TOT, 2SLS) effects on overall
             performance quality by study
  Table F1   Difference-in-differences models, Feedback task (QF)
  Table F2   Difference-in-differences models, Redirection task (CN)


-------------------------------------------------------------------------------
8. CONTACT
-------------------------------------------------------------------------------

Questions about the code: Qing Liu (tdn4tv@virginia.edu)


===============================================================================
