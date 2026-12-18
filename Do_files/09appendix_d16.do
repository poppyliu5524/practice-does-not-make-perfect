
${outcome}

*Name of exported table 
	global balance "balance"	
	
	*covariates to compare across samples 
	global demo2 d133_6 d116_1 d117_1 d118_1 d133_1_1 d133_2_1 ///
	d133_7_3 d133_7_5 d133_7_4 d133_7_2 d133_7_6 d133_7_7 d123_13 d123_12 d123_11 d124_11 d124_12 d124_13 ///
	d125_12 d125_13 d125_11 d126_11 d126_12 d126_13 oqs_pretest

	#delimit ;
	
	global balancecolnames matrix colnames balance_full = 
								   "Full Control Group Mean" 
								   "Full Coaching Group Mean" 
								   "Full Coaching group difference" 
								   "Full Coaching group p-value" 
								   "AS Control Group Mean" 
								   "AS Coach Group Mean" 
								   "AS Coaching group difference" 
								   "AS Coaching group p-value";
	
	

	global balancerownames matrix rownames balance_full = 
										  "GPA"  
										  "% Either parent a teacher" 
										  "% Mother education"
										  "% Father education"
										  "% Female"
										  "% Over the age of 21"
										  "% Asian"
										  "% Black"
										  "% Latinx"
										  "% White"
										  "% Multiracial"
										  "% Unknown or non-resident alien"
										  "% Rural"
										  "% Suburban"
										  "% Urban"
										  "% Low SES"
										  "% Middle SES"
										  "% High SES"
										  "% Primarily students of color"
										  "% Mixed"
										  "% Primarily white students"
										  "% Primarily low achieving"
										  "% Primarily middle"
										  "% Primarily high achieving" 
										  "pretest score";
	
	#delimit cr

********************************************************************************
** Baseline Balance Tables by Study (s = 1/6)
********************************************************************************
********************************************************************************
					**Baseline Balance Tables** 
********************************************************************************
foreach s of num 1/6{
	
quietly {
matrix drop _all 
estimates drop _all	

cd "${results}"

	
	


*full Sample 
local i = 1 
foreach cov of varlist $demo2 {
	regress `cov' assign_trt i.block if study_comb == `s' 
	
	matrix M = r(table)
	
	scalar diff = round(M[1,1], 0.01)
	scalar pvalue = round(M[4,1], 0.001)
	local u = colsof(M)
	scalar control = round(M[1,`u'], 0.01)
	scalar coach = round(M[1,1]+M[1,`u'], 0.01)
	matrix row`i' = (control, coach, diff, pvalue)
	
		if `i' == 1 { 
		matrix balance = row`i'
	}
	else {  
		matrix balance = balance\row`i'
	}
		local r = rowsof(balance) 
		local c = colsof(balance) 
		
		forvalues x = 1/`r' {
			forvalues j = 1/`c' {  
				
				matrix balance[`x', `j'] = balance[`x', `j']
			}
		}
	
	local++i 
	
	} 
	

*Analytic Sample 
local i = 1 
foreach cov of varlist $demo2 {
	
	#delimit ;
	regress `cov' assign_trt i.block if study_comb == `s' & analytic_flag == 1; 
	#delimit cr
	
	matrix M = r(table)
	
	scalar diff = round(M[1,1], 0.01)
	scalar pvalue = round(M[4,1], 0.01)
	local u = colsof(M)
	scalar control = round(M[1,`u'], 0.01)
	scalar coach = round(M[1,1]+M[1,`u'], 0.01)
	matrix row`i' = (control, coach, diff, pvalue)
	
		if `i' == 1 { 
		matrix balance2 = row`i'
	}
	else {  
		matrix balance2 = balance2\row`i'
	}
		local r = rowsof(balance2) 
		local c = colsof(balance2) 
		
		forvalues x = 1/`r' {
			forvalues j = 1/`c' {  
				
				matrix balance2[`x', `j'] = balance2[`x', `j']
			}
		}
	
	local++i 
	
	} 
	

*combine 
matrix balance_full = (balance,balance2)

${balancecolnames}
${balancerownames}

}
	putexcel set "${results}/appendix_d`s'_balance.xlsx", ///
		modify sheet(balancetable, replace)
    putexcel A1 = "Balance Table for Study`s'"
    putexcel A2 = matrix(balance_full), names 
    putexcel A1:I27, font(timesnewroman, 11 , black)

    putexcel A2:I2, border(top)
    putexcel A2:I2, border(bottom) 
    putexcel A27:I27, border(bottom) 
    putexcel B2:I27, hcenter vcenter
    putexcel A1:I1, merge vcenter left
    putexcel save
}
