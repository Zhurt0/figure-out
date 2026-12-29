* =====================================================================
* 2022-09  Index with the first year at one, in a band that is not symmetric
* =====================================================================
* Design after Figure 4 of:
*   Yeh, Chen, Claudia Macaluso, and Brad Hershbein. 2022. "Monopsony in the
*   US Labor Market." American Economic Review 112 (7): 2099–2138.
*   https://doi.org/10.1257/aer.20200025
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per census year, with these variables:
*      year     the year
*      index    the estimate, divided by its value in the first year
*      lo, hi   ends of the interval; they need not be symmetric
*    Replace this block with:  use "your_index.dta", clear
* ---------------------------------------------------------------------
input year index lo hi
1975 1     1     1
1980 1.03  1.01  1.07
1985 1.06  1.03  1.11
1990 1.08  1.05  1.12
1995 1.05   .86  1.08
2000 1.09  1.07  1.14
2005 1.12  1.09  1.18
2010 1.10  1.06  1.17
end

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Year"
local ytitle "Outcome (first year = 1)"
quietly levelsof year, local(years)          // labels of the x-axis: only the years that are measured
quietly summarize year
local xmin   = r(min)                        // ends of the x-axis
local xmax   = r(max) + 1
local ylabels `".8 "0.8" .9 "0.9" 1 "1" 1.1 "1.1" 1.2 "1.2""'     // labels of the y-axis: value "text"
local yticks ".8(.02)1.24"                   // small ticks between them: first(step)last
local ymin   .8                              // ends of the y-axis
local ymax   1.25
local line   "35 31 32"
local band   "232 232 232"

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
twoway (rarea lo hi year, color("`band'") fintensity(100) lwidth(none))                                    ///
       (connected index year, lcolor("`line'") mcolor("`line'") lwidth(medthick)             ///
           msymbol(O) msize(large)),                                                         ///
    xlabel(`years') ylabel(`ylabels', angle(0) nogrid)                                       ///
    ymtick(`yticks') yscale(range(`ymin' `ymax')) xscale(range(`xmin' `xmax'))               ///
    xtitle("`xtitle'") ytitle("`ytitle'") legend(off)                                        ///
    note("Made-up data. Design after Yeh, Macaluso, and Hershbein (2022), Figure 4.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none) margin(zero)) xsize(6.5) ysize(4.3)
graph export "2022-09.png", width(1300) replace
graph export "2022-09.pdf", replace
