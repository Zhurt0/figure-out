* =====================================================================
* 2023-03  Event study: two groups set slightly apart, circles and squares
* =====================================================================
* Design after Figure 2 of:
*   Anders, John, Andrew C. Barr, and Alexander A. Smith. 2023. "The Effect of
*   Early Childhood Education on Adult Criminality: Evidence from the 1960s
*   through 1990s." American Economic Journal: Economic Policy 15 (1): 37–69.
*   https://doi.org/10.1257/pol.20200660
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202303

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per group and period, with these variables:
*      group   1 = comparison, 2 = treated
*      t       period relative to the event
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    The base period has b = 0 and no interval (lo and hi missing).
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 28
generate group = cond(_n <= 14, 1, 2)
bysort group: generate t = _n - 7
generate b  = rnormal(0, .002)
replace  b  = b + .03 - .002*t if group == 2 & t >= 1
generate se = cond(group == 1, .002, .004) + .0006*abs(t + 1)
replace  b  = 0 if t == -1
generate lo = b - 1.96*se if t != -1
generate hi = b + 1.96*se if t != -1

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local name1  "Comparison group"
local name2  "Treated group"
local xtitle "Year (relative to the event)"
local ytitle "Difference in the share with the outcome"
local ink    "35 31 32"                      // dots of the comparison group
local pale   "172 172 172"                   // its intervals, in a paler shade
local red    "237 28 36"                     // treated group
local apart  = .25                           // distance between the two groups
local xlabels "-6(2)6"                       // labels of the x-axis: first(step)last
local ylabels "-.02(.02).06"                 // labels of the y-axis
quietly summarize t
local xmin   = r(min) - .2                   // ends of the x-axis, a little beyond the data
local xmax   = r(max) + .5
local corner 11                              // corner of the legend, as on a clock: 1, 5, 7 or 11

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
generate x = t + `apart'*(group == 2)
twoway (rcap lo hi x if group == 1, lcolor("`pale'") lwidth(thick) msize(medlarge))          ///
       (scatter b x if group == 1, msymbol(O) msize(vlarge) mcolor("`ink'"))                 ///
       (rcap lo hi x if group == 2, lcolor("`red'") lwidth(thick) msize(medlarge))           ///
       (scatter b x if group == 2, msymbol(S) msize(vlarge) mcolor("`red'")),                ///
    yline(0, lcolor("`ink'") lpattern(dash) lwidth(medium))                                  ///
    xlabel(`xlabels') ylabel(`ylabels', angle(0) format(%4.2f) nogrid)                       ///
    xscale(range(`xmin' `xmax')) xtitle("`xtitle'") ytitle("`ytitle'")                       ///
    legend(order(2 "`name1'" 4 "`name2'") cols(1) ring(0) position(`corner') size(small)     ///
        symxsize(5) region(lcolor(black) lwidth(medium) margin(medsmall)) bmargin(medlarge)) ///
    note("Made-up data. Design after Anders, Barr, and Smith (2023), Figure 2.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6.5) ysize(4.5)
graph export "2023-03.png", width(1300) replace
graph export "2023-03.pdf", replace
