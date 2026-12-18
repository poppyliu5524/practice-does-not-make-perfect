/**************************************************************
 1. Load the data
**************************************************************/
${outcome}	
${exclude}

/*--------------------------------------------------------------------
* 1. Define your matrix
*--------------------------------------------------------------------
* We need to store numeric summary statistics (6 columns: Lambeth_Mean, Lambeth_SD,
* Wesley_Mean, Wesley_SD, Thomson_Mean, Thomson_SD) for 16 variables.
*--------------------------------------------------------------------*/
matrix results = J(16, 6, .)

* Set the column names (for exporting purposes)
matrix colnames results = Lambeth_Mean Lambeth_SD Wesley_Mean Wesley_SD Thomson_Mean Thomson_SD

* Set the row names for each variable (adjust these exactly to match your desired labels)
matrix rownames results = ///
    "NEO-Neuroticism"             ///
    "NEO-Extraversion"            ///
    "NEO-Openness"                ///
    "NEO-Agreeableness"           ///
    "NEO-Conscientiousness"       ///
    "Adult-Attachment Score"      ///
    "Overall Teacher Self-Efficacy" ///
    "TSE in Classroom Management" ///
    "TSE in Student Engagement"   ///
    "TSE in Instructional Strategies" ///
    "CRT Self-Efficacy"           ///
    "Depression Anxiety Stress"   ///
    "FIT-Choice"                  ///
    "Your thoughts regarding Teaching" ///
    "Teacher Multicultural Attitude"  ///
    "Interpersonal Mindfulness Teach"

matrix list results

/*--------------------------------------------------------------------
* 2. Define your list of variables
*--------------------------------------------------------------------
* IMPORTANT:  
* Do not use a hyphen if the variables are not adjacent in your dataset.
* List the variable names separated by spaces.
*--------------------------------------------------------------------*/
local varlist neo_neuroticism neo_extraversion neo_openness neo_agreeableness neo_conscientiousness rsq_mean tse_mean tse_classmanage tse_stueng tse_instr crtse_mean das_mean fit_mean ytrt_mean tmas_mean imts_mean

/*--------------------------------------------------------------------
* 3. Loop over each variable in varlist and fill in the matrix
*--------------------------------------------------------------------
* The order of columns is assumed to be:
*   Columns 1-2: Lambeth (site==1): Mean then SD
*   Columns 3-4: Wesley  (site==2): Mean then SD
*   Columns 5-6: Thomson (site==3): Mean then SD
*--------------------------------------------------------------------*/
local row = 1
foreach var of local varlist {

    * Loop over sites using numlist syntax (1/3)
    foreach s of numlist 1/3 {
    
        quietly summarize `var' if site == `s'
        if (r(N)==0) {
            * If there are no observations, set mean and SD to missing (.)
            local m = .
            local sdev = .
        }
        else {
            local m = round(r(mean), 0.01)
            local sdev = round(r(sd), 0.01)
        }
    
        * Determine the column positions.
        * For site s, assign:
        *   mean in column = 2*(`s' - 1) + 1
        *   sd   in column = 2*(`s' - 1) + 2
        local colmean = 2 * (`s' - 1) + 1
        local colsd   = 2 * (`s' - 1) + 2

        * Place the values in the matrix.
        matrix results[`row', `colmean'] = `m'
        matrix results[`row', `colsd']   = `sdev'
    }
    
    local row = `row' + 1
}

*--------------------------------------------------------------------
* 4. (Optional) Check the matrix in Stata
*--------------------------------------------------------------------
matrix list results

*---------------------------------------------
* Step 5: export Combined Results
*---------------------------------------------
putexcel set "${results}/appendix_b1.xlsx", ///
		modify sheet(descriptive, replace)
putexcel A1 = "Descriptive Statistics for Attitudes, Experiences, and Personality Measures across Sites "
putexcel A2 = matrix(results), names 
putexcel A1:G18, font(timesnewroman, 11 , black)

putexcel A2:G2, border(top)
putexcel A2:G2, border(bottom) 
putexcel A18:G18, border(bottom) 
putexcel B2:G18, hcenter vcenter
putexcel A1:G1, merge vcenter left
putexcel save

