${outcome}

* Define the number of studies
local num_studies = 6

* Initialize an empty matrix with 6 rows and 6 columns
matrix summary_matrix = J(6, `num_studies', .)

* Define study labels
local studies "1 2 3 4 5 6"


* Define the list of statistics to compute
local stats "Total_N Analytic_N Overall_Attrition_Rate Differential_Attrition_Rate No_Shows Cross_Overs"

* Initialize row counter
local row = 1

* Loop over each statistic
foreach stat of local stats {
    * Assign the current row number to a local macro
    local rownum = `row'
    
    * Loop over each study
    forvalues i = 1/`num_studies' {
        * Subset data for the current study and analytic sample
        preserve
        keep if study_comb == `i' & analytic_flag == 1
        
        * Compute statistics based on the current row
        if "`stat'" == "Total_N" {
            qui count
            matrix summary_matrix[`rownum', `i'] = r(N)
        }
        else if "`stat'" == "Analytic_N" {
            * Since we're already subsetting to analytic_flag == 1, Total N is Analytic N
            qui count
            matrix summary_matrix[`rownum', `i'] = r(N)
        }
        else if "`stat'" == "Overall_Attrition_Rate" {
            qui summarize attri_flag, meanonly
            matrix summary_matrix[`rownum', `i'] = round(r(mean), 0.01)
        }
        else if "`stat'" == "Differential_Attrition_Rate" {
            * Attrition rate for Treatment group
            qui summarize attri_flag if assign_trt == 1, meanonly
            local trt_attr = round(r(mean), 0.01)
            
            * Attrition rate for Control group
            qui summarize attri_flag if assign_trt == 0, meanonly
            local ctl_attr = round(r(mean), 0.01)
            
            * Differential Attrition Rate = Treatment - Control
            local diff_attr = `trt_attr' - `ctl_attr'
            matrix summary_matrix[`rownum', `i'] = `diff_attr'
        }
        else if ("`stat'" == "No_Shows") {
            * Number assigned to treatment and received control
            qui count if analytic_flag == 1 & assign_trt == 1 & received_trt == 0 
            local no_shows = r(N)
            
            * Total analytic_sample
            qui count if analytic_flag == 1
            local total_analytic = r(N)
            
            * Calculate percentage
            local no_shows_pct = round((`no_shows' / `total_analytic'), 0.01)
            matrix summary_matrix[`rownum', `i'] = `no_shows_pct'
        }
        else if ("`stat'" == "Cross_Overs") {
            * Number assigned to control and received treatment
            qui count if analytic_flag == 1 & assign_trt == 0 & received_trt == 1
            local cross_overs = r(N)
            
            * Total analytic_sample
            qui count if analytic_flag == 1
            local total_analytic = r(N)
            
            * Calculate percentage
           local cross_overs_pct = round((`cross_overs' / `total_analytic'), 0.01)
            matrix summary_matrix[`rownum', `i'] = `cross_overs_pct'
        }
        
        restore
    }
    
    * Increment row counter
    local row = `row' + 1
}


* Assign column names (studies)
matrix colnames summary_matrix = Study1 Study2 Study3 Study4 Study5 Study6

* Assign row names (statistics)
matrix rownames summary_matrix = Total_N Analytic_N Overall_Attrition_Rate Differential_Attrition_Rate No_shows Crossovers

* Display the matrix
matrix list summary_matrix

* export results - table 1
putexcel set "${results}/table3.xlsx", ///
		modify sheet(validity, replace)
putexcel A1 = "Validity Checks for the RCT "
putexcel A2 = matrix(summary_matrix), names 
putexcel A1:G8, font(timesnewroman, 11 , black)

putexcel A2:G2, border(top)
putexcel A2:G2, border(bottom) 
putexcel A8:G8, border(bottom) 
putexcel B2:G8, hcenter vcenter
putexcel A1:G1, merge vcenter left
putexcel save

