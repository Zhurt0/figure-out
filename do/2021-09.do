* =====================================================================
* 2021-09  Event study: joined dots in a grey band with an outline
* =====================================================================
* Design after Figure 4 of:
*   Biasi, Barbara, and Petra Moser. 2021. "Effects of Copyrights on Science:
*   Evidence from the WWII Book Republication Program." American Economic
*   Journal: Microeconomics 13 (4): 218–260.
*   https://doi.org/10.1257/mic.20190113
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202109

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per period, with these variables:
*      year    calendar year, here in steps of two
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    In the base year b, lo and hi are all 0, so the band closes there.
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 20
generate year = 1978 + 2*_n
local base = 1990                            // year left out of the regression
generate b  = cond(year < `base', rnormal(0, .05), -.5*sin((year - `base')/9) + rnormal(0, .05))
generate se = .06 + .004*abs(year - `base')
replace  b  = 0 if year == `base'
replace  se = 0 if year == `base'
generate lo = b - 1.96*se
generate hi = b + 1.96*se

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle ""                              // the original has no axis titles;
local ytitle ""                              // write yours between the quotes
local band   "167 169 172"                   // fill of the band
local edge   "108 108 116"                   // outline of the band
local ink    "35 31 32"                      // estimates
local policy = `base' + 1                    // place of the vertical line
local xlab   "1980 1990 2000 2010 2018"

* ---------------------------------------------------------------------
* 3. DRAW
* ---------------------------------------------------------------------
* The dotted lines are drawn as plots so that they lie on the band.
twoway (rarea lo hi year, fcolor("`band'") fintensity(100) lcolor("`edge'") lwidth(medthick))                ///
       (pci 0 1979 0 2019, lcolor("`ink'") lpattern(vshortdash) lwidth(medthick))                      ///
       (pci -1.03 `policy' .53 `policy', lcolor("`ink'") lpattern(vshortdash) lwidth(medthick))            ///
       (connected b year, msymbol(O) msize(medlarge) mcolor("`ink'") lcolor("`ink'") lwidth(thick)), ///
    xlabel(`xlab') xmtick(1980(2)2018, tlength(*1.6)) ylabel(-1(.5).5, angle(0) format(%3.1f) nogrid) ///
    xscale(range(1979 2019)) xtitle("`xtitle'") ytitle("`ytitle'") legend(off)               ///
    note("Made-up data. Design after Biasi and Moser (2021), Figure 4.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6.5) ysize(4.7)
graph export "2021-09.png", width(1300) replace
graph export "2021-09.pdf", replace
