* =====================================================================
* 2026-02  Two panels of hanging bars with the test printed under them
* =====================================================================
* Design after Figure 2 of:
*   Jensen, Mathias Fjællegaard, and Ning Zhang. 2026. "Effects of Parental
*   Death on Labor Market Outcomes." American Economic Review 116 (5):
*   1811–1836.
*   https://doi.org/10.1257/aer.20240432
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202602

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per bar, with these variables:
*      event   panel, 1 or 2;  group  1 or 2
*      b       estimate in percent;  se  its standard error;  base  mean before
*    Replace this block with:  use "your_estimates.dta", clear
*    The tests below take the four estimates as independent of one another.
* ---------------------------------------------------------------------
input event group b se base
1 1 -2.1 .20 100
1 2 -1.2 .22 100
2 1 -1.6 .18 100
2 2 -1.4 .19 100
end
generate lo = b - 1.96*se
generate hi = b + 1.96*se

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local ytitle `" "Percent change in the outcome" "relative to {it:t} = -1" "'
local panel1 "Event A"
local panel2 "Event B"
local name1  "Group 1"
local name2  "Group 2"
local bar1   "118 135 164"                   // bars and intervals of group 1
local ci1    "34 91 126"
local bar2   "222 117 121"                   // bars and intervals of group 2
local ci2    "144 32 35"
local zero   "237 28 37"                     // zero line
local ink    "35 31 32"
local ylabels "-4/0"                         // ticks of the y-axis: first/last, or first(step)last
local texty   -3.5                           // height of the test under the bars, on the y-axis
local meanfmt "%9.0f"                        // digits of the baseline means
local keypos 3                               // place of the legend in the plot, as on a clock

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
sort event group
* test2 <row> <row>: difference, F statistic and p-value of two estimates
capture program drop test2
program test2, rclass
    args i j
    local d = b[`j'] - b[`i']
    local F = (`d')^2/(se[`i']^2 + se[`j']^2)
    return local d = string(`d', "%5.3f")
    return local F = string(`F', "%5.3f")
    return local p = string(chi2tail(1, `F'), "%5.3f")
end
forvalues g = 1/2 {                          // group g across the two panels
    test2 `g' `=`g' + 2'
    local across`g' "Dif.: `r(d)', {it:F}-stat: `r(F)', {it:p}-value: `r(p)'"
}
local mean1 = string(base[1], "`meanfmt'")
local mean2 = string(base[2], "`meanfmt'")
local below1 `" "`name2', `panel1' versus `panel2':" "`across2'" " " "`name1', `panel1' versus `panel2':" "`across1'" "'
local below2 `" "`name2', baseline:" "Mean: `mean2'" " " "`name1', baseline:" "Mean: `mean1'" "'
local side1  `"ytitle(`ytitle', size(large)) legend(off) fxsize(104)"'
local side2  `"ytitle("") yscale(off) fxsize(80)"'
forvalues e = 1/2 {
    test2 `=2*`e' - 1' `=2*`e''              // group 2 against group 1 in panel e
    twoway (bar b group if event == `e' & group == 1, barwidth(.88) fcolor("`bar1'") fintensity(100) lwidth(none))     ///
           (bar b group if event == `e' & group == 2, barwidth(.88) fcolor("`bar2'") fintensity(100) lwidth(none))     ///
           (rcap lo hi group if event == `e' & group == 1, lcolor("`ci1'") lwidth(thick) msize(huge))                  ///
           (rcap lo hi group if event == `e' & group == 2, lcolor("`ci2'") lwidth(thick) msize(huge))                  ///
           (pci 0 .1 0 2.9, lcolor("`zero'") lwidth(thick)),                                                           ///
        text(`texty' .75 "Difference: `r(d)'" "{it:F}-stat: `r(F)'" "{it:p}-value: `r(p)'",                            ///
            placement(e) justification(left) size(medlarge))                                                           ///
        legend(order(1 "`name1'" 2 "`name2'") cols(1) ring(0) position(`keypos') yoffset(-9) size(medlarge)            ///
            symxsize(4) symysize(4) region(fcolor(white) lcolor("`ink'") lwidth(medthick)))                            ///
        title("`panel`e''", size(vlarge) color(black)) caption(`below`e'', size(medlarge) margin(t=2))                 ///
        ylabel(`ylabels', angle(0) labsize(large) grid gmin gmax glcolor("199 200 202") glpattern(solid) glwidth(medthick)) ///
        xlabel(none) xtitle("") `side`e'' graphregion(color(white))                                                    ///
        plotregion(lstyle(none) margin(l=0 r=0)) name(p`e', replace) nodraw
}
graph combine p1 p2, rows(1) imargin(l=0 r=2 t=0 b=1) graphregion(color(white)) xsize(6.5) ysize(4.7) ///
    note("Made-up data. Design after Jensen and Zhang (2026), Figure 2.", size(vsmall) color(gs8))
graph export "2026-02.png", width(1300) replace
graph export "2026-02.pdf", replace
