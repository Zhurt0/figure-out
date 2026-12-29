* =====================================================================
* 2026-10  Event study: one panel for all, two panels that split it
* =====================================================================
* Design after Figure 2 of:
*   Baker, Michael, Yosh Halberstam, Kory Kroft, Alexandre Mas, and Derek
*   Messacar. 2026. "The Impact of Unions on the Wage Distribution: Evidence
*   from Higher Education." American Economic Review: Insights 8 (2): 196–213.
*   https://doi.org/10.1257/aeri.20240722
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202610

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per series and period, with these variables:
*      s       series: 1 the average; 2, 3 the split by period;
*              4 to 8 the split into five groups
*      t       period relative to the event (last period before it: 0)
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 80
generate s  = ceil(_n/10)
generate t  = mod(_n - 1, 10) - 3
generate b  = rnormal(0, .003)
generate up = cond(t > 0, 1 - exp(-t/2), 0)
replace  b  = b - .04*up  if s == 1
replace  b  = b - .01*up  if s == 2
replace  b  = b + .06*up  if s == 3
replace  b  = b + (s - 5.5)*.035*up if s >= 4
generate se = .004 + .0012*abs(t)
generate lo = b - 1.96*se
generate hi = b + 1.96*se

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Year relative to the event"
local ytitle "Outcome (log)"
local titleA "All"
local titleB "By period"
local titleC "By group"
local names  `" "All" "Early" "Late" "Group 1" "Group 2" "Group 3" "Group 4" "Group 5" "'
* colour of the dots, colour of the intervals, marker; one entry per series
local navy "44 76 148"
local red  "188 44 44"
local dots `" "`navy'" "`navy'" "`red'" "`navy'" "`red'" "60 132 60" "228 116 36" "20 132 116" "'
local bars `" "124 148 196" "124 148 196" "228 148 140" "124 148 196" "228 148 140" "'
local bars `" `bars' "160 192 164" "232 176 120" "156 196 196" "'
local mark "O O Oh O Oh S Sh X"
local event .5                               // dashed line: between the last period before and the first after
local xlabels "-4(1)6"                       // ticks of the x-axis: first(step)last
local xrange  "-4.2 6.5"                     // ends of the x-axis
* ticks, and lowest and highest value, of the y-axis in each panel
local ylabelsA `"-.1 -.05 0 "0" .05 .1"'
local yrangeA  "-.105 .105"
local ylabelsB `"-.05 0 "0" .05 .1"'
local yrangeB  "-.055 .125"
local ylabelsC `"-.1 0 "0" .1 .2 .3"'
local yrangeC  "-.105 .34"
local yformat "%4.2f"                        // digits of the y-axis labels
local stepB .2                               // distance between the series within a period
local stepC .17
local keypos 11                              // place of the legend in the plot, as on a clock

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
local common xline(`event', lcolor(black) lpattern(dash) lwidth(medthick)) yline(0, lcolor(black))  ///
    xlabel(`xlabels', labsize(medlarge)) xscale(range(`xrange')) xtitle("`xtitle'", size(large))    ///
    ytitle("`ytitle'", size(large)) graphregion(color(white)) plotregion(lstyle(none) margin(zero)) ///
    nodraw
local grid angle(0) format(`yformat') labsize(medlarge) grid glcolor("196 200 200") glpattern(solid)
local box  cols(1) ring(0) position(`keypos') size(medium) rowgap(.4) symxsize(3) region(fcolor(white) lcolor(black))

generate x = t
foreach panel in "A 1 1 0 medium" "B 2 3 `stepB' medium" "C 4 8 `stepC' medsmall" {
    tokenize `panel'                          // panel, first and last series, distance, dot size
    local plots ""
    local keys  ""
    forvalues s = `2'/`3' {
        replace x = t + (`s' - (`2' + `3')/2)*`4' if s == `s'
        local d : word `s' of `dots'
        local c : word `s' of `bars'
        local m : word `s' of `mark'
        local n : word `s' of `names'
        local plots `"`plots' (rcap lo hi x if s == `s', lcolor("`c'") lwidth(medthick) msize(small))"'
        local plots `"`plots' (scatter b x if s == `s', msymbol(`m') msize(`5') mcolor("`d'") mlwidth(medthick))"'
        local keys  `"`keys' `=2*(`s' - `2' + 1)' "`n'""'
    }
    local plots_`1' `"`plots'"'
    local keys_`1'  `"`keys'"'
}
twoway `plots_A', `common' ylabel(`ylabelsA', `grid') yscale(range(`yrangeA'))                      ///
    title("`titleA'", size(vlarge) color(black) position(11) span margin(b=2)) legend(off) name(A, replace)
twoway `plots_B', `common' ylabel(`ylabelsB', `grid') yscale(range(`yrangeB'))                      ///
    title("`titleB'", size(vlarge) color(black) position(11) span margin(b=2))                      ///
    legend(order(`keys_B') `box') name(B, replace)
twoway `plots_C', `common' ylabel(`ylabelsC', `grid') yscale(range(`yrangeC'))                      ///
    title("`titleC'", size(vlarge) color(black) position(11) span margin(b=2))                      ///
    legend(order(`keys_C') `box') name(C, replace)
* Empty graphs left and right of the first panel put it in the middle.
twoway scatteri 0 0, msymbol(none) xscale(off) yscale(off) ylabel(, nogrid) fxsize(25)              ///
    graphregion(color(white)) plotregion(lstyle(none)) name(gap, replace) nodraw
local inner graphregion(color(white) margin(zero)) imargin(small) nodraw
graph combine gap A gap, cols(3) iscale(.75) `inner' name(top, replace)
graph combine B C, cols(2) iscale(.75) `inner' name(bottom, replace)
graph combine top bottom, cols(1) iscale(1) graphregion(color(white)) xsize(6.8) ysize(5.2)         ///
    note("Made-up data. Design after Baker et al. (2026), Figure 2.", size(vsmall) color(gs8))
graph export "2026-10.png", width(1300) replace
graph export "2026-10.pdf", replace
