* =====================================================================
* 2024-01  Event study: joined circles, grey intervals, line before the first year
* =====================================================================
* Design after Panel A of Figure 3 of:
*   Gilpin, Gregory, Ezra Karger, and Peter Nencka. 2024. "The Returns to
*   Public Library Investment." American Economic Journal: Economic Policy 16
*   (2): 78–109.
*   https://doi.org/10.1257/pol.20210300
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202401

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per period, with these variables:
*      t       period relative to the event
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    The base period has b = 0 and no interval (lo and hi missing).
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 15
generate t  = _n - 8
generate b  = cond(t < 0, rnormal(0, .003), .045*exp(-t/5) + rnormal(0, .003))
generate se = .003 + .0009*abs(t + 1)
replace  b  = 0 if t == -1
generate lo = b - 1.96*se if t != -1
generate hi = b + 1.96*se if t != -1

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local title  "Name of the outcome"
local xtitle "Year relative to the event"
local ink    "35 31 32"                      // line through the estimates
local ring   "100 100 100"                   // circles
local pale   "140 140 140"                   // intervals
local grid   "199 200 202"
local event    -.5                           // where the dashed line stands, on the x-axis
local ylabels  "-.02(.02).06"                // ticks of the y-axis: lowest(step)highest
local yformat  "%4.2f"                       // two decimals on the y-axis
quietly summarize t                          // the x-axis follows from the data:
local xlabels "`r(min)'(1)`r(max)'"          // a tick for every period
local xrange  "`=r(min) - .2' `=r(max) + .5'" // and a little room at both ends

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
twoway (rcap lo hi t, lcolor("`pale'") lwidth(thick) msize(large))                           ///
       (line b t, lcolor("`ink'") lwidth(medthick))                                          ///
       (scatter b t, msymbol(O) msize(large) mlwidth(medthick) mlcolor("`ring'") mfcolor(gs13)), ///
    yline(0, lcolor("`ink'") lpattern(shortdash) lwidth(medthick))                           ///
    xline(`event', lcolor("`pale'") lpattern(dash) lwidth(medthick))                             ///
    xlabel(`xlabels') ylabel(`ylabels', angle(0) format(`yformat') grid glcolor("`grid'") glwidth(medium)) ///
    xscale(range(`xrange')) xtitle("`xtitle'") ytitle("") legend(off)                        ///
    title("`title'", size(medlarge) position(11) span)                                       ///
    note("Made-up data. Design after Gilpin, Karger, and Nencka (2024), Panel A of Figure 3.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6) ysize(4.9)
graph export "2024-01.png", width(1300) replace
graph export "2024-01.pdf", replace
