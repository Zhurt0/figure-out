* =====================================================================
* 2022-01  Two measures side by side, the same two groups as circles and squares
* =====================================================================
* Design after Figure 1 of:
*   Flood, Sarah, Joel McMurry, Aaron Sojourner, and Matthew Wiswall. 2022.
*   "Inequality in Early Care Experienced by US Children." Journal of Economic
*   Perspectives 36 (2): 199–222.
*   https://doi.org/10.1257/jep.36.2.199
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202201

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per survey year, with these variables:
*      year        the survey year
*      a1, b1      first measure, group A and group B
*      a2, b2      second measure, group A and group B
*    Replace this block with:  use "your_survey.dta", clear
* ---------------------------------------------------------------------
set obs 17
generate year = 2004 + _n - 1
generate a1 = 48 - .15*_n + rnormal(0, .3)
generate b1 = 41 + .35*_n + rnormal(0, .3)
generate a2 = 14 + .30*max(_n - 7, 0) + rnormal(0, .2)
generate b2 = 13 - .12*_n + rnormal(0, .2)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local nameA  "Group A"
local nameB  "Group B"
local title1 "Total hours"
local title2 "Direct hours"
local xlabels  "2000(5)2020"                 // ticks of the x-axis: first(step)last
local ylabels1 "40(2)52"                     // ticks of the y-axis, left panel
local ylabels2 "10(2)20"                     // ticks of the y-axis, right panel
local xtitle "Survey year"
local ytitle "Hours"
local colA   "35 31 32"
local colB   "148 148 152"
local grid   "199 200 202"

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
forvalues p = 1/2 {
    twoway (connected a`p' year, lcolor("`colA'") mcolor("`colA'") lwidth(medthick)          ///
               msymbol(Oh) mlwidth(medthick))                                                ///
           (connected b`p' year, lcolor("`colB'") mcolor("`colB'") lwidth(medthick)          ///
               msymbol(Sh) mlwidth(medthick)),                                               ///
        xlabel(`xlabels') ylabel(`ylabels`p'', angle(0) grid gmin gmax glcolor("`grid'"))    ///
        xtitle("`xtitle'") ytitle("`ytitle'") title("`title`p''", size(medium) color(black)) ///
        legend(order(1 "`nameA'" 2 "`nameB'") cols(1) ring(0) position(11) symxsize(9)       ///
            region(lcolor(black) fcolor(white)) bmargin(small))                              ///
        graphregion(color(white)) plotregion(lstyle(none)) name(panel`p', replace) nodraw
}
graph combine panel1 panel2, cols(2) xsize(6.5) ysize(4) graphregion(color(white)) iscale(.95) ///
    note("Made-up data. Design after Flood et al. (2022), Figure 1.", size(vsmall) color(gs8))
graph export "2022-01.png", width(1300) replace
graph export "2022-01.pdf", replace
