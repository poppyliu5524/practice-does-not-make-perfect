
${did}
keep if study_comb == 5

igenerate block, gen(block_ef) coding(effect)
igenerate interactor, gen(inter_ef) coding(effect)


*------------------------------------
matrix results = J(9, 4, .)

* Display the results matrix with row and column labels.
matrix rownames results = "Coaching - estimate" "Coaching - Standard Error" " Coaching - p-value" ///
                            "Self-Reflection - Coefficient" "Self-Reflection - Standard Error" ///
							"Self-Reflection - p-value" ///
                            "Coefficient" "Standard Error" "p-value"

    
matrix colnames results = ///
    "Means at Time 1" ///
    "Within-group change" ///
    "Diff-in-diff coaching effect" ///
    "Cross-sectional coaching effect"

*------------------------------------
* First regression: Model with effect coding
regress outcome_raw i.assign_trt##i.post block_ef* inter_ef*, robust
    // c. Extract coefficients and statistics
     matrix M = r(table)
	 matrix list M
     local num_predictors = colsof(M)

* Extract estimates from the first regression
scalar b_cons1 = round(M[1, `num_predictors'], 0.01)
scalar se_cons1 = round(M[2, `num_predictors'], 0.01)


scalar b_trt1 = round(M[1, 4], 0.01)
scalar se_trt1 = round(M[2, 4], 0.01)
scalar p_trt1 = round(M[4, 4], 0.001)

scalar b_int1 = round(M[1, 8], 0.01)
scalar se_int1 = round(M[2, 8], 0.01)
scalar p_int1 = round(M[4, 8], 0.001)

*------------------------------------
* Second regression: Change reference group using ib1.
regress outcome_raw ib1.assign_trt##i.post block_ef* inter_ef*, robust
    // c. Extract coefficients and statistics
     matrix M2 = r(table)
     local num_pred2 = colsof(M2)
	 matrix list M2

* Extract estimates from the second regression
scalar b_cons2 = round(M2[1, `num_pred2'], 0.01)
scalar se_cons2 = round(M2[2, `num_pred2'], 0.01)


* When using ib1. the nonreference category is labeled "2.assign_trt" (assuming two groups)
scalar b_trt2 = round(M2[1, 4], 0.01)
scalar se_trt2 = round(M2[2, 4], 0.01)
scalar p_trt2 = round(M2[4, 4], 0.001)

*------------------------------------
* Cross-sectional regression: main analysis model
regress oqs_post i.assign_trt i.block i.interactor oqs_pretest_ct oqs_pretest_miss if post == 1, robust
    // c. Extract coefficients and statistics
     matrix M3 = r(table)
     local num_pred3 = colsof(M3)
	 matrix list M3
* Extract the assign_trt estimate from the cross-sectional model
scalar b_trt_cs = round(M3[1,2], 0.01)
scalar se_trt_cs = round(M3[2,2], 0.01)
scalar p_trt_cs = round(M3[4,2], 0.001)

*------------------------------------
* Assemble the results in a matrix:
* We'll create a 9x4 matrix called "results" with:
*   Column 1 ("Means at Time 1") from the constants,
*   Column 2 ("Within-group change from time 1 to time 2") from assign_trt,
*   Column 3 ("Coaching effect using diff-in-diff estimator") from the interaction,
*   Column 4 ("Coach effect using cross-sectional model") from the cross-sectional assign_trt.

* Fill in values for rows 1-3 from the second regression (constant & assign_trt in col1 & col2)
matrix results[1,1] = b_cons2      // Row1: constant coefficient (1st reg)
matrix results[2,1] = se_cons2      // Row2: constant standard error (1st reg)

matrix results[1,2] = b_trt2        // Row1: assign_trt coefficient (1st reg)
matrix results[2,2] = se_trt2       // Row2: assign_trt standard error (1st reg)
matrix results[3,2] = p_trt2        // Row3: assign_trt p-value (1st reg)

* Fill in values for rows 4-6 from the second regression
matrix results[4,1] = b_cons1      // Row4: constant coefficient (2nd reg)
matrix results[5,1] = se_cons1      // Row5: constant standard error (2nd reg)


matrix results[4,2] = b_trt1        // Row4: assign_trt coefficient (2nd reg)
matrix results[5,2] = se_trt1       // Row5: assign_trt standard error (2nd reg)
matrix results[6,2] = p_trt1        // Row6: assign_trt p-value (2nd reg)

* Rows 7-9: diff-in-diff interaction (col3) and cross-sectional assign_trt (col4)
matrix results[7,3] = b_int1        // Row7: interaction coefficient (diff-in-diff)
matrix results[8,3] = se_int1       // Row8: interaction standard error
matrix results[9,3] = p_int1        // Row9: interaction p-value

matrix results[7,4] = b_trt_cs      // Row7: cross-sectional assign_trt coefficient
matrix results[8,4] = se_trt_cs     // Row8: cross-sectional assign_trt standard error
matrix results[9,4] = p_trt_cs      // Row9: cross-sectional assign_trt p-value

*------------------------------------

matrix list results

*---------------------------------------------
* Step 5: export Combined Results
*---------------------------------------------
putexcel set "${results}/appendix_f1.xlsx", ///
		modify sheet(Thomson, replace)
putexcel A1 = "Longitudinal Model of Coaching Effects"
putexcel A2 = matrix(results), names 
putexcel A1:E11, font(timesnewroman, 11 , black)

putexcel A2:E2, border(top)
putexcel A2:E2, border(bottom) 
putexcel A11:E11, border(bottom) 
putexcel B2:E11, hcenter vcenter
putexcel A1:E1, merge vcenter left
putexcel save
