
/********************************************************************
 1. Load the data
********************************************************************/
${outcome}


*---------------------------------------------
* Step 1: Initialize Combined Matrix
*---------------------------------------------

* Initialize the results matrix (5 rows, 6 columns: one column per study)
matrix results = J(5, 6, .)

* Assign column names for the combined matrix
matrix colnames results = Lambeth_QF Lambeth_CN Wesley_CN Wesley_QF Thomson_QF Thomson_CN

* Assign row names
matrix rownames results = effect_size StdError p_value Randomization_Blocks Analytic_N

/* (We will fill in the matrix by column.) */

/********************************************************************
 3. Loop over studies 1–6 and run the appropriate regression,
    extract statistics, and fill the matrix.
********************************************************************/
forvalues i = 1/6 {

    preserve

    * Restrict to study i
    keep if study_comb == `i'

    * Count the number of distinct block categories in the study.
    quietly levelsof block, local(bl)
    local nblock : word count `bl'

    * Count the analytic sample size.
    quietly count if analytic_flag==1
    local N_analytic = r(N)

    if inlist(`i', 1,4,5,6) {
        * For studies 1,4,5,6 run IV regression.
        ivregress 2sls oqs_z i.block i.interactor oqs_pretest_ct i.oqs_pretest_miss (received_trt = assign_trt), robust
        * Note: the reported coefficient is for the instrumented variable.  
        * We extract the coefficient on received_trt.
        matrix M = r(table)
		local coef = round(M[1, 1], 0.01)
		local se = round(M[2,1], 0.01)
		local p = round(M[4,1], 0.001)
    }
    else if inlist(`i', 2,3) {
        * For studies 2 & 3 run OLS regression on assign_trt in the analytic sample.
        regress oqs_z assign_trt i.block i.interactor oqs_pretest_ct i.oqs_pretest_miss if analytic_flag==1, robust
        matrix M = r(table)
		local coef = round(M[1, 1], 0.01)
		local se = round(M[2,1], 0.01)
		local p = round(M[4,1], 0.001)
    }
    else {
        * If study number is not covered, set missing values.
        local coef = .
        local se   = .
        local p    = .
    }

    restore

    * Store the results in column i of the results matrix.
    matrix results[1, `i'] = `coef'
    matrix results[2, `i'] = `se'
    matrix results[3, `i'] = `p'
    matrix results[4, `i'] = `nblock'
    matrix results[5, `i'] = `N_analytic'
}

/********************************************************************
 4. display row and column names to the matrix
********************************************************************/


* List the completed matrix:
matrix list results

*---------------------------------------------
* Step 5: export Combined Results
*---------------------------------------------
putexcel set "${results}/appendix_e1_tot.xlsx", ///
		modify sheet(tot, replace)
putexcel A1 = "Estimated Treatment-on-Treated Coaching Effect Sizes on Overall Performance Quality by Study "
putexcel A2 = matrix(results), names 
putexcel A1:G7, font(timesnewroman, 11 , black)

putexcel A2:G2, border(top)
putexcel A2:G2, border(bottom) 
putexcel A7:G7, border(bottom) 
putexcel B2:G7, hcenter vcenter
putexcel A1:G1, merge vcenter left
putexcel save




