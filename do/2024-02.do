* =====================================================================
* 2024-02  Two cumulative distributions as step lines
* =====================================================================
* Design after Figure 2 of:
*   Kofoed, Michael S., Lucas Gebhart, Dallas Gilmore, and Ryan Moschitto.
*   2024. "Zooming to Class? Experimental Evidence on College Students’ Online
*   Learning during COVID-19." American Economic Review: Insights 6 (3):
*   324–340.
*   https://doi.org/10.1257/aeri.20230077
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202402

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per person, with these variables:
*      y        outcome
*      group    1 or 2
*    Replace this block with:  use "your_persons.dta", clear
* ---------------------------------------------------------------------
set obs 420
generate group = 1 + (_n > 210)
generate y = cond(group == 1, 52 + 9*rnormal(), 58 + 8*rnormal())
replace  y = min(max(round(y, .1), 21), 89)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Outcome (score)"
local ytitle "Cumulative probability"
local name1  "First group"
local name2  "Second group"
local dark   "35 31 32"
local grey   "129 130 133"
local xlabels "20(10)90"                     // ticks of the x-axis: lowest(step)highest

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
* share of the group at or below each value; equal values get one height
cumul y, generate(share) by(group) equal
sort group share y
twoway (line share y if group == 1, connect(J) lcolor("`dark'") lwidth(thick))              ///
       (line share y if group == 2, connect(J) lcolor("`grey'") lwidth(thick) lpattern(dash)), ///
    legend(order(1 "`name1'" 2 "`name2'") cols(1) ring(0) position(11) bmargin(l=3 t=9)      ///
        symxsize(10) size(medium) region(lcolor(black) lwidth(medthick) margin(medsmall)))   ///
    ylabel(0(.2)1, angle(0) format(%2.1f) labsize(medium) grid gmin gmax glcolor("199 200 202") glwidth(medthick)) ///
    xlabel(`xlabels', labsize(medium))                                                        ///
    xtitle("`xtitle'", size(medlarge)) ytitle("`ytitle'", size(medlarge))                    ///
    note("Made-up data. Design after Kofoed et al. (2024), Figure 2.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(5.5) ysize(4.8)
graph export "2024-02.png", width(1300) replace
graph export "2024-02.pdf", replace
