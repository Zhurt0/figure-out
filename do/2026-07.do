* =====================================================================
* 2026-07  Effects by year: one group, and its difference from the other
* =====================================================================
* Design after Figure 4 of:
*   Ager, Philipp, Marc Goñi, and Kjell G. Salvanes. 2026. "Gender-Biased
*   Technological Change: Milking Machines and the Exodus of Women from
*   Farming." American Economic Review 116 (1): 246–286.
*   https://doi.org/10.1257/aer.20240167
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202607

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per panel and year, with these variables:
*      p       panel: 1 the effect in group A, 2 group A minus group B
*      t       years since the start, 1 to 25
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    The base year has b = 0 and no interval (lo and hi missing).
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
local base 12
set obs 50
generate p  = ceil(_n/25)
generate t  = mod(_n - 1, 25) + 1
generate b  = rnormal(0, .8) + cond(t > `base', -7*(1 - exp(-(t - `base')/4)), 0) if p == 1
replace  b  = rnormal(0, .8) + .7*(t - `base')                                    if p == 2
generate se = 1 + .25*abs(t - `base')
replace  b  = 0 if t == `base'
generate lo = b - 1.96*se if t != `base'
generate hi = b + 1.96*se if t != `base'

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local title1  `" "Effect in group A" " " "'
local title2  `" "Difference in effects," "group A versus group B" "'
local ytitle1 "{&gamma}{superscript:A} estimate"
local ytitle2 "{&gamma}{superscript:A} - {&gamma}{superscript:B} estimate"
local xtitle  `" "Years since the start" "of the change" "'
local dark1   "36 28 36"                     // line and markers, panel 1
local pale1   "156 156 164"                  // intervals, panel 1
local dark2   "4 164 100"
local pale2   "140 204 172"
local zero    "220 36 44"
local ylabels "-20(10)20"                    // ticks of the y-axis: first(step)last
local yrange "-22 22"                        // lowest and highest value of the y-axis
local xlabels "1 5(5)25"                     // ticks of the x-axis
quietly summarize t
local xrange  "`=r(min) - 1' `=r(max) + .5'"  // ends of the x-axis

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
forvalues k = 1/2 {
    twoway (rspike lo hi t if p == `k', lcolor("`pale`k''") lwidth(thick))                     ///
           (connected b t if p == `k', msymbol(T) msize(medlarge) mcolor("`dark`k''")              ///
               lcolor("`dark`k''") lwidth(medthick)),                                              ///
        yline(0, lcolor("`zero'") lpattern(dash) lwidth(thick)) legend(off)                     ///
        ylabel(`ylabels', angle(0) labsize(large) grid glcolor("196 200 200") glpattern(solid)) ///
        yscale(range(`yrange')) xlabel(`xlabels', labsize(large)) xscale(range(`xrange'))       ///
        xtitle(`xtitle', size(vlarge)) ytitle("`ytitle`k''", size(vlarge))                      ///
        title(`title`k'', size(vlarge) color(black) position(11) span justification(left))      ///
        graphregion(color(white)) plotregion(lstyle(none) margin(zero)) name(p`k', replace) nodraw
}
graph combine p1 p2, cols(2) xsize(7.6) ysize(3.6) graphregion(color(white))                    ///
    note("Made-up data. Design after Ager, Goñi, and Salvanes (2026), Figure 4.", size(small) color(gs8))
graph export "2026-07.png", width(1300) replace
graph export "2026-07.pdf", replace
