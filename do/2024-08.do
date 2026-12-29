* =====================================================================
* 2024-08  Effects by year: dashed lines with text for start and stop
* =====================================================================
* Design after Figure 1 of:
*   Premand, Patrick, and Dominic Rohner. 2024. "Cash and Conflict:
*   Large-Scale Experimental Evidence from Niger." American Economic Review:
*   Insights 6 (1): 137–153.
*   https://doi.org/10.1257/aeri.20230069
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202408

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per panel and year, with these variables:
*      p       panel, 1 or 2 (two ways to define the comparison)
*      t       year since the start, 1 to 4
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 8
generate p  = ceil(_n/4)
generate t  = mod(_n - 1, 4) + 1
generate b  = .0025*(t - 1) + rnormal(0, .0003) if p == 1
replace  b  = .012*(t - 2)  + rnormal(0, .001)  if p == 2
generate se = cond(p == 1, .002, .006)
generate lo = b - 1.96*se
generate hi = b + 1.96*se

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local title1 "First comparison"
local title2 "Second comparison"
local ytitle "Effect on the outcome"
local xtitle "Years since the programme began"
local start  `" "Programme" "starts" "'      // text at the first dashed line
local stop   `" "Programme" "stops" "'       // text at the second dashed line
local xstart .6                              // where the first dashed line stands, on the x-axis
local xstop  2.5                             // and the second
local xlabels `" 1 "First year" 2 "Second year" 3 "Third year" 4 "Fourth year" "'   // names of the periods
local labs1  `" -.005 0 "0" .005(.005).015 "' // ticks of the y-axis in panel 1, zero written as 0
local labs2  `" -.02 0 "0" .02(.02).06 "'    // and in panel 2
local yformat "%5.3f"                        // three decimals on the y-axis
local ytext1 .0145                           // height of the texts in panel 1
local ytext2 .055                            // and in panel 2
local dot    "220 36 44"
local bar    "4 132 68"
quietly summarize t                          // the x-axis follows from the data:
local xrange "`=r(min) - .6' `=r(max) + .6'" // all periods and some room at both ends

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
forvalues k = 1/2 {
    twoway (rcap lo hi t if p == `k', lcolor("`bar'") lwidth(medthick) msize(large))            ///
           (scatter b t if p == `k', msymbol(O) msize(large) mcolor("`dot'")),                 ///
        yline(0, lcolor(black) lwidth(medthick))                                                ///
        xline(`xstart' `xstop', lcolor(black) lpattern(dash) lwidth(medthick)) legend(off)      ///
        text(`ytext`k'' `=`xstart' + .04' `start', placement(se) justification(left) size(medium)) ///
        text(`ytext`k'' `=`xstop' + .04' `stop', placement(se) justification(left) size(medium))   ///
        ylabel(`labs`k'', angle(0) format(`yformat') labsize(medium) nogrid) xscale(range(`xrange')) ///
        xlabel(`xlabels', labsize(medium))                                                      ///
        xtitle("`xtitle'", size(medlarge) margin(t=2)) ytitle("`ytitle'", size(medlarge))             ///
        title("`title`k''", size(large) color(black))                                           ///
        graphregion(color(white)) plotregion(lstyle(none)) name(p`k', replace) nodraw
}
graph combine p1 p2, cols(1) xsize(5) ysize(6.4) graphregion(color(white)) imargin(small)       ///
    note("Made-up data. Design after Premand and Rohner (2024), Figure 1.", size(vsmall) color(gs8))
graph export "2024-08.png", width(1300) replace
graph export "2024-08.pdf", replace
