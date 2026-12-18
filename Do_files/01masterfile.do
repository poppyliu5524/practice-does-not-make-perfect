*------------------------------------------------------------------------------*

/*						*Replicating analysis *
*						 * Master Do File *
 Date: 2/6/2025		
 Author: Qing Liu
*/

********************************************************************************

							* PROGRAM SET UP  * 
	
********************************************************************************
	clear all 
	set more off 
	
	*****************************************************
					* Set Directories - change to your local directory *
	*****************************************************
	* Home *
	global direct "/path/to/project"   // folder containing Do_files/, Final_Analytic_Files/, and Results/
	
	* Results folder *
	global results "${direct}/Results"  
	
	*Programs folder
	global programs "${direct}/Do_files"  

	
	*****************************************************
					* Data Files *
	*****************************************************

	*Analytic data file
	global outcome use  "${direct}/Final_Analytic_Files/final_analysis_outcomes.dta", clear
	global did use  "${direct}/Final_Analytic_Files/difindif_ready.dta", clear

	
	*****************************************************
					* download packages *
	*****************************************************
	*ssc install estout, replace


	*************************************************************
	* Keep dataset at site level - either drop QF or CN scenario
	*************************************************************
	
	global exclude keep if scenario == 1	
	
    *************************************************************
	* Keep analytic sample only
	*************************************************************
	
	global analytic keep if analytic_flag == 1	
    

********************************************************************
* Table 1 - descriptive statistics across sites 
*********************************************************************
     do "${programs}/02table_1.do"	 
	
********************************************************************
* Table 2 - descriptive statistics for outcome measures
*********************************************************************
     do "${programs}/03table_2.do"	 
	
********************************************************************
* Table 3 - attrition and treatment non-compliance rates
*********************************************************************
     do "${programs}/04table_3.do"	 
	 
********************************************************************
* Table 4 - ITT on performance outcomes in QF
*********************************************************************
     do "${programs}/05table_4_regressQF.do"	 

********************************************************************
* Table 5 - ITT on performance outcomes in CN
*********************************************************************
     do "${programs}/06table_5_regressCN.do"	

********************************************************************
* Table 6 - ITT on survey outcomes
*********************************************************************
     do "${programs}/07table_6_regress_survey.do"		 

********************************************************************
* Appendix B1 - descriptive statistics for attitudes, experiences, and personality
*********************************************************************
     do "${programs}/08appendix_b1"		 
		
********************************************************************
* Appendix D1-D6 - baseline balance tables by study
*********************************************************************
     do "${programs}/09appendix_d16"		

********************************************************************
* Appendix E1 - TOT effect on overall quality score
******************************************************************
     do "${programs}/10appendix_e1"	

********************************************************************
* Appendix F1 - DID effects on performance score (QF)
******************************************************************
     do "${programs}/11appendix_f1s1"	
	 do "${programs}/11appendix_f1s2"	
	 do "${programs}/11appendix_f1s3"

********************************************************************
* Appendix F2 - DID effects on performance score (CN)
******************************************************************
     do "${programs}/12appendix_f2s1"	
	 do "${programs}/12appendix_f2s2"	
	 do "${programs}/12appendix_f2s3"
	 



 
