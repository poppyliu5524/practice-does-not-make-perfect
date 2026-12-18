/**************************************************************
 1. Load the data
**************************************************************/
${outcome}	

* create matrix 
	matrix Desc_stat1 = J(18, 2,.)

	matrix colnames Desc_stat1 = ///
		"Mean" /// 
		"StDev"

	matrix rownames Desc_stat1 = ///
    "Performance outcomes (QF)" /// 1 (no stats)
    "Overall Quality Score"                                 /// 2
    "Proportion of times novices"                           /// 3
    "perfunctory feedback"                                  /// 4
    "text-based probing"                                    /// 5
    "non-text based probing"                                /// 6
    "descriptive feedback"                                  /// 7
    "restating and extending "                              /// 8
    "Performance outcomes (CN)"  /// 9 (no stats)
    "Overall quality score"                                 /// 10
    "Timeliness of redirections"                            /// 11
    "Proportion specific redirections"                     /// 12
    "Succinctness of redirections"                          /// 13
    "Survey Outcomes"                /// 14 (no stats)
    "Modified IOWA Connors Scale "                          /// 15
    "Guidance counselor referral"                           /// 16
    "Recommendation special education"                     /// 17
    "discipline referral"                                 

matrix list Desc_stat1
	
*generate another column of overall quality score
gen oqs_post_cn = oqs_post

/****************************************************************
3) Create 3 placeholder variables for the "empty" rows
   so they produce missing stats if summarized
****************************************************************/
gen byte empty1 = .
gen byte empty9 = .
gen byte empty14 = .

/****************************************************************
4) Define your real variables + placeholders in exact row order
   - row #1 => empty1
   - row #9 => empty9
   - row #14 => empty14

   The first 7 variables => scenario == 1
   The rest => scenario == 2
****************************************************************/
local desvar ///
    empty1 ///                    (row 1: empty placeholder)
    oqs_post ///                  (row 2)
    prop_challeng_avg1 ///        (row 3)
    count_perfunctory_avg1 ///    (row 4)
    count_textprob_avg1 ///       (row 5)
    count_nontextprob_avg1 ///    (row 6)
    count_descrip_avg1 ///        (row 7)
    count_restate_avg1 ///        (row 8)
    empty9 ///                    (row 9: empty placeholder)
    oqs_post_cn ///               (row 10)
    ti_dc_avg_avg1 ///            (row 11)
    prop_redirect_avg1 ///        (row 12)
    su_dc_avg_avg1 ///            (row 13)
    empty14 ///                   (row 14: empty placeholder)
    beh_rating ///                (row 15)
    guidance_refer ///            (row 16)
    speedu_refer ///              (row 17)
    discip_refer                  

local count : word count `desvar'
display "Number of variables in desvar: `count'"

sum count_descrip_avg1 count_restate_avg1
/****************************************************************
5) Loop over each variable (row = irow) and fill the matrix
****************************************************************/
local irow = 0

foreach var of local desvar {
    local ++irow

    // Row # = irow
    scalar row = `irow'

    // scenario logic:
    // if irow <= 7 => scenario==1
    // otherwise => scenario==2
    if `irow' <= 8 {
        quietly summarize `var' if scenario==1
    }
    else {
        quietly summarize `var' if scenario==2
    }

    /*
       If it's an actual variable with data, r(mean) and r(sd) will be assigned.
       If it's one of the empty placeholders, r(mean) etc. will be missing
       => That row is effectively blank.
    */
    matrix Desc_stat1[row, 1] = round(r(mean), 0.01)
    matrix Desc_stat1[row, 2] = round(r(sd), 0.01)
}

matrix list Desc_stat1

* export results - table 1

	putexcel set "${results}/table2.xlsx", ///
		modify sheet(outcomes, replace)
	
	putexcel A1 = "Descriptive Statistics for Outcome Measures "
	putexcel A2 = matrix(Desc_stat1), names 
			
	putexcel A2:C2, border(top)
	putexcel A2:C2, border(bottom) 
	putexcel A20:C20, border(bottom) 
	putexcel B2:C20, hcenter vcenter
	putexcel A1:C1, merge vcenter left
	putexcel A1:C20, font(timesnewroman, 11 , black)	
	putexcel save

	