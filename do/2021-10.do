* =====================================================================
* 2021-10  Paths around an event: colour for the group, fill for the kind
* =====================================================================
* Design after Panel A of Figure 1 of:
*   Kleven, Henrik, Camille Landais, and Jakob Egholt Søgaard. 2021. "Does
*   Biology Drive Child Penalties? Evidence from Biological and Adoptive
*   Families." American Economic Review: Insights 3 (2): 183–198.
*   https://doi.org/10.1257/aeri.20200260
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202110

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per series and period, with these variables:
*      s       series: 1 group A kind 1, 2 group A kind 2,
*                      3 group B kind 1, 4 group B kind 2
*      t       period relative to the event; the base period is -1
*      b       effect;  se   its standard error (0 in the base period)
*      lo, hi  ends of the 95 percent interval
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 64
generate s  = ceil(_n/16)
generate t  = mod(_n - 1, 16) - 5
generate b  = rnormal(0, .004) + .006*(t + 1)*(t < -1)*(s == 2)
replace  b  = b + .006*(t + 1)                  if s <= 2 & t >= 0
replace  b  = b - .24*(1 - exp(-(t + 1)/4))     if s == 3 & t >= 0
replace  b  = b - .10*(1 - exp(-(t + 1)/4))     if s == 4 & t >= 0
replace  b  = 0 if t == -1
generate se = cond(inlist(s, 2, 4), .0025, .0015)*abs(t + 1)
generate lo = b - 1.96*se
generate hi = b + 1.96*se

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local title  "All units"
local xtitle "Event time (years)"
local ytitle "Effect on the outcome (share)"
local groupA "Group A:"
local groupB "Group B:"
local kind1  "Kind 1"
local kind2  "Kind 2"
local colA   "132 196 236"
local colB   "20 76 108"
local band   "200 208 208%35"
local event1 "Arrival of"                    // name of the event, two lines
local event2 "the event"
* Long-run effects in group B and their standard errors, printed in the corner.
* Here the means of the last periods; put in your own estimates.
local longrun 8                              // first period of the long run
forvalues s = 3/4 {
    quietly summarize b if s == `s' & t >= `longrun'
    local m`s' = string(r(mean), "%5.3f")
    quietly summarize se if s == `s' & t >= `longrun'
    local e`s' = string(r(mean), "%5.3f")
}
local corner "Long-run effect:"              // heading of the text in the corner
local event  -.5                             // place of the vertical line
local place1 ".2 -.75"                       // upper right corner of the name of the event: y x
local place2 "-.34 5.6"                      // upper left corner of the long-run effects: y x
local xlabels "-5(1)10"                      // ticks of the x-axis: first(step)last
local ylabels `" -.5(.1)-.1 0 "0" .1 .2 "'   // ticks of the y-axis, 0 without decimals
local yformat "%3.1f"                        // decimals of the labels of the y-axis
local ygrid  "-.5(.1).1"                     // grid lines: first(step)last
local yrange "-.53 .22"                      // lowest and highest value of the y-axis
quietly summarize t
local xrange `=r(min) - .25' `=r(max) + .25' // the x-axis is a little wider than the data

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
local bands ""
forvalues s = 1/4 {
    local bands `"`bands' (rarea hi lo t if s == `s', color("`band'") lwidth(none))"'
}
local white box fcolor(white) lcolor(white)          // keeps the grid line off the text
local look lwidth(medthick) msize(medlarge) mlwidth(medthick)
twoway `bands'                                                                                   ///
    (connected b t if s == 3, msymbol(Oh) mcolor("`colB'") lcolor("`colB'") `look')              ///
    (connected b t if s == 4, msymbol(O)  mcolor("`colB'") lcolor("`colB'") `look')              ///
    (connected b t if s == 1, msymbol(Oh) mcolor("`colA'") lcolor("`colA'") `look')              ///
    (connected b t if s == 2, msymbol(O)  mcolor("`colA'") lcolor("`colA'") `look'),             ///
    xline(`event', lcolor(black) lpattern(shortdash) lwidth(thick))                              ///
    ylabel(`ylabels', angle(0) format(`yformat') labsize(medium) nogrid)                         ///
    yline(`ygrid', lcolor("196 204 204"))                                                        ///
    xlabel(`xlabels', labsize(medium)) yscale(range(`yrange')) xscale(range(`xrange'))           ///
    xtitle("`xtitle'", size(medlarge)) ytitle("`ytitle'", size(medlarge))                        ///
    title("`title'", size(large) color(black) position(11) span)                                 ///
    text(`place1' "`event1'" "`event2'", placement(sw) justification(left) size(medium))         ///
    text(`place2' "`corner'" "`kind1':  `m3' (`e3')" "`kind2':  `m4' (`e4')",                    ///
        placement(se) justification(left) size(medium) linegap(1.2) `white')                     ///
    legend(order(- "`groupA'" 7 "`kind1'" 8 "`kind2'" - "`groupB'" 5 "`kind1'" 6 "`kind2'")      ///
        rows(2) ring(0) position(7) size(medium) symxsize(9) bmargin(l=2 b=5)                    ///
        region(fcolor(white) lcolor(black) lwidth(medthick)))                                    ///
    note("Made-up data. Design after Kleven, Landais, and Søgaard (2021), Panel A of Figure 1.", ///
        size(vsmall) color(gs8) span)                                                            ///
    graphregion(color(white)) plotregion(lstyle(none) margin(zero)) xsize(7.6) ysize(4.4)
graph export "2021-10.png", width(1300) replace
graph export "2021-10.pdf", replace
