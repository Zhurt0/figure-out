* =====================================================================
* 2025-03  Sorted bars with the name and the value written inside
* =====================================================================
* Design after Figure 1 of:
*   Ajzenman, Nicolás, Bruno Ferman, and Pedro C. Sant'Anna. 2025.
*   "Discrimination in the Formation of Academic Networks: A Field Experiment
*   on #EconTwitter." American Economic Review: Insights 7 (3): 357–375.
*   https://doi.org/10.1257/aeri.20240298
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202503

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per group, with these variables:
*      p           share;  lo, hi   ends of the 95 percent interval
*      w1 to w4    name of the group, one short word per line
*    Replace this block with:  use "your_shares.dta", clear
* ---------------------------------------------------------------------
set obs 8
generate w1 = cond(_n <= 4, "Type A", "Type B")
generate w2 = cond(inlist(mod(_n, 4), 1, 2), "young", "old")
generate w3 = cond(mod(_n, 2), "short", "long")
generate w4 = "form"
generate p  = .30 + .06*(w1 == "Type B") + .10*(w3 == "long") + .03*(w2 == "old") + rnormal(0, .01)
generate se = sqrt(p*(1 - p)/900)
generate lo = p - 1.96*se
generate hi = p + 1.96*se

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local ytitle "Share with the outcome"
local fill   "231 231 232"                   // bars
local ink    "35 31 32"                      // intervals and text
local ytext  .125                            // height of the name inside the bar
local yvalue .025                            // height of the value inside the bar
local format "%5.3f"                         // three decimals in that value
local ylabels `" 0 "0" .1 "0.1" .2 "0.2" .3 "0.3" .4 "0.4" .5 "0.5" "'   // ticks of the y-axis and what is written there

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
sort p
generate x = _n
local inside ""
forvalues i = 1/`=_N' {
    local v = string(p[`i'], "`format'")
    local inside `"`inside' text(`ytext' `i' "`=w1[`i']'" "`=w2[`i']'" "`=w3[`i']'" "`=w4[`i']'", size(medlarge))"'
    local inside `"`inside' text(`yvalue' `i' "`v'", size(medlarge))"'
}
twoway (bar p x, barwidth(.9) color("`fill'") fintensity(100) lwidth(none))              ///
       (rcap lo hi x, lcolor("`ink'") lwidth(thick) msize(large)),                       ///
    `inside' xlabel(none) xtitle("") legend(off)                                         ///
    xscale(range(.5 `=_N + .5') lwidth(medthick)) yscale(lwidth(medthick))                      ///
    ylabel(`ylabels', angle(0) labsize(medium)                                           ///
        grid gmin gmax glcolor("199 200 202") glpattern(solid) glwidth(medthick))        ///
    ytitle("`ytitle'", size(medlarge))                                                   ///
    note("Made-up data. Design after Ajzenman, Ferman, and Sant'Anna (2025), Figure 1.", ///
        size(small) color(gs8))                                                          ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(8) ysize(3.6)
graph export "2025-03.png", width(1300) replace
graph export "2025-03.pdf", replace
