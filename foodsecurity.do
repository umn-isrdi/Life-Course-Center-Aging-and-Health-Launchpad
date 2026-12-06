/*------------------------------------------------------------------*
University of Minnesota Life Course Center Aging and Health Launchpad
Understanding Food (in)Security and Cognitive Health with IPUMS Data
*-------------------------------------------------------------------*/
clear

*install weighted mean package if not already installed
ssc install _gwtmean
*install color schemes package if not already installed
ssc install schemepack

*set cd (change to your cd)
cd ""

*Open CPS data extract
use ".dta", clear

*clean food security adult scale 30 days
replace fsstatusa = . if inlist(fsstatusa, 98, 99)

*create binary variables for each category of food security
tab fsstatusa, gen(fsstatusa_)

replace fsstatusa_2 = 1 if fsstatusa_3 ==1
replace fsstatusa_2 = 1 if fsstatusa_4==1
replace fsstatusa_3 = 1 if fsstatusa_4 ==1

*make these variables available for persons age 60+ only
foreach var of varlist fsstatusa_* {
	replace `var' = . if age<60
}

*create variables that report the weighted mean of adults that fall into each food security category by year, among those age 60+
foreach var of varlist fsstatusa_* {
	egen mean_`var' = wtmean(`var'), weight(fssuppwt) by(year)
}

*multiply the values of these variables by 100 so that they are percentages for graphs
foreach var of varlist mean_fsstatusa_* {
	replace `var' = `var' *100
}

*clean food security household scale 30 days
replace fsstatusd = . if inlist(fsstatusd, 98, 99)

*binary variables for each category of food insecurity
tab fsstatusd, gen(fsstatusd_)

replace fsstatusd_2 = 1 if fsstatusd_3 ==1
replace fsstatusd_2 = 1 if fsstatusd_4==1
replace fsstatusd_3 = 1 if fsstatusd_4 ==1

*make these variables available for those age 60+ only
foreach var of varlist fsstatusd_* {
	replace `var' = . if age<60
}

*create variables that report the weighted mean of adults that live in households that fall into each category by year, for those age 60+
foreach var of varlist fsstatusd_* {
	egen mean_`var' = wtmean(`var'), weight(fssuppwt) by(year)
}

*multiply by 100 for graphs
foreach var of varlist mean_fsstatusd_* {
	replace `var' = `var' *100
}


*Figure 1.1 from Colleen Hefflin's presentation: Adult food security scale, 2005-2024
preserve
collapse (mean) mean_fsstatusa_2 mean_fsstatusa_3 mean_fsstatusa_4, by(year)

twoway (connected mean_fsstatusa_2 year if year>2004, sort lcolor(green) lwidth(medium) mcolor(green)) ///
       (connected mean_fsstatusa_3 year if year>2004, sort lcolor(orange) lwidth(medium) mcolor(orange)) ///
	   (connected mean_fsstatusa_4 year if year>2004, sort lcolor(blue) lwidth(medium) mcolor(blue)), ///
       ytitle("Percent food insecure", margin(right=2) size(medlarge)) ///
       xtitle("Year", margin(bottom=2) size(medlarge)) ///
	   xlabel(2005(5)2024) ///
	   xscale(range(2005 2024)) ///
       legend(label(1 "Marginal food security") label(2 "Low food security") label(3 "Very low food security") rows(1) position(6)) ///
       graphregion(color(white)) ///
	   title("Percent food insecure, age 60+, 2005-2024", color(black)) ///
	   note("Data: 2005-2024 December Food Security Supplement data from IPUMS CPS." "Sampling weights applied.", margin(t=2))
	   
	   graph export "fsadult.pdf", replace
	   graph export "fsadult.png", replace
restore
	   
	   
*Figure 1.1 from Colleen Hefflin's presentation: Household food security scale, 2001-2024
preserve
collapse (mean) mean_fsstatusd_2 mean_fsstatusd_3 mean_fsstatusd_4, by(year)

