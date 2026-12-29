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
local base = 2007                            // year left out of the regression
generate b  = rnormal(0, .12) - .9*(year >= 2009) + .05*(year - 2009)*(year >= 2009)
generate se = .15 + .015*abs(year - `base')
replace  b  = 0 if year == `base'
generate lo = b - 1.96*se if year != `base'
generate hi = b + 1.96*se if year != `base'

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Year"
local ytitle "Outcome (per 1,000 people)"
local ink    "35 31 32"                      // estimates and text
local red    "228 68 52"                     // zero line
local event1 `""Cause of" "the change" "allowed""'
local event2 "First reports of the change"
local year2  = 2011                          // year the second arrow points to

* ---------------------------------------------------------------------
* 3. DRAW
* ---------------------------------------------------------------------
twoway (rspike lo hi year, lcolor("`ink'") lwidth(thick))                                    ///
       (line b year, lcolor("`ink'") lwidth(thick))                                          ///
       (scatter b year, msymbol(O) msize(large) mlwidth(thick) mlcolor("`ink'") mfcolor(white)) ///
       (pcarrowi 1.2 `=`base' + .9' 1.2 `=`base' + .15', lcolor("`ink'") mcolor("`ink'") lwidth(medthick)) ///
       (pcarrowi -1.68 `year2' -1.98 `year2', lcolor("`ink'") mcolor("`ink'") lwidth(medthick)), ///
    yline(0, lcolor("`red'") lwidth(thick))                                                  ///
    xline(`base', lcolor("`ink'") lpattern(dash) lwidth(medthick))                           ///
    text(1.28 `=`base' + 1' `event1', placement(se) justification(left))                     ///
    text(-1.58 `=`year2' - .15' "`event2'", placement(e))                                    ///
    xlabel(2001(1)2018, angle(45)) ylabel(-2(.5)1.5, angle(0) format(%3.1f) nogrid)          ///
    xscale(range(2000.7 2018.3)) yscale(range(-2.05 1.6)) xtitle("`xtitle'") ytitle("`ytitle'") legend(off) ///
    note("Made-up data. Design after Frank and Sudarshan (2024), Figure 4.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6.5) ysize(4.3)
graph export "2024-09.png", width(1300) replace
graph export "2024-09.pdf", replace
