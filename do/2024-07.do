* =====================================================================
* 2024-07  Six regression discontinuities: bin means, jagged intervals, straight lines
* =====================================================================
* Design after Figure 2 of:
*   Narasimhan, Veda, and Jeffrey Weaver. 2024. "Polity Size and Local
*   Government Performance: Evidence from India." American Economic Review 114
*   (11): 3385–3426.
*   https://doi.org/10.1257/aer.20221712
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202407

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per unit and outcome, with these variables:
*      outcome   1 to 6, one panel each
*      size      the running variable, which decides on which side of the cutoff a unit is
*      y         the outcome
*    From one row per unit with y1 to y6:  reshape long y, i(id) j(outcome)
* ---------------------------------------------------------------------
set obs 18000
generate outcome = 1 + mod(_n, 6)
generate w    = real(word("200 300 250 350 150 250", outcome))
generate size = 1000 + w*(2*runiform() - 1)
generate y = real(word("  .10  .30  .00  .05  .10  .08", outcome))                            ///
           + real(word(" -.09  .00  .08 -.06  .00 -.05", outcome))*(size >= 1000)                 ///
           + real(word("  .05 -.08  .04 -.05  .02  .03", outcome))*(size - 1000)/w            ///
           + rnormal(0, real(word(".28 .28 .28 .30 .32 .40", outcome)))
drop w

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Size of the unit"
local ytitle "Index"
local title1 "First index"
local title2 "Second index"
local title3 "Third index"
local title4 "Fourth index"
local title5 "Fifth index"
local title6 "Sixth outcome, without intervals"
local xlab1  "800(100)1200"                  // ticks of the x-axis, panel by panel: lowest(step)highest
local xlab2  "600(200)1400"
local xlab3  "800(100)1200"
local xlab4  "600(200)1400"
local xlab5  "800(100)1200"
local xlab6  "800(200)1200"
local cutoff 1000                            // the cutoff in the running variable
local widths "200 300 250 350 150 250"       // window on each side of the cutoff, one per panel
local decimals "1 1 1 1 1 2"                 // decimals on the y-axis, one per panel
local plain  6                               // panel without intervals and with a dashed cutoff; 0 = none
local bins   20                              // on each side
local dots   "132 132 132"
local fit    "4 108 188"
local band   "4 108 188"

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
*    Mean and 95 percent interval of each bin; the lines of the
*    intervals stop at the cutoff, and so does the fit.
* ---------------------------------------------------------------------
generate width = real(word("`widths'", outcome))
quietly keep if abs(size - `cutoff') <= width
generate over = size >= `cutoff'
generate bin = floor((size - `cutoff')/(width/`bins'))
egen mx  = mean(size), by(outcome bin)
egen my  = mean(y), by(outcome bin)
egen sd  = sd(y), by(outcome bin)
egen n   = count(y), by(outcome bin)
egen one = tag(outcome bin)
generate lo = my - 1.96*sd/sqrt(n)
generate hi = my + 1.96*sd/sqrt(n)
sort outcome mx
local dashed "lcolor("`band'") lwidth(medthin) lpattern(shortdash)"
forvalues k = 1/6 {
    local intervals ""
    foreach s in 0 1 {
        foreach v in lo hi {
            local intervals `"`intervals' (line `v' mx if one & over == `s' & outcome == `k', `dashed')"'
        }
    }
    if `k' == `plain' local intervals ""
    twoway `intervals'                                                                        ///
        (scatter my mx if one & outcome == `k', msymbol(O) msize(medsmall) mcolor("`dots'"))  ///
        (lfit y size if outcome == `k' & !over, lcolor("`fit'") lwidth(thick))                ///
        (lfit y size if outcome == `k' &  over, lcolor("`fit'") lwidth(thick)),               ///
        xline(`cutoff', lcolor(black) lwidth(medthick) lpattern(`=cond(`k' == `plain', "dash", "solid")')) ///
        xlabel(`xlab`k'', format(%9.0fc) labsize(medlarge)) xtitle("`xtitle'", size(large))   ///
        ylabel(#5, format(%4.`=word("`decimals'", `k')'f) angle(0) grid glcolor("199 201 203") labsize(medlarge)) ///
        ytitle("`ytitle'", size(large)) legend(off)                                          ///
        title("`title`k''", size(large) color(black) position(11) span margin(b=2))           ///
        graphregion(color(white) margin(r=5)) plotregion(lstyle(none) margin(l=2 r=7 t=2 b=2)) name(panel`k', replace) nodraw
}
graph combine panel1 panel2 panel3 panel4 panel5 panel6, cols(2) iscale(.5) xsize(6.5) ysize(7.4) ///
    graphregion(color(white)) imargin(small)                                                  ///
    note("Made-up data. Design after Narasimhan and Weaver (2024), Figure 2.", size(*.55) color(gs8))
graph export "2024-07.png", width(1300) replace
graph export "2024-07.pdf", replace
