* =====================================================================
* 2021-07  Paired bars above and below zero, with small intervals
* =====================================================================
* Design after Figure 2 of:
*   Deryugina, Tatyana, Olga Shurchkov, and Jenna Stearns. 2021. "COVID-19
*   Disruptions Disproportionately Affect Female Academics." AEA Papers and
*   Proceedings 111: 164–168.
*   https://doi.org/10.1257/pandp.20211017
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202107

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per activity and group, with these variables:
*      act     activity, 1 to 7;  group  1 or 2
*      b       mean change;  lo, hi   ends of the 95 percent interval
*    Replace this block with:  use "your_means.dta", clear
* ---------------------------------------------------------------------
set obs 14
generate act   = ceil(_n/2)
generate group = 2 - mod(_n, 2)
generate b     = .8*cos(act*1.1) + cond(group == 2, .25, 0) + rnormal(0, .05)
generate se    = runiform(.015, .035)
generate lo    = b - 1.96*se
generate hi    = b + 1.96*se

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local ytitle "Change (hours per day)"
local acts   `" 1 "Activity A" 2 "Activity B" 3 "Activity C" 4 "Activity D" 5 "Activity E" 6 "Activity F" 7 "Activity G" "'
local name1  "Group 1"
local name2  "Group 2"
local bar1   "74 88 118"                     // bars of group 1, and their edge
local edge1  "28 45 82"
local bar2   "148 168 185"                   // bars of group 2, and their edge
local edge2  "123 147 168"
local ink    "35 31 32"                      // colour of the intervals
local ylabels `" -1 "-1" -.5 "-0.5" 0 "0" .5 "0.5" 1 "1" 1.5 "1.5" "'   // labels of the y-axis: place "text"
quietly summarize act
local xrange `=r(min) - .5' `=r(max) + .4'   // room for the outer bars

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
generate x = act + cond(group == 1, -.13, .13)
twoway (bar b x if group == 1, barwidth(.25) fcolor("`bar1'") fintensity(100) lcolor("`edge1'") lwidth(thick)) ///
       (bar b x if group == 2, barwidth(.25) fcolor("`bar2'") fintensity(100) lcolor("`edge2'") lwidth(thick)) ///
       (rcap lo hi x, lcolor("`ink'") lwidth(medthick) msize(medsmall)),                                      ///
    xlabel(`acts', angle(45) noticks labgap(2) labsize(medlarge))                                             ///
    xscale(range(`xrange') lwidth(medthick)) yscale(lwidth(medthick))                                         ///
    xtitle("")                                                                                                ///
    ylabel(`ylabels', angle(0) labsize(medlarge)                                                              ///
        grid gmin gmax glcolor("199 200 202") glpattern(solid) glwidth(medthick))                             ///
    ytitle("`ytitle'", size(large))                                                                           ///
    legend(order(1 "`name1'" 2 "`name2'") rows(1) ring(0) position(5) size(medlarge)                          ///
        symxsize(9) region(fcolor(white) lcolor("`ink'") lwidth(medthick)))                                   ///
    note("Made-up data. Design after Deryugina, Shurchkov, and Stearns (2021), Figure 2.",                    ///
        size(vsmall) color(gs8))                                                                              ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6.5) ysize(4.5)
graph export "2021-07.png", width(1300) replace
graph export "2021-07.pdf", replace
