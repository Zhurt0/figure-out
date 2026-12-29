* =====================================================================
* 2023-05  Event study: two panels, two groups in each by colour and marker
* =====================================================================
* Design after Figure 6 of:
*   Cullen, Zoë, and Ricardo Perez-Truglia. 2023. "The Old Boys’ Club:
*   Schmoozing and the Gender Gap." American Economic Review 113 (7):
*   1703–1740.
*   https://doi.org/10.1257/aer.20210863
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202305

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per panel, group and period, with these variables:
*      panel   1 = one direction of the change, 2 = the other direction
*      group   1 and 2, the two groups compared in each panel
*      t       period relative to the change
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    The base period has b = 0 and no interval (lo and hi missing).
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 84
egen panel = seq(), from(1) to(2) block(42)
egen group = seq(), from(1) to(2) block(21)
egen t     = seq(), from(-10) to(10)
generate b  = rnormal(0, .04)
replace  b  = b - .4 if panel == 1 & group == 1 & t >= 0
replace  b  = b + .05*t if panel == 2 & group == 2 & t >= 0
generate se = .04 + .008*abs(t + 1)
replace  b  = 0 if t == -1
generate lo = b - 1.96*se if t != -1
generate hi = b + 1.96*se if t != -1

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local title1 `""From type A to type B {it:minus}" "from type A to type A""'
local title2 `""From type B to type A {it:minus}" "from type B to type B""'
local name1  "First group"
local name2  "Second group"
local xtitle "Quarters relative to the change"
local ytitle "Outcome (grade)"
local blue   "60 84 164"                     // first group, circles
local red    "172 36 44"                     // second group, squares
local grid   "199 200 202"
quietly summarize t
local first  = r(min)                        // first and last period, all labelled on the x-axis
local last   = r(max)
local ylabels "-1(.25)1"                     // labels of the y-axis: first(step)last
local ymin   -1.08                           // ends of the y-axis, a little beyond the labels
local ymax   1.08
local corner 7                               // corner of the legend, as on a clock: 1, 5, 7 or 11

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
local xl ""
forvalues k = `first'/`last' {
    local s = cond(`k' > 0, "+", "")
    local xl `"`xl' `k' "`s'`k'""'
}
forvalues p = 1/2 {
    twoway (rcap lo hi t if panel == `p' & group == 2, lcolor("`red'") lwidth(thick) msize(medsmall))   ///
           (scatter b t if panel == `p' & group == 2, msymbol(S) msize(large) mcolor("`red'"))          ///
           (rcap lo hi t if panel == `p' & group == 1, lcolor("`blue'") lwidth(thick) msize(small))     ///
           (scatter b t if panel == `p' & group == 1, msymbol(O) msize(large) mcolor("`blue'")),        ///
        yline(0, lcolor(black) lpattern(dash)) xline(0, lcolor(black) lpattern(dash) lwidth(medthick))  ///
        xlabel(`xl', angle(45) labsize(small)) ylabel(`ylabels', angle(0) format(%4.2f) grid glcolor("`grid'")) ///
        yscale(range(`ymin' `ymax')) xtitle("`xtitle'", size(medlarge)) ytitle("`ytitle'", size(medlarge)) ///
        title(`title`p'', size(medlarge) position(11) span justification(left))                         ///
        legend(order(4 "`name1'" 2 "`name2'") cols(1) ring(0) position(`corner') symxsize(4)            ///
            region(lcolor(black) lwidth(medium) margin(small)) bmargin(medsmall))                       ///
        graphregion(color(white)) plotregion(lstyle(none)) name(p`p', replace) nodraw
}
graph combine p1 p2, cols(2) iscale(1.15) graphregion(color(white)) xsize(14) ysize(6.2)                   ///
    note("Made-up data. Design after Cullen and Perez-Truglia (2023), Figure 6.", size(small) color(gs8))
graph export "2023-05.png", width(1300) replace
graph export "2023-05.pdf", replace
