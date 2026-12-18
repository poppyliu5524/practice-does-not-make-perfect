${outcome}

*-------------------------------------------------------------------------
* Step 0: Rename/recreate outcome measures for streaming the code
*---------------------------------------------------------------------------
gen oqs_post2 = oqs_post
gen oqs_post1_ct = oqs_pretest_ct
gen oqs_post1_miss = oqs_pretest_miss


*---------------------------------------------
* Step 1: Initialize Combined Matrix
*---------------------------------------------

* Names for the three studies
local study_names "Lambeth Wesley Thomson"
local study_ids "2 3 6"

* Initialize the combined matrix (12 rows, 12 columns: 4 columns per study x 3 studies)
matrix combined_matrix = J(12, 12, .)

* Assign column names for the combined matrix
matrix colnames combined_matrix = ///
    "Lambeth_N" "Lambeth_Self-reflection_Mean" "Lambeth_Coaching_effect" "Lambeth_Effect-size" ///
    "Wesley_N" "Wesley_Self-reflection_Mean" "Wesley_Coaching_effect" "Wesley_Effect-size" ///
    "Thomson_N" "Thomson_Self-reflection_Mean" "Thomson_Coaching_effect" "Thomson_Effect-size"

* Assign row names
matrix rownames combined_matrix = ///
    "Modified IOWA Connors Scale"                    /// 1 
    "SE"                                             /// 2
    "P-value"                                        /// 3
    "Referral for guidance counselor"                /// 4
    "SE"                                             /// 5
    "P-value"                                        /// 6
    "Special education services"                     /// 7
    "SE"                                             /// 8
    "P-value"                                        /// 9 
    "Submit discipline referral"                     /// 10
    "SE"                                             /// 11
    "P-value"                                 
*---------------------------------------------
* Step 2: Loop Through Each Study and Populate Results
*---------------------------------------------

local study_col_counter = 1  // Initialize column counter

foreach study_id of local study_ids {
	
	preserve
    * Filter for the current study
    keep if study_comb == `study_id' & analytic_flag == 1

    *---------------------------------------------
    * Initialize Study-Specific Matrix
    *---------------------------------------------
    matrix regress_matrix = J(12, 4, .)

    * List all your outcome variables here
    local outcomes "beh_rating guidance_refer speedu_refer discip_refer"

    * Initialize row counter for this study
    local row_counter = 1

    foreach outcome of local outcomes {
        *-----------------------------------------
        * a. Calculate N (Number of Observations)
        *-----------------------------------------
        quietly count if !missing(`outcome')
        local N = r(N)

        // b. Run the regression
        regress `outcome' assign_trt i.block i.interactor, robust

        // c. Extract coefficients and statistics
        matrix M = r(table)
        local num_predictors = colsof(M)

        // Coefficients
        local intercept = M[1, `num_predictors']
        local coef_assign_trt = M[1, 1]

        // Standard errors
        local se_intercept = M[2, `num_predictors']
        local se_assign_trt = M[2, 1]

        // P-values
        local p_intercept = M[4, `num_predictors']
        local p_assign_trt = M[4, 1]

        // d. Calculate standardized effect size
        quietly summarize `outcome' if assign_trt == 0
        local sd_control = r(sd)
        local std_effect_size = `coef_assign_trt' / `sd_control'

        // e. Populate the Matrix for this study
        // Main statistics
        matrix regress_matrix[`row_counter', 1] = `N'
        matrix regress_matrix[`row_counter', 2] = round(M[1, `num_predictors'], 0.01)
        matrix regress_matrix[`row_counter', 3] = round(M[1, 1], 0.01)
        matrix regress_matrix[`row_counter', 4] = round(`std_effect_size', 0.01)

        // Standard errors
        matrix regress_matrix[`row_counter' + 1, 1] = .
        matrix regress_matrix[`row_counter' + 1, 2] = round(M[2, `num_predictors'], 0.01)
        matrix regress_matrix[`row_counter' + 1, 3] = round(M[2, 1], 0.01)
        matrix regress_matrix[`row_counter' + 1, 4] = .

        // P-values
        matrix regress_matrix[`row_counter' + 2, 1] = .
        matrix regress_matrix[`row_counter' + 2, 2] = round(M[4, `num_predictors'], 0.01)
        matrix regress_matrix[`row_counter' + 2, 3] = round(M[4, 1], 0.01)
        matrix regress_matrix[`row_counter' + 2, 4] = .

        // Increment row counter
        local row_counter = `row_counter' + 3
    }

    *---------------------------------------------
    * Step 3: Populate Combined Matrix
    *---------------------------------------------
    forval r = 1/12 {
        forval c = 1/4 {
            matrix combined_matrix[`r', `study_col_counter' + `c' - 1] = regress_matrix[`r', `c']
        }
    }

    * Increment the column counter for the next study
    local study_col_counter = `study_col_counter' + 4
	
	*restore data for next study
	restore
}

*---------------------------------------------
* Step 4: Display Combined Results
*---------------------------------------------

matrix list combined_matrix

*---------------------------------------------
* Step 5: export Combined Results
*---------------------------------------------
putexcel set "${results}/table6_regress_survey.xlsx", ///
		modify sheet(regresssurvey, replace)
putexcel A1 = "Estimated Intent-to-Treat on Novices' Survey Outcome at Redirecting Off-Task Interruptions"
putexcel A2 = matrix(combined_matrix), names 
putexcel A1:M14, font(timesnewroman, 11 , black)

putexcel A2:M2, border(top)
putexcel A2:M2, border(bottom) 
putexcel A14:M14, border(bottom) 
putexcel B2:M14, hcenter vcenter
putexcel A1:M1, merge vcenter left
putexcel save
