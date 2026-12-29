* =====================================================================
* 2026-06  Monthly change since the start, two groups and three states, no event line
* =====================================================================
* Design after Figure 1 of:
*   Bloom, Nicholas, Gordon B. Dahl, and Dan-Olof Rooth. 2026. "Work from Home
*   and Disability Employment." American Economic Review: Insights 8 (2):
*   179–195.
*   https://doi.org/10.1257/aeri.20240538
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202606

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per month, with these variables:
*      m            month (Stata monthly date)
*      y1, y2       percent change since the start, one per group
*      s1, s2, s3   change in percentage points of three shares that
*                   sum to one, so the three changes sum to zero
*    Replace this block with:  use "your_months.dta", clear
* ---------------------------------------------------------------------
set obs 78
generate m = tm(2006m1) + _n - 1
format   m %tm
generate k  = m - tm(2008m9)                 // months since the shock
generate y1 = rnormal(0, .9)  - (k >= 0)*(7 + 5*exp(-k/3))
generate y2 = rnormal(0, .4)  - (k >= 0)*11*exp(-k/7) + .03*_n
generate s2 = .4*y1 + rnormal(0, .1)
generate s3 = rnormal(0, .3) + (k >= 0)*(3.5*exp(-k/8))
generate s1 = -s2 - s3
foreach v in y1 y2 s1 s2 s3 {
    replace `v' = `v' - `v'[1] if _n > 1
    replace `v' = 0 if _n == 1
}

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local groups `" 1 "First group" 2 "Second group" "'
local states `" 1 "First state" 2 "Second state" 3 "Third state" "'
local ytitle1 "Percent change"
local ytitle2 "Percentage point change"
local black  "35 31 32"
local red    "220 36 44"
local green  "84 140 68"
local grid   "199 200 202"
quietly summarize m
* years with a label: first(step)last
local years "`=year(dofm(r(min)))'(2)`=year(dofm(r(max)))'"
local ylabels1 "-20(10)20"                   // ticks of the y-axis, left panel: first(step)last
local ylabels2 "-10(5)10"                    // the same, right panel
local keypos 11                              // place of the legend in the plot, as on a clock

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
local xl ""
forvalues y = `years' {
    local xl `"`xl' `=ym(`y', 1)' "`y':1""'
}
local look    xlabel(`xl') xtitle("")                                                        ///
              graphregion(color(white)) plotregion(lstyle(none)) nodraw
local ylook   angle(0) grid gmin gmax glcolor("`grid'") glwidth(medium)
local key     cols(1) ring(0) position(`keypos') symxsize(9) size(medium) region(lcolor(black) fcolor(white)) bmargin(medium)
twoway (line y1 m, lcolor("`black'") lwidth(thick))                                          ///
       (line y2 m, lcolor("`red'") lwidth(thick) lpattern(dash)),                            ///
    `look' ylabel(`ylabels1', `ylook') ytitle("`ytitle1'")                                   ///
    legend(order(`groups') `key') name(left, replace)
twoway (line s1 m, lcolor("`red'") lwidth(thick) lpattern(dash))                             ///
       (line s2 m, lcolor("`black'") lwidth(thick))                                          ///
       (line s3 m, lcolor("`green'") lwidth(thick) lpattern(shortdash)),                     ///
    `look' ylabel(`ylabels2', `ylook') ytitle("`ytitle2'")                                   ///
    legend(order(`states') `key') name(right, replace)
graph combine left right, cols(2) xsize(6.5) ysize(4.5) graphregion(color(white)) iscale(.8) ///
    note("Made-up data. Design after Bloom, Dahl, and Rooth (2026), Figure 1.", size(vsmall) color(gs8))
graph export "2026-06.png", width(1300) replace
graph export "2026-06.pdf", replace
