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
generate b  = cond(year < 1990, rnormal(0, .05), -.5*sin((year - 1990)/9) + rnormal(0, .05))
generate se = .06 + .004*abs(year - 1990)
replace  b  = 0 if year == 1990
replace  se = 0 if year == 1990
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
local policy 1991                            // place of the vertical line, here just after the base year
local xlabels "1980 1990 2000 2010 2018"     // years with a label
local xticks  "1980(2)2018"                  // years with a small tick: first(step)last
local ylabels "-1(.5).5"                     // ticks of the y-axis: first(step)last
local yformat "%3.1f"                        // decimals of the labels of the y-axis
local ymin   -1.03                           // lower end of the vertical line
local ymax   .53                             // upper end of the vertical line
quietly summarize year
local xmin = r(min) - 1                      // the x-axis and the zero line are
local xmax = r(max) + 1                      // a little wider than the data

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
* The dotted lines are drawn as plots so that they lie on the band.
twoway (rarea lo hi year, fcolor("`band'") fintensity(100) lcolor("`edge'") lwidth(medthick))              ///
       (pci 0 `xmin' 0 `xmax', lcolor("`ink'") lpattern(vshortdash) lwidth(medthick))                      ///
       (pci `ymin' `policy' `ymax' `policy', lcolor("`ink'") lpattern(vshortdash) lwidth(medthick))        ///
       (connected b year, msymbol(O) msize(medlarge) mcolor("`ink'") lcolor("`ink'") lwidth(thick)),       ///
    xlabel(`xlabels') xmtick(`xticks', tlength(*1.6)) ylabel(`ylabels', angle(0) format(`yformat') nogrid) ///
    xscale(range(`xmin' `xmax')) xtitle("`xtitle'") ytitle("`ytitle'") legend(off)                         ///
    note("Made-up data. Design after Biasi and Moser (2021), Figure 4.", size(vsmall) color(gs8))          ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6.5) ysize(4.7)
graph export "2021-09.png", width(1300) replace
graph export "2021-09.pdf", replace
