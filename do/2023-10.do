* =====================================================================
* 2023-10  Index with a base year at 100: one series in red leaves the others
* =====================================================================
* Design after Figure 5 of:
*   Brooks, Leah, and Zachary Liscow. 2023. "Infrastructure Costs." American
*   Economic Journal: Applied Economics 15 (2): 1–30.
*   https://doi.org/10.1257/app.20200398
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202310

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per year, with these variables:
*      year      calendar year
*      outcome   the series of interest (missing where it is not measured)
*      cause1, cause1b, cause2   series that might explain it, any units
*    Replace the made-up lines with:  use "your_series.dta", clear
* ---------------------------------------------------------------------
set obs 34
generate year    = 1974 + _n
generate outcome = 50 + 10*max(year - 1984, 0) - 9*max(year - 1996, 0)
replace  outcome = . if mod(year - 1978, 3) != 0
generate cause1  = 20 + .15*(year - 1975) + rnormal(0, .35)
generate cause1b = cause1 + .11*max(year - 1986, 0) + rnormal(0, .3)
generate cause2  = 8 - .06*(year - 1975) + rnormal(0, .15)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local base   1978                            // every series is 100 in this year
local ytitle "Series indexed to `base' = 100"
local red    "237 28 37"
local blue   "0 90 170"
local green  "70 167 72"
local xlabels "1980(10)2010"                 // labels of the x-axis: first(step)last
local ylabels "100(100)400"                  // labels of the y-axis
quietly summarize year
local xmin   = r(min) - 1                    // ends of the x-axis, with room for the names on the right
local xmax   = r(max) + 3
local ymin   50                              // ends of the y-axis
local ymax   430
* names of the lines, each with its place: y, x
local name_outcome `"300 1989 "Outcome" "of interest""'
local name_cause1b `"205 1980 "Possible cause 1," "second measure""'
local name_cause1  `"103 2005 "Possible cause 1""'
local name_cause2  `"62 1989 "Possible cause 2""'
local pointer      "178 1983 124 1990"        // from the name to its line: y x y x

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
foreach v in outcome cause1 cause1b cause2 {
    quietly summarize `v' if year == `base'
    replace `v' = 100*`v'/r(mean)
}
twoway (line outcome year if !missing(outcome), lcolor("`red'") lwidth(thick))               ///
       (line cause2 year,  lcolor("`green'") lwidth(thick))                                  ///
       (line cause1 year,  lcolor("`blue'") lwidth(thick))                                   ///
       (line cause1b year, lcolor("`blue'") lwidth(thick) lpattern(dash))                    ///
       (pci `pointer', lcolor(black) lwidth(medthin)),                                       ///
    text(`name_outcome', color("`red'") size(medlarge))                                      ///
    text(`name_cause1b', color("`blue'") size(medlarge))                                     ///
    text(`name_cause1',  color("`blue'") size(medlarge))                                     ///
    text(`name_cause2',  color("`green'") size(medlarge))                                    ///
    ylabel(`ylabels', angle(0) nogrid labsize(medlarge)) yscale(range(`ymin' `ymax'))        ///
    xlabel(`xlabels', labsize(medlarge)) xscale(range(`xmin' `xmax'))                        ///
    ytitle("`ytitle'", size(large) margin(r=2)) xtitle("") legend(off)                       ///
    note("Made-up data. Design after Brooks and Liscow (2023), Figure 5.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none) margin(zero)) xsize(6.5) ysize(4)
graph export "2023-10.png", width(1300) replace
graph export "2023-10.pdf", replace
