* =====================================================================
* 2022-10  Series around a law: raw months and smooth lines, steps named
* =====================================================================
* Design after Figure 2 of:
*   Tanaka, Shinsuke, Kensuke Teshima, and Eric Verhoogen. 2022. "North-South
*   Displacement Effects of Environmental Regulation: The Case of Battery
*   Recycling." American Economic Review: Insights 4 (3): 271–288.
*   https://doi.org/10.1257/aeri.20210201
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202210

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per month, with these variables:
*      m       month (Stata monthly date)
*      a, b    the monthly value of the two series
*    Replace this block with:  use "your_series.dta", clear
* ---------------------------------------------------------------------
set obs 156
generate m = tm(1989m12) + _n
generate k = m - tm(1996m12)                 // months since the law is in force
generate a = .5 + .003*_n + rnormal(0, .10)
generate b = .22 + rnormal(0, .08)
replace  b = 2.2*(1 - exp(-k/12)) + .22 + rnormal(0, .28) if k > 0

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local ytitle "Number (million) per month"
local nameA  "Series A"
local nameB  "Series B"
local colA   "44 92 172"
local colB   "236 28 36"
local date1  = tm(1995m12)                   // the three steps and their names
local date2  = tm(1996m5)
local date3  = tm(1997m1)
local step1  "Proposed"
local step2  "Signed"
local step3  "In force"
local bw     4                               // bandwidth of the smooth lines, in months

* ---------------------------------------------------------------------
* 3. DRAW. The white box behind "Signed" keeps the third line off the text.
* ---------------------------------------------------------------------
twoway (scatter a m, msymbol(O) msize(medium) mcolor("`colA'"))                                 ///
       (scatter b m, msymbol(X) msize(medium) mlwidth(medthick) mcolor("`colB'"))                ///
       (lpoly a m, bwidth(`bw') lcolor("`colA'") lwidth(thick))                                 ///
       (lpoly b m, bwidth(`bw') lcolor("`colB'") lwidth(thick) lpattern(dash)),                 ///
    xline(`date1' `date2' `date3', lcolor(black) lpattern(dash) lwidth(medthick))               ///
    text(2.9 `=`date1' - 1' "`step1'", placement(w) size(medium))                               ///
    text(2.7 `=`date2' + 1.5' "`step2'", placement(e) size(medium) box fcolor(white) lcolor(white) margin(small)) ///
    text(2.9 `=`date3' + 1' "`step3'", placement(e) size(medium))                               ///
    ylabel(0(1)3, angle(0) labsize(medium) nogrid) yscale(range(-.1 3.1))                       ///
    xlabel(`=tm(1990m1)'(24)`=tm(2002m1)', format(%tmCCYY:nn) angle(45) labsize(medium))        ///
    xscale(range(`=tm(1989m10)' `=tm(2003m3)')) xtitle("") ytitle("`ytitle'", size(medlarge))   ///
    legend(order(3 "`nameA'" 4 "`nameB'") cols(1) ring(0) position(11) size(medium)             ///
        symxsize(16) bmargin(l=3 t=12) region(fcolor(white) lcolor(black) lwidth(medthick)))    ///
    note("Made-up data. Design after Tanaka, Teshima, and Verhoogen (2022), Figure 2.",         ///
        size(vsmall) color(gs8) span)                                                           ///
    graphregion(color(white)) plotregion(lstyle(none) margin(zero)) xsize(6.5) ysize(4.8)
graph export "2022-10.png", width(1300) replace
graph export "2022-10.pdf", replace
