* =====================================================================
* 2022-04  Two panels with two pairs of lines: hue for the group, depth for before or after
* =====================================================================
* Design after Figure 8 of:
*   Blanchet, Thomas, Lucas Chancel, and Amory Gethin. 2022. "Why Is Europe
*   More Equal than the United States?" American Economic Journal: Applied
*   Economics 14 (4): 480–518.
*   https://doi.org/10.1257/app.20200703
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202204

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per region and year, with these variables:
*      region          1 or 2, with a value label that names the panel
*      year            the year
*      top0, top1      share of the top group, before and after
*      low0, low1      share of the bottom group, before and after
*    Replace this block with:  use "your_shares.dta", clear
* ---------------------------------------------------------------------
set obs 62
generate region = 1 + (_n > 31)
generate year   = 1990 + mod(_n - 1, 31)
generate t      = year - 1990
generate wave   = sin(t/3) + rnormal(0, .2)
generate top0 = cond(region == 1, 42 - .10*t, 36 + .05*t) + .6*wave
generate top1 = cond(region == 1, 37 - .15*t, 34 + .02*t) + .5*wave
generate low0 = cond(region == 1, 15 + .05*t, 19 - .08*t) - .3*wave
generate low1 = cond(region == 1, 19 + .15*t, 21 - .04*t) - .3*wave
label define region 1 "First region" 2 "Second region"
label values region region

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local pair1  "Share of the top group"
local pair2  "Share of the bottom group"
local before "Before taxes"
local after  "After taxes"
local ytitle "Share of the total (percent)"
local top0   "148 28 44"                     // dark red:   top group, before
local top1   "220 108 132"                   // light red:  top group, after
local low0   "4 140 188"                     // dark blue:  bottom group, before
local low1   "100 188 220"                   // light blue: bottom group, after
local grid   "199 200 202"
local xlabels "1990(5)2020"                  // ticks of the x-axis: first(step)last
local ylabels "10(5)50"                      // ticks of the y-axis: first(step)last, both panels

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
twoway (connected top0 year, lcolor("`top0'") mcolor("`top0'") msymbol(O) lwidth(medthick))                   ///
       (connected top1 year, lcolor("`top1'") mcolor("`top1'") msymbol(S) lwidth(medthick))                   ///
       (connected low0 year, lcolor("`low0'") mcolor("`low0'") msymbol(Oh) lwidth(medthick) mlwidth(medthick)) ///
       (connected low1 year, lcolor("`low1'") mcolor("`low1'") msymbol(Sh) lwidth(medthick) mlwidth(medthick)), ///
    by(region, cols(2) iyaxes ixaxes iylabel ixlabel iytitle l1title("") legend(position(6))                  ///
        note("Made-up data. Design after Blanchet, Chancel, and Gethin (2022), Figure 8.", size(vsmall) color(gs8)) ///
        graphregion(color(white)) plotregion(color(white)))                                                   ///
    subtitle(, nobox size(medlarge))                                                                          ///
    xlabel(`xlabels') ylabel(`ylabels', angle(0) grid gmin gmax glcolor("`grid'") glwidth(medium))            ///
    xtitle("") ytitle("`ytitle'")                                                                             ///
    legend(order(- "`pair1'" 1 "`before'" 2 "`after'" - "`pair2'" 3 "`before'" 4 "`after'")                   ///
        cols(2) colfirst symxsize(9) size(medsmall) region(lcolor(black)))                                    ///
    plotregion(lstyle(none)) xsize(6.5) ysize(4.2)
graph export "2022-04.png", width(1300) replace
graph export "2022-04.pdf", replace
