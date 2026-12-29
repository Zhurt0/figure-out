* =====================================================================
* 2022-02  Series around two dates: actual above, expected below
* =====================================================================
* Design after Figure 4 of:
*   Binder, Carola, and Rupal Kamdar. 2022. "Expected and Realized Inflation
*   in Historical Perspective." Journal of Economic Perspectives 36 (3):
*   131–155.
*   https://doi.org/10.1257/jep.36.3.131
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202202

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per month, with these variables:
*      m       month (Stata monthly date)
*      a1, a2  the two series of the upper panel
*      b1-b4   the four series of the lower panel
*    Replace this block with:  use "your_series.dta", clear
* ---------------------------------------------------------------------
set obs 38
generate m  = tm(2009m12) + _n
generate k  = max(0, m - tm(2011m3))         // months since the first date
generate a1 = 3 + .3*sin(_n/3) + 1.8*exp(-(k - 5)^2/20)*(k > 0) - .05*k
generate a2 = 3.1 + .3*sin(_n/3) + .8*exp(-(k - 7)^2/30)*(k > 0) - .02*k
generate b1 = 2.6 + rnormal(0, .15) + .03*k
generate b2 = 2.3 + rnormal(0, .08) + .045*k
generate b3 = 1.8 + .1*sin(_n/2) - .3*exp(-(k - 2)^2/8)*(k > 0)
generate b4 = 1.4 - .01*k if _n > 1

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local dates  tm(2011m3) tm(2011m8)           // the two red lines
local title1 "Outcome, two measures"
local title2 "Expected outcome, four measures"
local ytitle "Percent"
local keys1  `" 1 "{stSerif:Measure 1}" 2 "{stSerif:Measure 2}" "'
local keys2  `" 1 "{stSerif:Survey of group A,}" "{stSerif:one year ahead}" "'
local keys2  `" `keys2' 2 "{stSerif:Survey of group A,}" "{stSerif:five years ahead}" "'
local keys2  `" `keys2' 3 "{stSerif:Market, ten years}" "'
local keys2  `" `keys2' 4 "{stSerif:Survey of experts,}" "{stSerif:ten years ahead}" "'
local green  "4 156 76"
local orange "236 108 68"
local blue   "44 92 172"
local wine   "172 44 84"
local red    "236 52 60"
local years    "2010(1)2013"                 // years with a label at January: first(step)last
local ylabels1 "0(2)8"                       // ticks of the y-axis, upper panel: first(step)last
local ylabels2 "1(1)5"                       // ticks of the y-axis, lower panel
local yrange1  "-.3 8.2"                     // lowest and highest value, upper panel
local yrange2  ".8 5.6"                      // the same, lower panel; leave room for the legend
quietly summarize m
local xrange `=r(min) - 1' `=r(max) + 1'     // one month more than the data on each side

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
local lines ""
foreach d of local dates {
    local lines `lines' `=`d''
}
local xl ""
forvalues y = `years' {
    local xl `"`xl' `=tm(`y'm1)' "{stSerif:`y':1}""'
}
forvalues k = 1/2 {
    local yl`k' ""
    forvalues v = `ylabels`k'' {
        local yl`k' `"`yl`k'' `v' "{stSerif:`v'}""'
    }
}
local common xline(`lines', lcolor("`red'") lwidth(thick)) xlabel(`xl', labsize(medlarge)) ///
    xscale(range(`xrange')) xtitle("")                                                     ///
    ytitle("{stSerif:`ytitle'}", size(medlarge)) graphregion(color(white))                 ///
    plotregion(lstyle(none) margin(zero)) nodraw
local box cols(1) ring(0) position(11) size(medium) rowgap(.8) symxsize(9) bmargin(l=3 t=3) ///
    region(fcolor(white) lcolor(black))
twoway (line a1 m, lcolor("`green'") lwidth(thick))                                    ///
       (line a2 m, lcolor("`orange'") lwidth(thick) lpattern(dash)),                   ///
    `common' ylabel(`yl1', angle(0) labsize(medlarge) nogrid) yscale(range(`yrange1')) ///
    title("{stSerif:`title1'}", size(large) color(black) position(11) span)            ///
    legend(order(`keys1') `box') name(p1, replace)
twoway (line b1 m, lcolor("`green'") lwidth(thick))                                    ///
       (line b2 m, lcolor("`orange'") lwidth(thick))                                   ///
       (line b3 m, lcolor("`blue'") lwidth(thick) lpattern(dash))                      ///
       (line b4 m, lcolor("`wine'") lwidth(thick) lpattern(dash_dot)),                 ///
    `common' ylabel(`yl2', angle(0) labsize(medlarge) nogrid) yscale(range(`yrange2')) ///
    title("{stSerif:`title2'}", size(large) color(black) position(11) span)            ///
    legend(order(`keys2') `box') name(p2, replace)
graph combine p1 p2, cols(1) xsize(4.9) ysize(6.8) graphregion(color(white)) ///
    note("Made-up data. Design after Binder and Kamdar (2022), Figure 4.", size(vsmall) color(gs8))
graph export "2022-02.png", width(1300) replace
graph export "2022-02.pdf", replace
