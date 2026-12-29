* =====================================================================
* 2025-08  Effects by age: four panels on one scale, grey bands
* =====================================================================
* Design after Figure 1 of:
*   Renée, Laetitia. 2025. "The Long-Term Effects of Career Guidance in High
*   School and Student Financial Aid: Evidence from a Randomized Experiment."
*   American Economic Journal: Applied Economics 17 (2): 165–183.
*   https://doi.org/10.1257/app.20230342
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202508

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per panel and age, with these variables:
*      p       panel, 1 to 4 (one programme and sample each)
*      age     age at which the effect is measured
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 48
generate p   = ceil(_n/12)
generate age = mod(_n - 1, 12) + 18
generate b   = rnormal(0, 250)
replace  b   = b + 1500 - 250*(age - 18)  if p == 1
replace  b   = b + 1800                   if p == 2
replace  b   = b - 1500*(age >= 24)       if p == 4
generate se  = 300 + 80*(age - 18)
generate lo  = b - 1.96*se
generate hi  = b + 1.96*se

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local ytitle "Effect on the outcome"
local xtitle "Age"
local title1 "Programme 1"
local title2 "Programme 2"
local title3 "Programmes 1 and 2"
local title4 "Programme 1"
local sub1   "Sample: group A"
local sub2   "Sample: group A"
local sub3   "Sample: group A"
local sub4   "Sample: group B"
local band   "220 220 220"
local ylabs  "-4000(2000)6000"               // the same scale in every panel
local yrange "-4500 6500"                    // lowest and highest value of the y-axis
local yformat "%6.0fc"                       // digits of the y-axis labels
quietly summarize age
local xlabels "`r(min)'(1)`r(max)'"          // ticks of the x-axis: first(step)last
local xrange  "`=r(min) - .5' `=r(max) + .5'"  // ends of the x-axis and of the zero line

* ---------------------------------------------------------------------
* 3. DRAW. The zero line comes after the band, so that it stays visible.
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
forvalues k = 1/4 {
    twoway (rarea lo hi age if p == `k', color("`band'") lwidth(none))                          ///
           (function y = 0, range(`xrange') lcolor(black) lwidth(medium))                       ///
           (connected b age if p == `k', msymbol(O) msize(medium) mcolor(black)               ///
               lcolor(black) lwidth(medthick)),                                                 ///
        ylabel(`ylabs', angle(0) format(`yformat') labsize(medium) nogrid)                      ///
        yscale(range(`yrange')) xlabel(`xlabels', labsize(medium)) xscale(range(`xrange'))      ///
        xtitle("`xtitle'", size(medlarge)) ytitle("`ytitle'", size(medlarge)) legend(off)             ///
        title("`title`k''", size(medlarge) color(black) position(11) span)                     ///
        subtitle("`sub`k''", size(medium) color(black) position(11) span margin(b=3))                ///
        graphregion(color(white)) plotregion(lstyle(none) margin(zero)) name(p`k', replace) nodraw
}
graph combine p1 p2 p3 p4, cols(2) iscale(.62) imargin(tiny) xsize(6) ysize(6.5) graphregion(color(white)) ///
    note("Made-up data. Design after Renée (2025), Figure 1.", size(vsmall) color(gs8))
graph export "2025-08.png", width(1300) replace
graph export "2025-08.pdf", replace
