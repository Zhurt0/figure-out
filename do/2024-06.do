* =====================================================================
* 2024-06  Paths around an event: all units grey, average black, one unit red
* =====================================================================
* Design after Figure 11 of:
*   Ellison, Martin, Sang Seok Lee, and Kevin Hjortshøj O’Rourke. 2024. "The
*   Ends of 27 Big Depressions." American Economic Review 114 (1): 134–168.
*   https://doi.org/10.1257/aer.20221479
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202406

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per unit and month, with these variables:
*      id      unit (country, firm, ...)
*      t       month relative to the unit's own event
*      y1, y2  the two outcomes, index with 100 at the event
*    Replace this block with:  use "your_panel.dta", clear
* ---------------------------------------------------------------------
set obs 12
generate id = _n
generate s1 = rnormal(0, .8)
generate s2 = rnormal(0, 1.2)
expand 19
bysort id: generate t = _n - 7
foreach k in 1 2 {
    bysort id (t): generate walk = sum(rnormal(0, 1.2) + s`k'*(t > 0))
    bysort id (t): generate y`k' = 100 + walk - walk[7]
    drop walk
}

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local marked 4                               // id of the unit drawn in red
local title1 "First outcome"
local title2 "Second outcome"
local xtitle "Month from the event"
local others "172 172 172"
local red    "220 36 44"
local xlabels "-5(5)10"                      // ticks of the x-axis: first(step)last

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
*    connect(L) breaks the line where the next unit starts.
* ---------------------------------------------------------------------
sort id t
forvalues k = 1/2 {
    egen mean`k' = mean(y`k'), by(t)
    twoway (line y`k' t, connect(L) lcolor("`others'") lwidth(medium))                          ///
           (line mean`k' t if id == `marked', lcolor(black) lwidth(thick))                      ///
           (line y`k' t if id == `marked', lcolor("`red'") lwidth(thick)),                      ///
        xline(0, lcolor("100 100 100") lwidth(medthick)) legend(off)                            ///
        ylabel(, angle(0) labsize(large) nogrid) xlabel(`xlabels', labsize(large))               ///
        xtitle("`xtitle'", size(vlarge)) ytitle("")                                             ///
        title("`title`k''", size(vlarge) color(black))                                          ///
        graphregion(color(white)) plotregion(lstyle(none) margin(zero)) name(p`k', replace) nodraw
}
graph combine p1 p2, cols(2) xsize(7.6) ysize(3.6) graphregion(color(white))                    ///
    note("Made-up data. Grey: every unit. Black: their average. Red: one unit."                 ///
        "Design after Ellison, Lee, and O’Rourke (2024), Figure 11.", size(small) color(gs8))
graph export "2024-06.png", width(1300) replace
graph export "2024-06.pdf", replace
