* =====================================================================
* 2026-08  Effects by quantile: five groups with markers and pale bands
* =====================================================================
* Design after Figure 1 of:
*   Carpenter, Christopher S., Donn Feir, Krishna Pendakur, and Casey Warman.
*   2026. "Nonbinary and Transgender Identities and Earnings: Evidence from a
*   National Census." American Economic Review: Insights 8 (1): 36–52.
*   https://doi.org/10.1257/aeri.20240571
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202608

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per quantile and group, with these variables:
*      q        quantile, 10 to 90
*      group    1 to 5
*      b        effect at this quantile;  lo, hi   ends of the interval
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 45
generate group = ceil(_n/9)
generate q     = 10*(1 + mod(_n - 1, 9))
generate start = real(word("-.06 -.12 -.17 -.21 -.30", group))
generate slope = real(word("-.0012 -.0018 -.0008 -.0019 -.0030", group))
generate se    = real(word(".020 .024 .016 .003 .013", group))
generate b     = start + slope*(q - 10) + .02*sin(q/12 + group) + rnormal(0, .004)
generate lo    = b - 1.96*se*(1 + abs(q - 50)/60)
generate hi    = b + 1.96*se*(1 + abs(q - 50)/60)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Quantile"
local ytitle "Transformed coefficients (e{superscript:{it:b}} - 1)"
local names   `" "Group 1" "Group 2" "Group 3" "Group 4" "Group 5" "'
local colours `" "219 33 41" "0 171 78" "36 92 170" "251 176 24" "129 42 144" "'
local markers "T S T D O"
local turned  3                               // the triangle of this group points down
local xlabels "10(10)90"                     // ticks of the x-axis: first(step)last
local ylabels "-.7(.1)0"                     // ticks of the y-axis: first(step)last
local yformat "%3.1f"                        // digits of the y-axis labels
local yrange "-.75 .03"                      // lowest and highest value of the y-axis
local keypos 7                               // place of the legend in the plot, as on a clock

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
* all bands first, then the lines, so that no band covers a line
local bands
local lines
local order
forvalues g = 1/5 {
    local col : word `g' of `colours'
    local mar : word `g' of `markers'
    local nam : word `g' of `names'
    local turn = cond(`g' == `turned', 180, 0)
    local bands `"`bands' (rarea lo hi q if group == `g', fcolor("`col'%15") lwidth(none))"'
    local lines `"`lines' (connected b q if group == `g', lcolor("`col'") lwidth(thick)"'
    local lines `"`lines' msymbol(`mar') msangle(`turn') mcolor("`col'") msize(large))"'
    local order `"`order' `=`g' + 5' "`nam'""'
}
twoway `bands' `lines',                                                                      ///
    yline(0, lcolor(black) lwidth(medthin))                                                  ///
    ylabel(`ylabels', angle(0) format(`yformat') labsize(medium) grid gmin glcolor("199 200 202")) ///
    yscale(range(`yrange')) xlabel(`xlabels', labsize(medium))                               ///
    xtitle("`xtitle'", size(medlarge)) ytitle("`ytitle'", size(medlarge))                    ///
    legend(order(`order') cols(1) ring(0) position(`keypos') bmargin(l=3 b=3) symxsize(12)   ///
        region(lcolor(black) lwidth(medthick)))                                              ///
    note("Made-up data. Design after Carpenter et al. (2026), Figure 1.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(7) ysize(4.5)
graph export "2026-08.png", width(1300) replace
graph export "2026-08.pdf", replace
