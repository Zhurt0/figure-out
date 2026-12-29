* =====================================================================
* 2022-03  Two series in different units on two y axes
* =====================================================================
* Design after Figure 3 of:
*   Zhang, Junsen. 2021. "A Survey on Income Inequality in China." Journal of
*   Economic Literature 59 (4): 1191–1239.
*   https://doi.org/10.1257/jel.20201495
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202203

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per year, with these variables:
*      year    the year
*      ratio   first series, read on the left axis
*      coef    second series, read on the right axis
*    Replace this block with:  use "your_series.dta", clear
* ---------------------------------------------------------------------
set obs 36
generate year  = 1985 + _n - 1
generate ratio = 3 - .028*_n + .18*sin(_n/4) + rnormal(0, .04)
generate coef  = .355 - .0033*_n + .02*cos(_n/5) + rnormal(0, .004)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES. The two scales decide how close the lines run,
*    so choose them before you look, and say so in the note.
* ---------------------------------------------------------------------
local name1  "Ratio of two groups (left axis)"
local name2  "Coefficient (right axis)"
local left   "1.5(.2)3.5"                    // ticks of the left axis: first(step)last
local right  ".2(.05).5"                     // ticks of the right axis
local format1 "%3.1f"                        // decimals on the left axis
local format2 "%4.2f"                        // decimals on the right axis
local xlabels "1986(2)2020"                  // years with a label
local xticks  "1985(1)2020"                  // years with a tick
local col1   "76 124 188"
local col2   "196 28 60"

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
twoway (connected ratio year, lcolor("`col1'") mcolor("`col1'") lwidth(medthick)               ///
           msymbol(O) msize(medlarge))                                                         ///
       (connected coef year, yaxis(2) lcolor("`col2'") mcolor("`col2'") lwidth(medthick)       ///
           msymbol(S) msize(medium)),                                                          ///
    xlabel(`xlabels', angle(45) labsize(small)) xtick(`xticks')                                ///
    ylabel(`left', angle(0) format(`format1') labsize(small) nogrid)                           ///
    ylabel(`right', axis(2) angle(0) format(`format2') labsize(small))                         ///
    xtitle("") ytitle("") ytitle("", axis(2))                                                  ///
    legend(order(1 "`name1'" 2 "`name2'") cols(1) ring(0) position(1) symxsize(10) size(small) ///
        region(lcolor(black)) bmargin(small))                                                  ///
    note("Made-up data. Design after Zhang (2021), Figure 3.", size(vsmall) color(gs8))        ///
    graphregion(color(white)) plotregion(lstyle(none) margin(b=0 t=0 l=2 r=2)) xsize(6.5) ysize(4.1) scale(1.1)
graph export "2022-03.png", width(1300) replace
graph export "2022-03.pdf", replace
