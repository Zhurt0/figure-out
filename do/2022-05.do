* =====================================================================
* 2022-05  Treated unit and synthetic comparison, policy steps as vertical text
* =====================================================================
* Design after Figure 5 of:
*   Jardim, Ekaterina, Mark C. Long, Robert Plotnick, Emma van Inwegen, Jacob
*   Vigdor, and Hilary Wething. 2022. "Minimum-Wage Increases and Low-Wage
*   Employment: Evidence from Seattle." American Economic Journal: Economic
*   Policy 14 (2): 263–314.
*   https://doi.org/10.1257/pol.20180578
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202205

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per quarter, with these variables:
*      quarter    Stata quarterly date
*      treated    outcome of the treated unit
*      synth      outcome of its weighted comparison (synthetic control)
*    Both are set to 100 in the last quarter before the first step.
*    Replace the made-up lines with:  use "your_series.dta", clear
* ---------------------------------------------------------------------
local base = tq(2010q4)
set obs 28
generate quarter = tq(2006q3) + _n - 1
format quarter %tq
generate synth   = 95 + 2.2*sin(_n/2.5) + .25*_n + rnormal(0, .3)
generate treated = synth + rnormal(0, .7) + 1.1*max(quarter - `base' - 2, 0)
foreach v in treated synth {
    quietly summarize `v' if quarter == `base'
    replace `v' = 100*`v'/r(mean)
}

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local ytitle1 "Outcome (four-quarter moving average)"
local ytitle2 "(normalized such that 2010:IV = 100)"
local name_t  "Treated unit"
local name_s  "Synthetic treated unit"
* steps of the policy: date and text of each
local step1 = tq(2011q1)
local step2 = tq(2011q4)
local step3 = tq(2012q3)
local text1 `""Policy announced," "but not yet in force""'
local text2 `""First step in force""'
local text3 `""Second step in force""'
local blue  "66 65 154"
local red   "239 59 47"
local foot  71                                // lower end of the texts
local head  124                               // upper end of the red lines

* ---------------------------------------------------------------------
* 3. DRAW
* ---------------------------------------------------------------------
twoway (pci 70 `step1' `head' `step1', lcolor("`red'") lwidth(medthin))                      ///
       (pci 70 `step2' `head' `step2', lcolor("`red'") lwidth(medthick))                     ///
       (pci 70 `step3' `head' `step3', lcolor("`red'") lwidth(medthick))                     ///
       (line synth quarter, lcolor("`blue'") lpattern(dash) lwidth(medthick))                ///
       (line treated quarter, lcolor(black) lwidth(medthick)),                               ///
    text(`foot' `=`step1' + .2' `text1', orientation(vertical) placement(ne) justification(left)) ///
    text(`foot' `=`step2' + .2' `text2', orientation(vertical) placement(ne))                ///
    text(`foot' `=`step3' + .2' `text3', orientation(vertical) placement(ne))                ///
    legend(order(5 "`name_t'" 4 "`name_s'") cols(1) ring(0) position(11) bmargin(l=6 t=6)    ///
        symxsize(14) region(lcolor(black) lwidth(medthick)))                                 ///
    ylabel(80(10)120, angle(0) nogrid labsize(medium)) yscale(range(70 126))                 ///
    xlabel(`=tq(2006q1)' "2006" `=tq(2008q1)' "2008" `=tq(2010q1)' "2010" `=tq(2012q1)' "2012", ///
        labsize(medium)) xscale(range(`=tq(2006q1) - .5' `=tq(2013q4)'))                     ///
    ytitle("`ytitle1'" "`ytitle2'", size(medium) margin(r=1) linegap(1.5)) xtitle("")                                 ///
    note("Made-up data. Design after Jardim et al. (2022), Figure 5.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none) margin(zero)) xsize(6.5) ysize(4.5)
graph export "2022-05.png", width(1300) replace
graph export "2022-05.pdf", replace
