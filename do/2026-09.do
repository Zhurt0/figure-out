* =====================================================================
* 2026-09  Effects by quartile in two panels, dots joined by a line
* =====================================================================
* Design after Figure 9 of:
*   Hankins, Kristine W., Morteza Momeni, and David Sovich. 2026. "Consumer
*   Credit and the Incidence of Tariffs: Evidence from the Auto Industry."
*   American Economic Review 116 (2): 627–673.
*   https://doi.org/10.1257/aer.20230432
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202609

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per panel and quartile, with these variables:
*      panel   1 or 2;  q  quartile, 1 to 4
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 8
generate panel = ceil(_n/4)
generate q     = 1 + mod(_n - 1, 4)
generate b     = cond(panel == 1, .12*q - .05, .30 - .10*(q - 2.5)^2) + rnormal(0, .03)
generate se    = runiform(.06, .13)
generate lo    = b - 1.96*se
generate hi    = b + 1.96*se

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local panel1 "By the first trait"
local panel2 "By the second trait"
local ink    "35 31 32"                      // one colour for all marks
* ticks: each value with its text
local xlabels `"1 "Q1-low" 2 "Q2" 3 "Q3" 4 "Q4-high""'
local ylabels `"-.4 "-0.4" -.2 "-0.2" 0 "0" .2 "0.2" .4 "0.4" .6 "0.6" .8 "0.8""'
local xrange  ".8 4.2"                       // ends of the x-axis

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
label define panel 1 "`panel1'" 2 "`panel2'", replace
label values panel panel
twoway (rcap lo hi q, lcolor("`ink'") lwidth(medthick) msize(medlarge))                                ///
       (connected b q, msymbol(O) msize(large) color("`ink'") lwidth(medthick)),                       ///
    by(panel, rows(1) iscale(*1.3) iyaxes ixaxes legend(off) imargin(medium) graphregion(color(white)) ///
        note("Made-up data. Design after Hankins, Momeni, and Sovich (2026), Figure 9.",               ///
            size(medsmall) color(gs8)))                                                                ///
    subtitle(, nobox position(11) justification(left) size(large) margin(b=4))                         ///
    yline(0, lcolor("`ink'") lwidth(medthick) lpattern(solid))                                         ///
    ylabel(`ylabels', angle(0)                                                                         ///
        labsize(medlarge) grid gmin gmax glcolor("199 200 202") glpattern(solid) glwidth(medthick))    ///
    xlabel(`xlabels', labsize(medlarge))                                                               ///
    xscale(range(`xrange') lwidth(medthick)) yscale(lwidth(medthick))                                  ///
    xtitle("") ytitle("") plotregion(lstyle(none)) xsize(8) ysize(3)
graph export "2026-09.png", width(1300) replace
graph export "2026-09.pdf", replace
