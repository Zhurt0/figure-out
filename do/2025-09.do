* =====================================================================
* 2025-09  Monthly line in a pale band, with grey blocks for marked periods
* =====================================================================
* Design after Figure 3 of:
*   Berndt, Antje, Darrell Duffie, and Yichao Zhu. 2025. "The Decline of Too
*   Big to Fail." American Economic Review 115 (3): 945–974.
*   https://doi.org/10.1257/aer.20220846
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202509

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per month, with these variables:
*      month    Stata monthly date
*      b        estimate, in percent
*      lo, hi   ends of the band
*    Replace this block with:  use "your_series.dta", clear
* ---------------------------------------------------------------------
set obs 241
generate month = tm(2003m1) + _n - 1
format month %tm
generate e  = rnormal(0, .55) in 1
replace  e  = .88*e[_n-1] + rnormal(0, .55) in 2/L
generate b  = 14 - 3*sin(_n/38) - .012*_n + e
generate up = 1 in 1
replace  up = .9*up[_n-1] + .1 + .22*rnormal() in 2/L
generate lo = b - (1.2 + .5*abs(up))
generate hi = b + (1.3 + 1.1*abs(up))

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local ytitle "Estimated probability (percent)"
local bottom 0                                // lower end of the y-axis
local top    30                               // upper end of the y-axis
local ystep  5                                // distance between its ticks
quietly summarize month
local first = year(dofm(r(min)))              // first and last year of the x-axis
local last  = year(dofm(r(max)))
local every  2                                // a label every so many years
* first and last month of each grey block
local blocks "2005m4 2006m1  2012m9 2014m2  2020m1 2020m4"
local line   "50 55 145"
local band   "150 212 225%40"
local frame  "58 83 164"

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
local grey
while "`blocks'" != "" {
    gettoken from blocks : blocks
    gettoken to   blocks : blocks
    local blocks = trim("`blocks'")
    local grey `"`grey' (scatteri `top' `=tm(`from')' `top' `=tm(`to')', recast(area) base(`bottom')"'
    local grey `"`grey' fcolor("150 160 155%42") lwidth(none))"'
}
* a tick and a grid line every year, a label every `every' years
local xl
forvalues y = `first'/`last' {
    local lab = cond(mod(`y' - `first', `every') == 0, "`y'", " ")
    local xl `"`xl' `=tm(`y'm1)' "`lab'""'
}
twoway `grey'                                                                                ///
       (rarea lo hi month, fcolor("`band'") lwidth(none))                                    ///
       (line b month, lcolor("`line'") lwidth(medthick)),                                    ///
    xlabel(`xl', grid nogextend glcolor("199 200 202") labsize(medium))                                ///
    ylabel(`bottom'(`ystep')`top', angle(0) grid nogextend glcolor("199 200 202") labsize(medium)) ///
    xtitle("") ytitle("`ytitle'", size(medlarge) margin(r=2)) legend(off)                    ///
    note("Made-up data. Design after Berndt, Duffie, and Zhu (2025), Figure 3.", size(vsmall) color(gs8)) ///
    graphregion(color(white) margin(r=6)) plotregion(margin(l=1.2 r=1.2 t=1.6 b=1.6) lcolor("`frame'") lwidth(vthick)) ///
    xsize(7) ysize(3.6)
graph export "2025-09.png", width(1300) replace
graph export "2025-09.pdf", replace
