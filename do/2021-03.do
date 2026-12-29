* =====================================================================
* 2021-03  Two sources over several centuries, the break between them left open
* =====================================================================
* Design after Figure 8 of:
*   Alfani, Guido. 2021. "Economic Inequality in Preindustrial Times: Europe
*   and Beyond." Journal of Economic Literature 59 (1): 3–44.
*   https://doi.org/10.1257/jel.20191449
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202103

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per decade, with these variables:
*      year   the decade
*      s1     share from the first source, missing after it ends
*      s2     share from the second source, missing before it starts
*    Both sources have a value in the decade where they meet.
*    Replace this block with:  use "your_series.dta", clear
* ---------------------------------------------------------------------
set obs 62
generate year = 1400 + 10*_n
generate s1 = 72 - 16*(year - 1400)/300 + rnormal(0, .5) if year <= 1700
replace  s1 = 56 + 6*(year - 1700)/150 + rnormal(0, .5)  if inrange(year, 1710, 1850)
generate s2 = 67 - 15*((year - 1850)/170) + 5*sin((year - 1850)/25) + rnormal(0, .5) if year >= 1850

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local name1  "First source"
local name2  "Second source"
local xtitle "Year"
local ytitle "Share of the total (percent)"
local col1   "35 31 32"
local col2   "141 141 145"
local axis   "141 141 145"                   // colour of the axes
local grid   "228 228 228"
local xlabels "1400(50)2000"                 // ticks of the x-axis: first(step)last
local xrange  "1400 2025"                    // first and last year of the x-axis
local ylabels "30(10)100"                    // ticks of the y-axis: first(step)last

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
twoway (line s1 year, lcolor("`col1'") lwidth(vthick))                                                        ///
       (line s2 year, lcolor("`col2'") lwidth(vthick)),                                                       ///
    xlabel(`xlabels', labsize(medsmall) tlcolor("`axis'"))                                                    ///
    ylabel(`ylabels', angle(0) labsize(medsmall) tlcolor("`axis'") grid gmin gmax glcolor("`grid'") glwidth(medium)) ///
    xscale(lcolor("`axis'") range(`xrange')) yscale(lcolor("`axis'"))                                         ///
    xtitle("`xtitle'", margin(t=2)) ytitle("`ytitle'", size(medsmall))                                        ///
    legend(order(1 "`name1'" 2 "`name2'") cols(1) ring(0) position(5) symxsize(8) size(medsmall)              ///
        region(lcolor(black) fcolor(white)) bmargin(small))                                                   ///
    note("Made-up data. Design after Alfani (2021), Figure 8.", size(vsmall) color(gs8))                      ///
    graphregion(color(white) margin(r=5)) plotregion(lstyle(none) margin(zero)) xsize(6.5) ysize(3.4) scale(1.2)
graph export "2021-03.png", width(1300) replace
graph export "2021-03.pdf", replace
