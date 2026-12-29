* =====================================================================
* 2026-04  Binned means on a log axis, three groups, slopes in the legend
* =====================================================================
* Design after Figure 3 of:
*   Bloom, Nicholas, Leonardo Iacovone, Mariana Pereira-López, and John Van
*   Reenen. 2026. "Management and Misallocation in Mexico." American Economic
*   Journal: Macroeconomics 18 (2): 429–456.
*   https://doi.org/10.1257/mac.20220034
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202604

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per firm, with these variables:
*      g       group, 1 to 3
*      score   the x-variable, between 0 and 1;  size  the y-variable, above 0
*    Replace this block with:  use "your_firms.dta", clear
* ---------------------------------------------------------------------
set obs 9000
generate g     = 1 + mod(_n, 3)
generate score = rbeta(3, 3)*cond(g == 2, .85, .95)
generate slope = cond(g == 1, 2.3, cond(g == 2, 1.1, 3.1))
generate size  = exp(cond(g == 2, 3.1, 2.9) + slope*score + rnormal(0, .5))

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Score"
local ytitle "Size (log scale)"
local names  `" "Group 1" "Group 2" "Group 3" "'
local cols   `" "36 75 131" "52 153 97" "95 167 220" "'
local marks  "O T S"
local bins   35                              // number of bins of equal size
local ylab   "15 30 60 120 240"              // plain numbers, evenly spaced in logs
* ticks of the x-axis: each value with its text, or simply first(step)last
local xlab   `"0 "0" .2 "0.2" .4 "0.4" .6 "0.6" .8 "0.8""'
local keypos 11                              // place of the legend in the plot, as on a clock

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
generate lsize = ln(size)
generate bin = .
forvalues k = 1/3 {
    quietly regress lsize score if g == `k', vce(robust)
    local a`k' = _b[_cons]
    local b`k' = _b[score]
    local slope`k' = "Slope " + string(_b[score], "%5.3f") + " (" + string(_se[score], "%5.3f") + ")"
    xtile q = score if g == `k', nquantiles(`bins')
    replace bin = q if g == `k'
    drop q
}
collapse (mean) score lsize, by(g bin)
generate size = exp(lsize)                   // geometric mean, as the fit is in logs
generate fit  = .
local dots  ""
local lines ""
local keys  ""
forvalues k = 1/3 {
    replace fit = exp(`a`k'' + `b`k''*score) if g == `k'
    local c : word `k' of `cols'
    local s : word `k' of `marks'
    local n : word `k' of `names'
    local dots  `"`dots' (scatter size score if g == `k', msymbol(`s') msize(medlarge) mcolor("`c'"))"'
    local lines `"`lines' (line fit score if g == `k', sort lcolor("`c'") lwidth(thick))"'
    local keys  `"`keys' `k' "`n'" "`slope`k''""'
}
twoway `dots' `lines', yscale(log lwidth(medthick)) xscale(lwidth(medthick))                    ///
    ylabel(`ylab', angle(0) labsize(medlarge)                                                   ///
        grid gmin gmax glcolor("199 200 202") glpattern(solid) glwidth(medthick))               ///
    xlabel(`xlab', labsize(medlarge))                                                           ///
    xtitle("`xtitle'", size(medlarge)) ytitle("`ytitle'", size(large))                          ///
    legend(order(`keys') cols(1) ring(0) position(`keypos') bmargin(l=4 t=3) size(medlarge) rowgap(2) ///
        region(fcolor(white) lcolor("35 31 32") lwidth(medthick)))                              ///
    note("Made-up data. Design after Bloom et al. (2026), Figure 3.", size(vsmall) color(gs8))  ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6.5) ysize(4.3)
graph export "2026-04.png", width(1300) replace
graph export "2026-04.pdf", replace
