* =====================================================================
* 2021-02  Paired bars on the left axis, two lines on the right axis
* =====================================================================
* Design after Figure 4 of:
*   Cutler, David M., and Edward L. Glaeser. 2021. "When Innovation Goes
*   Wrong: Technological Regress and the Opioid Epidemic." Journal of Economic
*   Perspectives 35 (4): 171–196.
*   https://doi.org/10.1257/jep.35.4.171
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202102

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per category and period, with these variables:
*      cat     category, 1 to 3;  period  1 or 2
*      share   share of people in the category (bars, left axis)
*      rate    share with the outcome in the category (lines, right axis)
*    Replace this block with:  use "your_shares.dta", clear
* ---------------------------------------------------------------------
input cat period share rate
1 1 .38 .42
2 1 .36 .50
3 1 .26 .44
1 2 .30 .36
2 2 .40 .38
3 2 .30 .47
end

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Category of the group variable"
local ytitle "Share in the category"
local rtitle "Share with the outcome"
local name1  "Period 1"
local name2  "Period 2"
local bar1   "72 110 141"                    // bars of period 1, and their edge
local edge1  "22 71 112"
local bar2   "166 93 99"                     // bars of period 2, and their edge
local edge2  "144 53 59"
local line1  "85 118 53"                     // line of period 1
local line2  "227 128 37"                    // line of period 2
local xlabels `" 1 "0" 2 "1" 3 "2+" "'       // names of the categories: number "name"
* Both axes start at 0. If you change one of them, check that the lines still clear the bars.
local ymax   .8                              // highest value of the left axis
local rmax   .6                              // highest value of the right axis
local ylabels `" 0 "0" .2 "0.2" .4 "0.4" .6 "0.6" .8 "0.8" "'   // labels of the left axis: place "text"
local rlabels `" 0 "0" .2 "0.2" .4 "0.4" .6 "0.6" "'             // labels of the right axis: place "text"
* Places of the names, y (on the left axis) and x:
local placeb1 ".405 .8"                      // above a bar of period 1
local placeb2 ".325 1.2"                     // above a bar of period 2
local placel1 ".67 1.45"                     // at the line of period 1
local placel2 ".45 1.45"                     // at the line of period 2
quietly summarize cat
local xrange `=r(min) - .4' `=r(max) + .4'   // room for the outer bars

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
generate x = cat + cond(period == 1, -.2, .2)
twoway (bar share x if period == 1, barwidth(.31) fcolor("`bar1'") fintensity(100) lcolor("`edge1'") lwidth(medthick)) ///
       (bar share x if period == 2, barwidth(.31) fcolor("`bar2'") fintensity(100) lcolor("`edge2'") lwidth(medthick)) ///
       (connected rate cat if period == 1, yaxis(2) msymbol(Oh) msize(medlarge) mlwidth(medthick)             ///
            color("`line1'") lwidth(medthick))                                                                ///
       (connected rate cat if period == 2, yaxis(2) msymbol(Dh) msize(medlarge) mlwidth(medthick)             ///
            color("`line2'") lwidth(medthick)),                                                               ///
    text(`placeb1' "`name1'" `placeb2' "`name2'", size(small))                                                ///
    text(`placel1' "`name1'" `placel2' "`name2'", size(small))                                                ///
    xlabel(`xlabels') xscale(range(`xrange'))                                                                 ///
    ylabel(`ylabels', angle(0) nogrid)                                                                        ///
    ylabel(`rlabels', axis(2) angle(0) nogrid)                                                                ///
    yscale(range(0 `ymax')) yscale(range(0 `rmax') axis(2))                                                   ///
    xtitle("`xtitle'") ytitle("`ytitle'") ytitle("`rtitle'", axis(2) orientation(rvertical)) legend(off)      ///
    note("Made-up data. Design after Cutler and Glaeser (2021), Figure 4.", size(vsmall) color(gs8))          ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6.5) ysize(4.6)
graph export "2021-02.png", width(1300) replace
graph export "2021-02.pdf", replace
