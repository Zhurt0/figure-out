* =====================================================================
* 2025-07  Regression discontinuity: few binned means and a curve on each side
* =====================================================================
* Design after Panel A of Figure 5 of:
*   Di Tella, Rafael, Randy Kotti, Caroline Le Pennec, and Vincent Pons. 2025.
*   "Keep Your Enemies Closer: Strategic Platform Adjustments during US and
*   French Elections." American Economic Review 115 (8): 2488–2528.
*   https://doi.org/10.1257/aer.20231045
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202507

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per unit, with these variables:
*      x   distance to the cutoff at 0, in standard deviations
*      y   outcome
* ---------------------------------------------------------------------
set obs 1600
generate x = rnormal(-.05, .6)
keep if abs(x) <= 1
generate y = cond(x < 0, .22 + .12*x + .1*x^2, -.12 + .45*x - .22*x^2) + rnormal(0, .55)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle   "Distance to the cutoff (SD)"
local ytitle   `""Change in the outcome" "of the unit""'
local title    "All units"
local binsleft  8                            // bins hold equally many units
local binsright 6
local dots     "4 108 188"
local ink      "36 28 36"
local bandwidth 1                            // units farther from the cutoff are left out
* ticks: each value with its text, or simply first(step)last
local xlabels `"-1 "-1" -.5 "-0.5" 0 "0" .5 "0.5" 1 "1""'
local ylabels `"-.5 "-0.5" -.25 "-0.25" 0 "0" .25 "0.25" .5 "0.5""'
local xrange  "-1.1 1.1"                     // ends of the x-axis, a little wider than the bandwidth
local yrange "-.55 .55"                      // lowest and highest value of the y-axis

* ---------------------------------------------------------------------
* 3. DRAW. The curves are fitted to the units, not to the binned means.
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
keep if abs(x) <= `bandwidth'
xtile bin  = x if x < 0, nquantiles(`binsleft')
xtile binr = x if x >= 0, nquantiles(`binsright')
replace bin = 100 + binr if x >= 0
egen bx  = mean(x), by(bin)
egen by  = mean(y), by(bin)
egen one = tag(bin)
twoway (qfit y x if x < 0, range(-`bandwidth' 0) lcolor("`ink'") lwidth(medthick))            ///
       (qfit y x if x >= 0, range(0 `bandwidth') lcolor("`ink'") lwidth(medthick))            ///
       (scatter by bx if one, msymbol(O) msize(large) mcolor("`dots'")),                      ///
    xline(0, lcolor("`ink'") lwidth(medthick)) legend(off)                                    ///
    ylabel(`ylabels', angle(0) nogrid labsize(medium))                                        ///
    yscale(range(`yrange')) xscale(range(`xrange'))                                           ///
    xlabel(`xlabels', labsize(medium))                                                        ///
    xtitle("`xtitle'", size(medlarge) margin(t=2)) ytitle(`ytitle', size(medlarge) margin(r=2)) ///
    title("`title'", size(medlarge) color(black) position(11) span)                           ///
    note("Made-up data. Design after Di Tella et al. (2025), Panel A of Figure 5.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none) margin(zero)) xsize(6.5) ysize(4.1)
graph export "2025-07.png", width(1300) replace
graph export "2025-07.pdf", replace
