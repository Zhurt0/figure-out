* =====================================================================
* 2021-06  One estimate with a wide capped interval per quartile
* =====================================================================
* Design after Figure 3 of:
*   Ajzenman, Nicolás. 2021. "The Power of Example: Corruption Spurs
*   Corruption." American Economic Journal: Applied Economics 13 (2): 230–257.
*   https://doi.org/10.1257/app.20180612
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202106

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per quartile, with these variables:
*      q       quartile, 1 to 4
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 4
generate q  = _n
generate b  = .55 - .22*q + rnormal(0, .04)
generate se = runiform(.18, .28)
generate lo = b - 1.96*se
generate hi = b + 1.96*se

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Quartile of the group variable"
local ytitle "Effect on the outcome"
local dot    "148 68 72"                     // colour of the estimates
local ci     "50 82 117"                     // colour of the intervals
local ink    "55 53 53"                      // colour of the zero line
local xlabels "1/4"                          // the groups on the x-axis: first/last
local ylabels `" -1 "-1" -.5 "-0.5" 0 "0" .5 "0.5" 1 "1" "'   // labels of the y-axis: place "text"

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
twoway (rcap lo hi q, lcolor("`ci'") lwidth(medthick) msize(medium))                       ///
       (scatter b q, msymbol(O) msize(medlarge) mcolor("`dot'")),                          ///
    yline(0, lcolor("`ink'") lwidth(medthick) lpattern(solid)) legend(off)                 ///
    ylabel(`ylabels', angle(0) nogrid) xlabel(`xlabels')                                   ///
    xtitle("`xtitle'", margin(t=3)) ytitle("`ytitle'")                                     ///
    note("Made-up data. Design after Ajzenman (2021), Figure 3.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6.5) ysize(4.8)
graph export "2021-06.png", width(1300) replace
graph export "2021-06.pdf", replace
