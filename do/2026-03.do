* =====================================================================
* 2026-03  Event study: three groups set side by side at every year
* =====================================================================
* Design after Panel A of Figure 6 of:
*   Dahis, Ricardo, and Christiane Szerman. 2026. "Decentralizing Development:
*   The Economic Impacts of Government Splits." American Economic Journal:
*   Applied Economics 18 (3): 220–253.
*   https://doi.org/10.1257/app.20240009
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202603

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per group and period, with these variables:
*      g       group, 1 to 3
*      t       period relative to the event; the base period is -1
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    The base period has b = 0 and no interval (lo and hi missing).
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 60
generate g  = ceil(_n/20)
generate t  = mod(_n - 1, 20) - 4
generate b  = rnormal(0, .015)
replace  b  = b + .02*(t + 1)          if g == 2 & t >= 0
replace  b  = b - .10*(1 - exp(-t/3))  if g == 3 & t >= 0
generate se = cond(g == 1, .035, cond(g == 2, .05, .025))
replace  b  = 0 if t == -1
generate lo = b - 1.96*se if t != -1
generate hi = b + 1.96*se if t != -1

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local title  "Outcome (log)"
local xtitle "Years since the event"
local ytitle "Coefficient"
local name1  "Group 1"
local name2  "Group 2"
local name3  "Group 3"
local col1   "44 92 164"
local col2   "188 44 60"
local col3   "84 148 84"
local event  "236 68 52"                     // colour of the event line
local step   .25                             // distance between groups within a year
local eventx -.5                             // where the event line stands, on the x-axis
local xlabels "-4 -1 5 10 15"                // ticks of the x-axis
local ylabels `"-.2 0 "0" .2 .4 .6"'         // ticks of the y-axis
local yformat "%3.1f"                        // digits of the y-axis labels
local yrange "-.25 .62"                      // lowest and highest value of the y-axis
quietly summarize t
local xrange "`=r(min) - .5' `=r(max) + .5'"  // ends of the x-axis
local keypos 11                              // place of the legend in the plot, as on a clock

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
generate x = t + (g - 2)*`step'
twoway (rcap lo hi x if g == 1, lcolor("`col1'") lwidth(medthick) msize(small))              ///
       (scatter b x if g == 1, msymbol(D) msize(medium) mcolor("`col1'"))                    ///
       (rcap lo hi x if g == 2, lcolor("`col2'") lwidth(medthick) msize(small))              ///
       (scatter b x if g == 2, msymbol(T) msize(medium) mcolor("`col2'"))                    ///
       (rcap lo hi x if g == 3, lcolor("`col3'") lwidth(medthick) msize(small))              ///
       (scatter b x if g == 3, msymbol(S) msize(medium) mcolor("`col3'")),                   ///
    yline(0, lcolor(black) lwidth(medthick)) xline(`eventx', lcolor("`event'") lwidth(medthick)) ///
    ylabel(`ylabels', angle(0) format(`yformat') labsize(medlarge)                           ///
        grid glcolor("196 200 200") glpattern(solid) glwidth(medium))                        ///
    xlabel(`xlabels', labsize(medlarge))                                                     ///
    yscale(range(`yrange')) xscale(range(`xrange'))                                          ///
    xtitle("`xtitle'", size(medlarge)) ytitle("`ytitle'", size(medlarge))                    ///
    title("`title'", size(large) color(black) position(11) span)                             ///
    legend(order(2 "`name1'" 4 "`name2'" 6 "`name3'") cols(1) ring(0) position(`keypos')     ///
        size(medlarge) symxsize(3) region(fcolor(white) lcolor(black) lwidth(medthick)))     ///
    note("Made-up data. Design after Dahis and Szerman (2026), Panel A of Figure 6.",        ///
        size(vsmall) color(gs8) span)                                                        ///
    graphregion(color(white)) plotregion(lstyle(none) margin(zero)) xsize(6.2) ysize(4.9)
graph export "2026-03.png", width(1300) replace
graph export "2026-03.pdf", replace
