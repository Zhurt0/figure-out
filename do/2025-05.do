* =====================================================================
* 2025-05  Dots with a line fitted before and one after the event, two outcomes
* =====================================================================
* Design after Figure 1 of:
*   Hagedorn, Marcus, Iourii Manovskii, and Kurt Mitman. 2025. "The Impact of
*   Unemployment Benefit Extensions on Employment: The 2014 Employment
*   Miracle?" American Economic Journal: Macroeconomics 17 (4): 168–203.
*   https://doi.org/10.1257/mac.20200239
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202505

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per quarter, with these variables:
*      q        quarter (Stata quarterly date)
*      y1, y2   difference between the two groups in each outcome
*    Replace this block with:  use "your_quarters.dta", clear
* ---------------------------------------------------------------------
set obs 20
generate q  = tq(2003q1) + _n - 1
format   q %tq
generate after = q >= tq(2007q1)
generate y1 = .0012*(_n - 16) - .0035*after*(_n - 16) + rnormal(0, .0009)
generate y2 = .0002*(_n - 16) + .0022*after*(_n - 16) + rnormal(0, .0006)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local base   = tq(2006q4)                    // last quarter before the event; set to zero
local title1 "First outcome"
local title2 "Second outcome"
local ytitle `" "Difference in the outcome" "(relative to 2006:IV)" "'
* ticks of the y-axis and what is written there, for each panel
local ylab1  `" -.02 "-0.02" -.015 "-0.015" -.01 "-0.01" -.005 "-0.005" 0 "0" "'
local ylab2  `" -.005 "-0.005" 0 "0" .005 "0.005" .01 "0.01" "'
local xstep  4                               // a date every so many quarters, from the first one on
local xtitle "Date"
local dots   "44 92 172"
local fit    "220 36 44"
local grid   "199 200 202"

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
*    Both lines run to the event line, half a quarter after the base.
* ---------------------------------------------------------------------
local event = `base' + .5
quietly summarize q
local first = r(min)
local last  = r(max)
local xl ""
forvalues k = `first'(`xstep')`last' {
    local xl `"`xl' `k' "`=yofd(dofq(`k'))':`=word("I II III IV", quarter(dofq(`k')))'""'
}
forvalues p = 1/2 {
    quietly summarize y`p' if q == `base'
    quietly replace   y`p' = y`p' - r(mean)
    twoway (lfit y`p' q if q <= `base', range(`first' `event') lcolor("`fit'") lwidth(thick)) ///
           (lfit y`p' q if q >  `base', range(`event' `last') lcolor("`fit'") lwidth(thick)) ///
           (scatter y`p' q, mcolor("`dots'") msymbol(O) msize(medlarge)),                    ///
        xline(`event', lcolor(black) lpattern(dash) lwidth(medthick))                        ///
        xlabel(`xl', labsize(small)) ylabel(`ylab`p'', angle(0) grid gmin gmax glcolor("`grid'") glwidth(medium))           ///
        xtitle("`xtitle'") ytitle(`ytitle') legend(off)                                      ///
        title("`title`p''", size(medlarge) color(black) position(11) span)                   ///
        graphregion(color(white)) plotregion(lstyle(none)) name(panel`p', replace) nodraw
}
graph combine panel1 panel2, cols(2) xsize(6.5) ysize(3.1) graphregion(color(white)) iscale(1.3) ///
    note("Made-up data. Design after Hagedorn, Manovskii, and Mitman (2025), Figure 1.", size(small) color(gs8))
graph export "2025-05.png", width(1300) replace
graph export "2025-05.pdf", replace
