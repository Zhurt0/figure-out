* =====================================================================
* 2021-01  Event study: two outcomes on one plot, trend breaks in boxes with arrows
* =====================================================================
* Design after Panel B of Figure 6 of:
*   Goodman-Bacon, Andrew. 2021. "The Long-Run Effects of Childhood Insurance
*   Coverage: Medicaid Implementation, Adult Health, and Labor Market
*   Outcomes." American Economic Review 111 (8): 2550–2593.
*   https://doi.org/10.1257/aer.20171671
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202101

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per period, with these variables:
*      t             period relative to the start of the programme
*      b1, b2        estimates for the first and the second outcome
*      lo1 hi1 lo2 hi2   ends of the 95 percent intervals
*    The base period has b1 = b2 = 0 and no interval (lo and hi missing).
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 27
generate t = _n - 21
forvalues k = 1/2 {
    local slope = cond(`k' == 1, -.024, .016)
    generate b`k'  = `slope'*max(0, t + 12) + rnormal(0, .02)
    replace  b`k'  = 0 if t == -16
    generate se    = .03 + .003*abs(t + 16)
    generate lo`k' = b`k' - 1.96*se if t != -16
    generate hi`k' = b`k' + 1.96*se if t != -16
    drop se
}

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local base   -16                             // period left out of the regression (thick line)
local start  -12                             // first period with some treatment (grey line)
local name1  "First outcome"
local name2  "Second outcome"
local xtitle "Birth year relative to the start of the programme"
local ytitle "Effect on the outcome (index)"
local grey   "132 132 132"                   // first outcome
local ink    "35 31 32"                      // second outcome
* Text of the boxes: a straight line with a break at `start' and at 0,
* fitted to the estimates. Put the trend breaks of your own model here.
generate after_start = max(0, t - `start')
generate after_zero  = max(0, t)
forvalues k = 1/2 {
    quietly regress b`k' t after_start after_zero
    local i = 0
    foreach v in t after_start after_zero {
        local ++i
        local s`i' = string(_b[`v'], "%5.3f") + " (SE = " + string(_se[`v'], "%5.3f") + ")"
    }
    local box`k' `""{bf:`name`k''}" "Trend before: `s1'" "Break at `start': `s2'" "Break at 0: `s3'""'
}
local place1 "-.8 -20"                       // lower left corner of the box of outcome 1: y x
local place2 ".8 -20"                        // upper left corner of the box of outcome 2: y x
local arrow1 "-.6 -9.1 -.27 -2.3"            // arrow from box 1 to its line: y x of start, y x of tip
local arrow2 ".5 -9.1 .2 -3.3"               // arrow from box 2 to its line: y x of start, y x of tip
local xlabels "-20 `base' `start' -5 0 5"    // ticks of the x-axis
local ylabels "-.8(.2).8"                    // ticks of the y-axis: first(step)last
local yformat "%3.1f"                        // decimals of the labels of the y-axis
local yrange "-.85 .85"                      // lowest and highest value of the y-axis
quietly summarize t
local xrange `=r(min) - .5' `=r(max) + .5'   // the x-axis is a little wider than the data

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
local boxed "box fcolor(white) lcolor(black) lwidth(medium) margin(medsmall) justification(left) size(small) linegap(1)"
twoway (line lo1 hi1 t, lcolor("`grey'" "`grey'") lpattern(shortdash shortdash)                               ///
            lwidth(medthick medthick) cmissing(n n))                                                          ///
       (line lo2 hi2 t, lcolor("`ink'" "`ink'") lpattern(longdash longdash)                                   ///
            lwidth(medthick medthick) cmissing(n n))                                                          ///
       (connected b1 t, msymbol(O) msize(large) mcolor("`grey'") lcolor("`grey'") lwidth(vthick))             ///
       (connected b2 t, msymbol(Oh) msize(large) mlwidth(medthick) mcolor("`ink'")                            ///
            lcolor("`ink'") lwidth(vthick))                                                                   ///
       (pcarrowi `arrow2', lcolor("`ink'") mcolor("`ink'") barbsize(medium))                                  ///
       (pcarrowi `arrow1', lcolor("`ink'") mcolor("`ink'") barbsize(medium)),                                 ///
    yline(0, lcolor("`ink'") lwidth(medthick)) xline(`base', lcolor("`ink'") lwidth(thick))                   ///
    xline(`start' 0, lcolor(gs9) lwidth(medium))                                                              ///
    text(`place2' `box2', placement(se) `boxed') text(`place1' `box1', placement(ne) `boxed')                 ///
    xlabel(`xlabels') ylabel(`ylabels', angle(0) format(`yformat') nogrid)                                    ///
    xscale(range(`xrange')) yscale(range(`yrange')) xtitle("`xtitle'") ytitle("`ytitle'")                     ///
    legend(off) note("Made-up data. Design after Goodman-Bacon (2021), Panel B of Figure 6.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6.5) ysize(4.6)
graph export "2021-01.png", width(1300) replace
graph export "2021-01.pdf", replace
