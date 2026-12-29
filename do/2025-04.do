* =====================================================================
* 2025-04  Event study: estimates on the left, group averages on the right
* =====================================================================
* Design after Figure 3 of:
*   Chen, Qiaoyi, Zhao Chen, Zhikuo Liu, Juan Carlos Suárez Serrato, and
*   Daniel Yi Xu. 2025. "Regulating Conglomerates: Evidence from an Energy
*   Conservation Program in China." American Economic Review 115 (2): 408–447.
*   https://doi.org/10.1257/aer.20211455
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202504

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per outcome and year, with these variables:
*      outcome   1 or 2, one row of panels each
*      year      calendar year
*      m1, m2    averages of the treated and of the comparison group
*      b         estimate;  lo, hi   ends of the 95 percent interval
*    The base year has b = 0 and no interval (lo and hi missing).
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 20
egen outcome = seq(), from(1) to(2) block(10)
egen year    = seq(), from(2008) to(2017)
generate m2 = cond(outcome == 1, 5, 8) + .03*(year - 2008) + rnormal(0, .02)
generate m1 = m2 + rnormal(0, .02) + cond(outcome == 1, .07, .03)*max(0, year - 2013)
replace  m1 = m2 if year == 2013
generate b  = m1 - m2
generate se = .025 + .004*abs(year - 2013)
generate lo = b - 1.96*se if year != 2013
generate hi = b + 1.96*se if year != 2013

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local out1   "First outcome"
local out2   "Second outcome"
local name1  "Treated"
local name2  "Comparison"
local blue   "44 92 172"                     // estimates and treated group
local red    "220 36 44"                     // zero line and comparison group
local base   = 2013                          // base year, the last before the policy; upright line
local yleft  "-.2(.1).5"                     // ticks of the estimates: lowest(step)highest, both outcomes
local yright1 "5(.2)5.8"                     // ticks of the averages, first outcome
local yright2 "8(.2)8.8"                     // and second outcome
local yformat "%3.1f"                        // one decimal on the y-axes
quietly summarize year                       // the x-axis follows from the data:
local xlabels "`r(min)'(1)`r(max)'"          // a tick for every year

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
local common xline(`base', lcolor(black) lwidth(medium)) xlabel(`xlabels', angle(45)) xtitle("") ytitle("") ///
    graphregion(color(white)) plotregion(lstyle(none)) nodraw
local key "rows(1) ring(0) position(11) size(small) region(lcolor(black) lwidth(medium) margin(small)) bmargin(small)"
forvalues k = 1/2 {
    twoway (rcap lo hi year if outcome == `k', lcolor("`blue'") lwidth(thick) msize(medlarge))           ///
           (scatter b year if outcome == `k', msymbol(O) msize(large) mcolor("`blue'")),                 ///
        yline(0, lcolor("`red'") lwidth(thick)) ylabel(`yleft', angle(0) format(`yformat') nogrid)       ///
        title("`out`k'': estimates", size(medlarge) position(11) span)                                   ///
        legend(order(2 "Estimate" 1 "95% CI") symxsize(7) `key') `common' name(left`k', replace)
    twoway (connected m1 year if outcome == `k', msymbol(O) msize(large) mcolor("`blue'")                ///
                lcolor("`blue'") lwidth(thick))                                                          ///
           (connected m2 year if outcome == `k', msymbol(S) msize(large) mcolor("`red'")                 ///
                lcolor("`red'") lpattern(dash) lwidth(thick)),                                           ///
        ylabel(`yright`k'', angle(0) format(`yformat') nogrid)                                           ///
        title("`out`k'': group averages", size(medlarge) position(11) span)                              ///
        legend(order(1 "`name1'" 2 "`name2'") symxsize(11) `key') `common' name(right`k', replace)
}
graph combine left1 right1 left2 right2, cols(2) graphregion(color(white)) xsize(6.5) ysize(5.1)         ///
    note("Made-up data. Design after Chen et al. (2025), Figure 3.", size(vsmall) color(gs8))
graph export "2025-04.png", width(1300) replace
graph export "2025-04.pdf", replace
