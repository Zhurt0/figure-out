* =====================================================================
* 2021-04  Actual series and one with a part held fixed, arrows split the rise
* =====================================================================
* Design after Figure 3 of:
*   Kopczuk, Wojciech, and Eric Zwick. 2020. "Business Incomes at the Top."
*   Journal of Economic Perspectives 34 (4): 27–51.
*   https://doi.org/10.1257/jep.34.4.27
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202104

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per year, with these variables:
*      year   the year
*      part   the part of the share that is to be held fixed
*      rest   all other parts; part + rest is the actual share
*    Replace this block with:  use "your_series.dta", clear
* ---------------------------------------------------------------------
set obs 71
generate year = 1950 + _n - 1
generate part = 4 + .05*(year - 1950) + .5*sin(year/3) + rnormal(0, .2)
replace  part = part + .17*(year - 1985) if year > 1985
generate rest = 17 + 2*sin((year - 1950)/6) + rnormal(0, .5)
replace  rest = rest + .13*(year - 1985) if year > 1985

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local base   1985                            // year in which the part is held
local ytitle "Share of the total (%)"
local name1  "Actual"
local name2  "Part A fixed at its `base' level"
local col1   "20 76 108"
local col2   "236 36 36"
local grid   "199 200 202"

* ---------------------------------------------------------------------
* 3. DRAW. The arrows and their numbers are worked out from the data.
* ---------------------------------------------------------------------
quietly summarize part if year == `base'
generate actual = part + rest
generate fixed  = r(mean) + rest
quietly summarize year
local last = r(max)
local side = `last' + 2                      // where the arrows at the right stand
foreach y in base last {
    foreach v in actual fixed {
        quietly summarize `v' if year == ``y''
        local `v'_`y' = r(mean)
    }
}
local rise = string(`actual_last' - `actual_base', "%3.1f")
local viaa = string(`actual_last' - `fixed_last',  "%3.1f")
local viab = string(`fixed_last'  - `actual_base', "%3.1f")
local mid  = (`actual_base' + `actual_last')/2
local arrow msize(medlarge) barbsize(medlarge) lwidth(medthick)
twoway (connected fixed year, lcolor("`col2'") lwidth(medthick) msymbol(S) msize(medsmall)   ///
           mfcolor(white) mlcolor("`col2'") mlwidth(medthick))                               ///
       (connected actual year, lcolor("`col1'") mcolor("`col1'") lwidth(medthick) msymbol(O) msize(medsmall)) ///
       (pcarrowi `=`actual_base' + .5' `base' `actual_last' `base', color("`col1'") `arrow') ///
       (pcarrowi `actual_base' `side' `fixed_last' `side', color("`col2'") `arrow')          ///
       (pcarrowi `fixed_last' `side' `actual_last' `side', color(black) `arrow'),            ///
    text(`mid' `=`base' - 1' "`rise' p.p." "increase" "since `base'", placement(w)           ///
        justification(right) size(medsmall) box fcolor(white) lcolor(white) margin(small))      ///
    text(`=(`fixed_last' + `actual_last')/2' `=`side' + 1' "`viaa' p.p. increase" "via part A", ///
        placement(e) justification(left) size(medsmall))                                     ///
    text(`=(`actual_base' + `fixed_last')/2' `=`side' + 1' "`viab' p.p. increase" "via all other parts", ///
        placement(e) justification(left) size(medsmall))                                     ///
    xlabel(1950(10)2020) ylabel(10(5)40, angle(0) grid gmin gmax glcolor("`grid'") glwidth(medium))         ///
    xtitle("") ytitle("`ytitle'")                                                            ///
    legend(order(2 "`name1'" 1 "`name2'") cols(1) symxsize(16) size(medsmall) region(lcolor(black))) ///
    note("Made-up data. Design after Kopczuk and Zwick (2020), Figure 3.", size(vsmall) color(gs8)) ///
    graphregion(color(white) margin(r=34)) plotregion(lstyle(none) margin(r=0)) xsize(6.5) ysize(3.9) scale(1.1)
graph export "2021-04.png", width(1300) replace
graph export "2021-04.pdf", replace