twoway (connected mean_fsstatusd_2 year if year>2000, sort lcolor(green) lwidth(medium) mcolor(green)) ///
       (connected mean_fsstatusd_3 year if year>2000, sort lcolor(orange) lwidth(medium) mcolor(orange)) ///
	   (connected mean_fsstatusd_4 year if year>2000, sort lcolor(blue) lwidth(medium) mcolor(blue)), ///
       ytitle("Percent food insecure", margin(right=2) size(medlarge)) ///
       xtitle("Year", margin(bottom=2) size(medlarge)) ///
	   xlabel(2001(5)2024) ///
	   xscale(range(2001 2024)) ///
       legend(label(1 "Marginal food security") label(2 "Low food security") label(3 "Very low food security") rows(1) position(6)) ///
       graphregion(color(white)) ///
	   title("Percent living in food insecure households" "Age 60+, 2001-2024", color(black)) ///
	   note("Data: 2001-2024 December Food Security Supplement data from IPUMS CPS." "Sampling weights applied.", margin(t=2))
	   
	   graph export "fshh.pdf", replace
	   graph export "fshh.png", replace
restore

*****Here ends the code for reproducing this specific figure*******

*Food security and cognitive health: CPS

*open CPS data
use "cps_00195.dta", clear

keep if age>59

*clean food security household scale
replace fsstatusd = . if inlist(fsstatusd, 98, 99)

*binary variables for each category of food insecurity
tab fsstatusd, gen(fsstatusd_)

*clean diffrem variable
replace diffrem = . if diffrem==0

replace diffrem = 0 if diffrem==1
replace diffrem = 1 if diffrem==2

egen diffmean = wtmean(diffrem), weight(fssuppwt) by(fsstatusd year)

*multiply by 100 for graphs
replace diffmean = diffmean*100


preserve
collapse (mean) diffmean, by(fsstatusd year)

*Line graph of adults age 60+ with cognitive difficulty by household level food security over time
twoway (connected diffmean year if year>2007 & fsstatusd==1, sort lcolor(purple) lwidth(medium) mcolor(purple)) ///
       (connected diffmean year if year>2007 & fsstatusd==2, sort lcolor(red) lwidth(medium) mcolor(red)) ///
	   (connected diffmean year if year>2007 & fsstatusd==3, sort lcolor(blue) lwidth(medium) mcolor(blue)) ///
	   (connected diffmean year if year>2007 & fsstatusd==4, sort lcolor(green) lwidth(medium) mcolor(green)), ///
       ytitle("Percent with cognitive difficulty", margin(right=2) size(medlarge)) ///
       xtitle("Year", margin(bottom=2) size(medlarge)) ///
	   xlabel(2008(5)2024) ///
	   xscale(range(2008 2024)) ///
       legend(label(1 "High food security") label(2 "Marginal food security") label(3 "Low food security") label(4 "Very low food security") rows(2) position(6)) ///
       graphregion(color(white)) ///
	   title("Cognitive Difficulty by Household Food Security" "Age 60+, 2001-2024", color(black)) ///
	   note("Data: 2001-2024 December Food Security Supplement data from IPUMS CPS." "Sampling weights applied.", margin(t=2))
	   
	   graph export "fsdiff.pdf", replace
	   graph export "fsdiff.png", replace
restore

*Food security and cognitive health: CPS
*Among those who receive SNAP

*open CPS data
use "cps_00195.dta", clear

keep if age>59
keep if fsfdstmp==2

*clean food security household scale
replace fsstatusd = . if inlist(fsstatusd, 98, 99)

*binary variables for each category of food insecurity
tab fsstatusd, gen(fsstatusd_)

*clean diffrem variable
replace diffrem = . if diffrem==0

replace diffrem = 0 if diffrem==1
replace diffrem = 1 if diffrem==2

egen diffmean = wtmean(diffrem), weight(fssuppwt) by(fsstatusd)

*multiply by 100 for graphs
replace diffmean = diffmean*100

*Create bar graph of cognitive difficulty rates by food security status among people who receive SNAP, pooled samples
graph hbar (mean) diffmean, over(fsstatusd) asyvars ///
ytitle("Percent with cognitive difficulty", size(medlarge)) ///
blabel(total, format(%9.1f)) ///
yscale(range(0 22)) ///
ylabel(0 (5) 20, labsize(medium)) ///
legend(size(medium) rows(2) label(1 "High food security") label(2 "Marginal food security") label(3 "Low food security") label(4 "Very low food security") position(6)) ///
note("Data: 2001-2024 December Food Security Supplement data from IPUMS CPS." "Sampling weights applied.", size(small) color(black)) ///
title("Cognitive Difficulty Among SNAP Recipients") ///
subtitle("Age 60+, 2001-2024") ///
bar(1, color(purple)) bar(2, color(red)) bar(3, color(blue)) bar(4, color(green))

