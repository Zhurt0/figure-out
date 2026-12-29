* =====================================================================
* 2022-07  Binned scatter after controls, one straight line
* =====================================================================
* Design after the right panel of Figure 5 of:
*   Williams, Jhacova. 2022. "Historical Lynchings and the Contemporary Voting
*   Behavior of Blacks." American Economic Journal: Applied Economics 14 (3):
*   224–253.
*   https://doi.org/10.1257/app.20190549
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202207

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per place, with these variables:
*      x       the rate of interest;  y  the outcome in percent
*      z1, z2  control variables
*    Replace this block with:  use "your_data.dta", clear
* ---------------------------------------------------------------------
set obs 400
generate z1 = rnormal()
generate z2 = rnormal()
generate x  = 6 + 1.5*z1 + rgamma(1.2, 2) + cond(_n <= 20, 14, 0)    // 20 places far out
generate y  = 40 + .45*x + 2*z1 - 1.5*z2 + rnormal(0, 9)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local title    "With controls"
local xtitle   "Rate (per 1,000)"
local ytitle   "Outcome (percent)"
local controls "z1 z2"
local xlabels  "0(5)25"                      // labels of the x-axis: first(step)last
local ylabels  "36(4)52"                     // labels of the y-axis
local bins     20                            // number of bins of equal size
local dot      "0 79 120"                    // colour of the binned means
local fit      "160 31 65"                   // colour of the line

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
* Take the controls out of x and y, and add the means back
foreach v in x y {
    quietly summarize `v'
    local mean = r(mean)
    quietly regress `v' `controls'
    predict r`v', residuals
    replace r`v' = r`v' + `mean'
}
quietly regress ry rx                        // the line is fitted to all rows, not to the bins
local a = _b[_cons]
local b = _b[rx]
xtile bin = rx, nquantiles(`bins')
collapse (mean) rx ry, by(bin)
generate fit = `a' + `b'*rx
twoway (scatter ry rx, msymbol(O) msize(large) mcolor("`dot'"))                                                 ///
       (line fit rx, sort lcolor("`fit'") lwidth(medthick)),                                                    ///
    title("`title'", size(medlarge) color(black)) legend(off) yscale(lwidth(medthick)) xscale(lwidth(medthick)) ///
    ylabel(`ylabels', angle(0) labsize(medium)                                                                  ///
        grid gmin gmax glcolor("199 200 202") glpattern(solid) glwidth(medthick))                               ///
    xlabel(`xlabels', labsize(medium)) xtitle("`xtitle'", size(medlarge)) ytitle("`ytitle'", size(medlarge))    ///
    note("Made-up data. Design after Williams (2022), right panel of Figure 5.", size(vsmall) color(gs8))       ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(4) ysize(5.4)
graph export "2022-07.png", width(1300) replace
graph export "2022-07.pdf", replace
