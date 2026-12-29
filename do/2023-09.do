* =====================================================================
* 2023-09  Outcome along a dose: three groups, joined markers, red line at zero
* =====================================================================
* Design after Figure 2 of:
*   Goldhaber, Dan, Thomas J. Kane, Andrew McEachin, Emily Morton, Tyler
*   Patterson, and Douglas O. Staiger. 2023. "The Educational Consequences of
*   Remote and Hybrid Instruction during the Pandemic." American Economic
*   Review: Insights 5 (3): 377–392.
*   https://doi.org/10.1257/aeri.20220180
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202309

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per group and step of the dose, with these variables:
*      group   1, 2 or 3
*      dose    mean dose within the step (0 to 100 percent)
*      y       mean outcome of the group at that step, relative to zero
*    Steps need not be evenly spaced: put each point at its mean dose.
* ---------------------------------------------------------------------
set obs 21
generate group = ceil(_n/7)
bysort group: generate step = _n
generate dose = real(word("0 8 21 33 48 60 78", step))
generate y = -.03 - .07*group - .11*sin(dose/27) + rnormal(0, .012)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Dose (percent of the full treatment)"
local ytitle "Outcome relative to expectation (SD)"
local name1  "Group one"
local name2  "Group two"
local name3  "Group three"
local col1   "4 84 132"
local col2   "84 140 68"
local col3   "164 60 76"
local zero   "196 36 60"                     // colour of the line at zero
local xlabels "0(10)80"                      // labels of the x-axis: first(step)last
local xmin   -1.5                            // ends of the x-axis, a little beyond the labels
local xmax   81.5
local ylabels `"0 "0" -.4(.1)-.1"'            // labels of the y-axis; zero without decimals
local ymin   -.41                            // ends of the y-axis
local ymax   .015
local corner 2                               // place of the legend, as on a clock: 2 is upper right

* ---------------------------------------------------------------------
* 3. DRAW. The groups differ in colour and in the shape of the marker.
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
local w "lwidth(medthick) msize(large)"
twoway (connected y dose if group == 1, msymbol(O) color("`col1'") `w')                       ///
       (connected y dose if group == 2, msymbol(T) color("`col2'") `w')                       ///
       (connected y dose if group == 3, msymbol(S) color("`col3'") `w'),                      ///
    yline(0, lcolor("`zero'") lwidth(thick))                                                  ///
    ylabel(`ylabels', format(%3.1f) angle(0) grid glcolor("199 201 203") glwidth(medium))     ///
    yscale(range(`ymin' `ymax')) xlabel(`xlabels') xscale(range(`xmin' `xmax'))               ///
    xtitle("`xtitle'", size(medlarge) margin(t=2)) ytitle("`ytitle'", size(medlarge))         ///
    legend(order(1 "`name1'" 2 "`name2'" 3 "`name3'") cols(1) position(`corner') ring(0)      ///
           region(lcolor(black) fcolor(white)) bmargin(r=4 t=8) size(medsmall))               ///
    note("Made-up data. Design after Goldhaber et al. (2023), Figure 2.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none) margin(zero)) xsize(6.5) ysize(4.1)
graph export "2023-09.png", width(1300) replace
graph export "2023-09.pdf", replace
