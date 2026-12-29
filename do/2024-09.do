* =====================================================================
* 2024-09  Event study: white circles on a line, notes with arrows for two dates
* =====================================================================
* Design after Figure 4 of:
*   Frank, Eyal, and Anant Sudarshan. 2024. "The Social Costs of Keystone
*   Species Collapse: Evidence from the Decline of Vultures in India."
*   American Economic Review 114 (10): 3007–3040.
*   https://doi.org/10.1257/aer.20230016
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202409

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per year, with these variables:
*      year    calendar year
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    The base year has b = 0 and no interval (lo and hi missing).
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 18
generate year = 2000 + _n
generate b  = rnormal(0, .12) - .9*(year >= 2009) + .05*(year - 2009)*(year >= 2009)
generate se = .15 + .015*abs(year - 2007)
replace  b  = 0 if year == 2007
generate lo = b - 1.96*se if year != 2007
generate hi = b + 1.96*se if year != 2007

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Year"
local ytitle "Outcome (per 1,000 people)"
local ink    "35 31 32"                      // estimates and text
local red    "228 68 52"                     // zero line
local base   = 2007                          // year left out of the regression; the dashed line
local event1 `""Cause of" "the change" "allowed""'
local event2 "First reports of the change"
local year2  = 2011                          // year the second arrow points to
local arrow1 1.2                             // height of the first arrow
local ytext1 1.28                            // height at which its text begins
local from2  -1.68                           // the second arrow goes from this height
local to2    -1.98                           // to this one
local ytext2 -1.58                           // height of its text
local ylabels "-2(.5)1.5"                    // ticks of the y-axis: lowest(step)highest
local yrange  "-2.05 1.6"                    // ends of the y-axis, a little wider
local yformat "%3.1f"                        // one decimal on the y-axis
quietly summarize year                       // the x-axis follows from the data:
local xlabels "`r(min)'(1)`r(max)'"          // a tick for every year
local xrange  "`=r(min) - .3' `=r(max) + .3'" // and a little room at both ends

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
twoway (rspike lo hi year, lcolor("`ink'") lwidth(thick))                                    ///
       (line b year, lcolor("`ink'") lwidth(thick))                                          ///
       (scatter b year, msymbol(O) msize(large) mlwidth(thick) mlcolor("`ink'") mfcolor(white)) ///
       (pcarrowi `arrow1' `=`base' + .9' `arrow1' `=`base' + .15', lcolor("`ink'") mcolor("`ink'") lwidth(medthick)) ///
       (pcarrowi `from2' `year2' `to2' `year2', lcolor("`ink'") mcolor("`ink'") lwidth(medthick)), ///
    yline(0, lcolor("`red'") lwidth(thick))                                                  ///
    xline(`base', lcolor("`ink'") lpattern(dash) lwidth(medthick))                           ///
    text(`ytext1' `=`base' + 1' `event1', placement(se) justification(left))                     ///
    text(`ytext2' `=`year2' - .15' "`event2'", placement(e))                                    ///
    xlabel(`xlabels', angle(45)) ylabel(`ylabels', angle(0) format(`yformat') nogrid)          ///
    xscale(range(`xrange')) yscale(range(`yrange')) xtitle("`xtitle'") ytitle("`ytitle'") legend(off) ///
    note("Made-up data. Design after Frank and Sudarshan (2024), Figure 4.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6.5) ysize(4.3)
graph export "2024-09.png", width(1300) replace
graph export "2024-09.pdf", replace
