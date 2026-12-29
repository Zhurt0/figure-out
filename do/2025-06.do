* =====================================================================
* 2025-06  Event study: difference on top, its two parts below, two intervals
* =====================================================================
* Design after Figure 2 of:
*   Blundell, Jack, Emma Duchini, Ştefania Simion, and Arthur Turrell. 2025.
*   "Pay Transparency and Gender Equality." American Economic Journal:
*   Economic Policy 17 (2): 418–445.
*   https://doi.org/10.1257/pol.20220766
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202506

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per panel and year, with these variables:
*      panel   1 = difference between the groups, 2 = group A, 3 = group B
*      year    calendar year
*      b, se   estimate and its standard error
*    In the base year b and se are both 0.
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
local base = 2014                            // last year before the policy
set obs 9
generate year = 2009 + _n
generate b2  = rnormal(0, .006)
generate b3  = rnormal(0, .006) + .04*(year > `base')
generate b1  = b2 - b3
generate se2 = .008 + .0008*abs(year - `base')
generate se3 = .009 + .0008*abs(year - `base')
generate se1 = sqrt(se2^2 + se3^2)
reshape long b se, i(year) j(panel)
replace  b  = 0 if year == `base'
replace  se = 0 if year == `base'

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local title1 "Difference (A minus B)"
local title2 "Group A"
local title3 "Group B"
local ytitle "Estimated coefficient"
local blue   "44 92 156"                     // estimates and 90 percent interval
local pale   "148 148 156"                   // 95 percent interval, drawn first
local grid   "199 200 202"
local yl     "-.09(.03).09"                  // one scale for all panels
quietly summarize year
local years  "`r(min)'(1)`r(max)'"           // ticks of the x-axis: first(step)last
local policy 2014.5                          // dashed line: between the last year before and the first after
local yformat "%4.2f"                        // digits of the y-axis labels

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
foreach c in 90 95 {
    generate lo`c' = b - invnormal(.5 + `c'/200)*se
    generate hi`c' = b + invnormal(.5 + `c'/200)*se
}
* The top panel gets wide margins, so that it stands in the middle, and the legend.
local extra1 "legend(order(3 1 2) cols(1) position(3) symxsize(9) region(lcolor(black))) graphregion(margin(l=44 r=34))"
local extra2 "legend(off)"
local extra3 "legend(off)"
forvalues p = 1/3 {
    twoway (rcap lo95 hi95 year if panel == `p', lcolor("`pale'") lwidth(thick) msize(medlarge))         ///
           (rcap lo90 hi90 year if panel == `p', lcolor("`blue'") lwidth(thick) msize(medlarge))         ///
           (scatter b year if panel == `p', msymbol(O) msize(large) mcolor("`blue'")),                   ///
        yline(0, lcolor(black)) xline(`policy', lcolor(black) lpattern(dash) lwidth(medthick))           ///
        xlabel(`years') ylabel(`yl', angle(0) format(`yformat') grid gmin gmax glcolor("`grid'"))        ///
        xtitle("") ytitle("`ytitle'") title("`title`p''", size(medlarge) position(11))                   ///
        legend(label(1 "95% CI") label(2 "90% CI") label(3 "Estimate")) `extra`p''                       ///
        graphregion(color(white)) plotregion(lstyle(none)) name(p`p', replace) nodraw
}
graph combine p2 p3, cols(2) iscale(1) graphregion(color(white) margin(zero)) name(below, replace) nodraw
graph combine p1 below, cols(1) iscale(.68) graphregion(color(white)) xsize(6.5) ysize(4.7)                          ///
    note("Made-up data. Design after Blundell et al. (2025), Figure 2.", size(vsmall) color(gs8))
graph export "2025-06.png", width(1300) replace
graph export "2025-06.pdf", replace
