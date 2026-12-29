* =====================================================================
* 2021-08  Binned means joined by lines, four measures, 45 degree line
* =====================================================================
* Design after Figure 1 of:
*   Adermon, Adrian, Mikael Lindahl, and Mårten Palme. 2021. "Dynastic Human
*   Capital, Inequality, and Intergenerational Mobility." American Economic
*   Review 111 (5): 1523–1548.
*   https://doi.org/10.1257/aer.20190553
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202108

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per person and measure, with these variables:
*      m       which of the four measures of the x-variable, 1 to 4
*      x       the measure, in standard deviations;  y  the outcome
*    Replace this block with:  use "your_long_data.dta", clear
* ---------------------------------------------------------------------
set obs 40000
generate m = 1 + mod(_n, 4)
generate x = rnormal(0, .6 + .1*m)
generate y = (.72 - .13*m)*x - .03*x^2 + rnormal(0, .5)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Measure of the background (standard deviations)"
local ytitle "Outcome (standard deviations)"
local names  `" "Measure 1" "Measure 2" "Measure 3" "Measure 4" "'
local cols   `" "44 46 53" "246 159 19" "85 190 235" "34 167 115" "'
local marks  "O T S +"
local bins   18                              // number of bins of equal size
local ylow   -1                              // the 45 degree line is cut at
local yhigh  .9                              // these ends of the y-axis
local ylabels `" -.5 "-0.5" 0 "0" .5 "0.5" "' // labels of the y-axis: place "text"
local xlabels "-2(1)2"                       // ticks of the x-axis: first(step)last

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
generate bin = .
forvalues k = 1/4 {
    xtile q = x if m == `k', nquantiles(`bins')
    replace bin = q if m == `k'
    drop q
}
collapse (mean) x y, by(m bin)
local lines ""
local keys  ""
forvalues k = 1/4 {
    local c : word `k' of `cols'
    local s : word `k' of `marks'
    local n : word `k' of `names'
    local z = cond("`s'" == "+", "large", "medium")
    local lines `"`lines' (connected y x if m == `k', msymbol(`s') msize(`z') mlwidth(thick) color("`c'") lwidth(thick))"'
    local keys  `"`keys' `k' "`n'""'
}
twoway `lines' (function y = x, range(`ylow' `yhigh') lcolor("196 196 198") lwidth(thick)), ///
    ylabel(`ylabels', angle(0) labsize(medlarge) noticks                                    ///
        grid gmin gmax glcolor("206 207 209") glpattern(solid) glwidth(medium))             ///
    yscale(range(`ylow' `yhigh')) xlabel(`xlabels', labsize(medlarge) noticks)              ///
    xtitle("`xtitle'", size(medlarge) margin(t=2)) ytitle("`ytitle'", size(medlarge))       ///
    legend(order(`keys') rows(1) size(medium) symxsize(7) region(lcolor("44 46 53")))       ///
    note("Made-up data. Design after Adermon, Lindahl, and Palme (2021), Figure 1.",        ///
        size(small) color(gs8))                                                             ///
    graphregion(color(white)) plotregion(lstyle(none) margin(t=0 b=0)) xsize(7.5) ysize(3.9)
graph export "2021-08.png", width(1300) replace
graph export "2021-08.pdf", replace