graph export "fsdiff_snap.pdf", replace
graph export "fsdiff_snap.png", replace


*Food security and cognitive health: CPS
*SNAP recipience by cognitive difficulty status

*open CPS data
use "cps_00195.dta", clear

keep if age>59

*clean diffrem variable
replace diffrem = . if diffrem==0

replace diffrem = 0 if diffrem==1
replace diffrem = 1 if diffrem==2
la def Ldiffrem 0 "No difficulty" 1 "Has difficulty", modify
la val diffrem Ldiffrem

*clean snap variable
gen snap = .
replace snap = 1 if fsfdstmp==2
replace snap = 0 if fsfdstmp==1
la def Lsnap 1 "Receives SNAP" 0 "Does not receive SNAP", modify
la val snap Lsnap

egen snapmean = wtmean(snap), weight(fssuppwt) by(diffrem)

*multiply by 100 for graphs
replace snapmean = snapmean*100

*Create bar graph of SNAP recipience rate by cognitive difficulty among adults age 60+, pooled samples
graph hbar (mean) snapmean, over(diffrem) asyvars ///
ytitle("Percent who receive SNAP", size(medlarge)) ///
blabel(total, format(%9.1f)) ///
yscale(range(0 32)) ///
ylabel(0 (5) 30, labsize(medium)) ///
legend(size(medium) rows(2) label(1 "No cognitive difficulty") label(2 "Has cognitive difficulty") position(6)) ///
note("Data: 2001-2024 December Food Security Supplement data from IPUMS CPS." "Sampling weights applied.", size(small) color(black)) ///
title("SNAP Recipience by Cognitive Difficulty") ///
subtitle("Age 60+, 2001-2024") ///
bar(1, color(purple)) bar(2, color(red))

graph export "snapbydiff.pdf", replace
graph export "snapbydiff.png", replace


*Food security and cognitive health: NHIS

use "nhis_00012.dta", clear

keep if age>59

replace disconp = . if inlist(disconp, 0, 7, 8, 9)
replace disconp = 0 if disconp==1
replace disconp = 1 if disconp==2

la def Ldisconp 0 "no" 1 "yes", modify
la val disconp Ldisconp

replace fsstatdet = . if fsstatdet==9

egen diffmean = wtmean(disconp), weight(supp2wt) by(fsstatdet year)

*multiply by 100 for graphs
replace diffmean = 100*diffmean

preserve
collapse (mean) diffmean, by(fsstatdet year)

twoway (connected diffmean year if year>2010 & year<2018 & fsstatdet==1, sort lcolor(purple) lwidth(medium) mcolor(purple)) ///
       (connected diffmean year if year>2010 & year<2018 & fsstatdet==2, sort lcolor(red) lwidth(medium) mcolor(red)) ///
	   (connected diffmean year if year>2010 & year<2018 & fsstatdet==3, sort lcolor(blue) lwidth(medium) mcolor(blue)) ///
	   (connected diffmean year if year>2010 & year<2018 & fsstatdet==4, sort lcolor(green) lwidth(medium) mcolor(green)), ///
       ytitle("Percent with serious cognitive difficulty", margin(right=2) size(medlarge)) ///
       xtitle("Year", margin(bottom=2) size(medlarge)) ///
	   xlabel(2011(2)2017) ///
	   xscale(range(2011 2017)) ///
       legend(label(1 "High food security") label(2 "Marginal food security") label(3 "Low food security") label(4 "Very low food security") rows(2) position(6)) ///
       graphregion(color(white)) ///
	   title("Cognitive Difficulty by Family Food Security" "Age 60+, 2011-2017", color(black)) ///
	   note("Data: 2011-2017 National Health Interview Survey data from IPUMS NHIS." "Sampling weights applied.", margin(t=2))
	   
	   graph export "fsdiff_nhis.pdf", replace
	   graph export "fsdiff_nhis.png", replace
restore
