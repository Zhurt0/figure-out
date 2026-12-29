* =====================================================================
* 2026-01  Event study: hollow circles, capped intervals, base periods marked
* =====================================================================
* Design after Figure 1 of:
*   Andersen, Steffen, Elin Colmsjö, Gianpaolo Parise, and Kim Peijnenburg.
*   2026. "Breaking Bad: How Health Shocks Prompt Crime." American Economic
*   Journal: Applied Economics 18 (1): 88–119.
*   https://doi.org/10.1257/app.20220769
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202601

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per period, with these variables:
*      t       period relative to the event; -7 stands for "before -6"
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    Base periods have b = 0 and no interval (lo and hi missing).
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 18
generate t  = _n - 8
generate b  = cond(t < 0, rnormal(0, .1), 1.5*(1 - exp(-(t + 1)/4)) + rnormal(0, .08))
generate se = .18 + .02*abs(t)
replace  b  = 0 if inlist(t, -7, -1)
generate lo = b - 1.96*se if !inlist(t, -7, -1)
generate hi = b + 1.96*se if !inlist(t, -7, -1)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Years since the event"
local ytitle "Effect on the outcome (percentage points)"
local ink    "49 49 49"                      // colour of the estimates
local ref    "145 145 145"                   // colour of the dashed lines
local early  "<-6"                           // label of the first period, which holds all earlier ones
quietly summarize t
local first = r(min)
local last  = r(max)
* text in the corner: a plain mean here; replace by your own estimate, or leave empty
quietly summarize b if t >= 0
local corner = "Average effect: " + string(r(mean), "%4.2f")
local texty  -.4                             // height of this text, on the y-axis

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
local xl `"`first' "`early'""'
forvalues k = `=`first' + 1'/`last' {
    local s = cond(`k' > 0, "+", "")
    local xl `"`xl' `k' "`s'`k'""'
}
twoway (rcap lo hi t, lcolor("`ink'") lwidth(medthick) msize(medium))                       ///
       (scatter b t, msymbol(Oh) msize(large) mlwidth(medthick) mcolor("`ink'")),            ///
    yline(0, lcolor("`ref'") lpattern(dash)) xline(0, lcolor("`ref'") lpattern(dash))        ///
    xlabel(`xl', angle(45) labsize(small)) ylabel(, angle(0) labsize(small) nogrid)          ///
    xtitle("`xtitle'") ytitle("`ytitle'") legend(off)                                        ///
    text(`texty' `last' "`corner'", placement(w) size(small))                                ///
    note("Made-up data. Design after Andersen, Colmsjö, Parise, and Peijnenburg (2026), Figure 1.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6.5) ysize(4.8)
graph export "2026-01.png", width(1300) replace
graph export "2026-01.pdf", replace
