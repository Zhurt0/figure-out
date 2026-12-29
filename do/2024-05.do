* =====================================================================
* 2024-05  Single answers, box and half a density side by side, second scale for the tail
* =====================================================================
* Design after Figure 1 of:
*   Drupp, Moritz A., Frikk Nesje, and Robert C. Schmidt. 2024. "Pricing
*   Carbon: Evidence from Expert Recommendations." American Economic Journal:
*   Economic Policy 16 (4): 68–99.
*   https://doi.org/10.1257/pol.20220571
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202405

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per answer, with these variables:
*      group   1, 2 or 3
*      y       the answer, zero or more
*    Replace this block with:  use "your_answers.dta", clear
* ---------------------------------------------------------------------
set obs 1050
generate group = 1 + mod(_n, 3)
generate y = exp(rnormal(ln(real(word("70 35 110", group))), real(word(".5 .7 .95", group))))
generate u = runiform()
replace  y = min(round(y, cond(u < .4, 50, cond(u < .85, 10, 1))), 1000)   // people give round numbers

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local ytitle "Answer (in dollars)"
local name1  "Question 1"
local name2  "Question 2"
local name3  "Question 3"
local title1 "All questions"
local title2 "Question 3, full scale"
local alone  3                               // the group shown alone in the right panel
local col1   "220 100 44"
local col2   "36 164 108"
local col3   "108 108 180"
local top1   300                             // end of the scale in the left panel
local step1  50                              // and distance between its ticks
local top2   1000                            // the same two for the right panel
local step2  100
local yformat "%9.0fc"                       // no decimals, comma for thousands
local wide1  28                              // width of the densities in the left panel: a larger number is wider
local wide2  85                              // and in the right one
local bw     "9 8 25"                        // bandwidth of the density, one per group

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
*    Around the place of a group (1, 2, 3): dots within .15, the box
*    within .055, the density from .2 to the right.
* ---------------------------------------------------------------------
generate xdot = group + .3*(runiform() - .5)
egen p25  = pctile(y), p(25) by(group)
egen p50  = pctile(y), p(50) by(group)
egen p75  = pctile(y), p(75) by(group)
egen mean = mean(y), by(group)
egen tag  = tag(group)
generate at = group if tag                    // one box and one mean per group
generate left  = group - .055
generate right = group + .055
if _N < 301 quietly set obs 301              // the density is drawn through 301 points
forvalues p = 1/2 {
    local t = `top`p''
    local groups = cond(`p' == 1, "1 2 3", "`alone'")
    local layers ""
    local xl ""
    generate grid`p' = `t'*(_n - 1)/300 in 1/301
    foreach g of local groups {
        local s = `g' + .2                   // where the density begins
        kdensity y if group == `g', at(grid`p') bwidth(`=word("`bw'", `g')') generate(d`p'`g') kernel(gaussian) nograph
        generate from`p'`g' = `s'
        generate to`p'`g'   = `s' + d`p'`g'*`wide`p''
        local c "`col`g''"
        local layers `"`layers' (scatter y xdot if group == `g' & y <= `t', msize(vsmall) mcolor("`c'") mlwidth(none))"'
        local layers `"`layers' (rbar p25 p75 at if at == `g', barwidth(.11) fcolor("`c'%60") lcolor(black) lwidth(medium))"'
        local layers `"`layers' (pcspike p50 left p50 right if at == `g', lcolor(black) lwidth(medthick))"'
        local layers `"`layers' (scatter mean at if at == `g', msymbol(X) msize(huge) mlwidth(medthick) mcolor(black))"'
        local layers `"`layers' (rarea from`p'`g' to`p'`g' grid`p', horizontal color("`c'") fintensity(100))"'
        local layers `"`layers' (line grid`p' to`p'`g', lcolor(black)) (pci 0 `s' `t' `s', lcolor(black))"'
        local xl `"`xl' `g' "`name`g''""'
    }
    twoway `layers', legend(off) xlabel(`xl', labsize(medsmall)) xtitle("")                   ///
        xscale(range(`=cond(`p' == 1, 1, `alone') - .2' `=cond(`p' == 1, 3, `alone') + .6')) ///
        ylabel(0(`step`p'')`t', format(`yformat') angle(0) nogrid labsize(medsmall))        ///
        yscale(range(0 `=1.02*`t'')) ytitle("`=cond(`p' == 1, "`ytitle'", "")'", size(medlarge)) ///
        title("`title`p''", size(medium) color(black) position(11) span)                      ///
        fxsize(`=cond(`p' == 1, 100, 40)') graphregion(color(white))                          ///
        plotregion(lstyle(none) margin(l=0 r=0 t=0 b=2))                                      ///
        name(panel`p', replace) nodraw
}
graph combine panel1 panel2, rows(1) imargin(small) graphregion(color(white)) xsize(6.5) ysize(5.2) ///
    note("Made-up data. Design after Drupp, Nesje, and Schmidt (2024), Figure 1.", size(vsmall) color(gs8))
graph export "2024-05.png", width(1300) replace
graph export "2024-05.pdf", replace
