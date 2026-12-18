*******************************************************
* Example: Generate a table of means by site + sample size
*******************************************************


**************************************************************
* 1. Define your dataset
**************************************************************
${outcome}	
${exclude}


**************************************************************
* 2. Define the variables you want to summarize
**************************************************************
local myvars d133_1_1 d133_7_3 d133_7_5 d133_7_4 d133_7_2 d133_7_6 d133_7_7 ///
d133_2_1 d133_6 d116_1 d117_1 d118_1

*local rowlabels "% Female" "Asian" "Black" "Latinx" "White" "Two or more races" "Other or unknown" "% Over 21" "GPA" "% Either parent a teacher" "% Mother education" "% Father education"

**************************************************************
* 3. Create an empty matrix to store results
**************************************************************
* We'll have as many rows as variables + 1 for the sample size row.
local N : word count `myvars'
local rows = `N' + 1
matrix results = J(`rows', 3, .)   // 3 columns for 3 sites

**************************************************************
* 4. Loop over each variable and fill in means by site
**************************************************************
local i = 1
local rownames "" // to store the row labels

foreach v of varlist `myvars' {
    *--- Compute mean of `v' in site==1
    quietly summarize `v' if site==1
    scalar c1 = round(r(mean), 0.01)

    *--- site==2
    quietly summarize `v' if site==2
    scalar c2 = round(r(mean), 0.01)

    *--- site==3
    quietly summarize `v' if site==3
    scalar c3 = round(r(mean), 0.01)

    *--- Place means in row i
    matrix row`i' = (c1, c2, c3)

    *--- Append row i to 'results'
    if `i'==1 {
        matrix results = row`i'
    }
    else {
        matrix results = results \ row`i'
    }

    *--- Add the variable name to rownames
    local rownames "`rownames' `v'"

    local ++i
}

**************************************************************
* 5. Append a final row for sample size by site
**************************************************************
quietly count if site==1
scalar n1 = r(N)
quietly count if site==2
scalar n2 = r(N)
quietly count if site==3
scalar n3 = r(N)

matrix rowN = (n1, n2, n3)

// Append this row to 'results'
matrix results = results \ rowN
// Add a label for the sample size row
local rownames "`rownames' SampleSize"

*******************************************************
* 7. Label the columns and rows of the matrix
*******************************************************
matrix colnames results = "Lambeth" "Wesley" "Thomson"
matrix rownames results = "% Female" "Asian" "Black" "Latinx" "White" "Two or more races" "Other or unknown" "% Over 21" "GPA" "% Either parent a teacher" "% Mother education" "% Father education" "Sample Size"

*******************************************************
* 8. Display final matrix in Stata
*******************************************************
matrix list results

*******************************************************
* 9. Export the table with exactly two decimals
*******************************************************
	
* export results - table 1
putexcel set "${results}/table1.xlsx", ///
		modify sheet(descriptive, replace)
putexcel A1 = "Demographic Characteristics of Novice Teacher for Each Site"
putexcel A2 = matrix(results), names 
putexcel A1:D15, font(timesnewroman, 11 , black)

putexcel A2:D2, border(top)
putexcel A2:D2, border(bottom) 
putexcel A15:D15, border(bottom) 
putexcel B2:D15, hcenter vcenter
putexcel A1:D1, merge vcenter left
putexcel save	
