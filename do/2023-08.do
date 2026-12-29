* =====================================================================
* 2023-08  Two factors: two lines that cross, all four values written out
* =====================================================================
* Design after Panel A of Figure 3 of:
*   Dessein, Wouter, Desmond (Ho-Fu) Lo, and Chieko Minami. 2022.
*   "Coordination and Organization Design: Theory and Micro-Evidence."
*   American Economic Journal: Microeconomics 14 (4): 804–843.
*   https://doi.org/10.1257/mic.20200307
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202308

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per combination of the two factors:
*      level   first factor, on the x-axis: 1 low, 2 high
*      group   second factor, one line each: 1 or 2
*      y       mean of the outcome
*    With your own rows of people:  collapse (mean) y, by(level group)
* ---------------------------------------------------------------------
input byte level byte group double y
1 1  4.92
2 1  9.05
1 2  6.94
2 2  3.08
end

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local ytitle "Mean outcome"
local level1 `""Low" "first factor""'        // under the x-axis, left and right
local level2 `""High" "first factor""'
local name1  `""Low" "second factor""'       // written above line 1, at pos1
local name2  `""High" "second factor""'      // written below line 2, at pos2
local pos1   "8.7 1.9"                       // place of the names: y, then x (points at x = 1 and 3)
local pos2   "3.4 2.0"
local ylabels "0(2)10"                       // labels of the y-axis: first(step)last; start at zero
local ymax   10                              // upper end of the y-axis: the last label
local digits "%4.2f"                         // format of the values written beside the points
local col1   "172 172 172"
local col2   "36 28 36"
local grid   "199 201 203"

* ---------------------------------------------------------------------
* 3. DRAW. The y-axis starts at zero, so the gaps keep their size.
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
generate x   = 2*level - 1                   // points at 1 and 3, the axis runs from 0 to 4
generate lab = string(y, "`digits'")
local lab1 "mlabel(lab) mlabcolor(black) mlabsize(medium) mlabgap(3) mlabposition(9)"
local lab2 "mlabel(lab) mlabcolor(black) mlabsize(medium) mlabgap(3) mlabposition(3)"
twoway (line y x if group == 1, lcolor("`col1'") lwidth(vthick))                             ///
       (scatter y x if group == 1 & level == 1, mcolor("`col1'") msymbol(O) msize(vlarge) `lab1') ///
       (scatter y x if group == 1 & level == 2, mcolor("`col1'") msymbol(O) msize(vlarge) `lab2') ///
       (line y x if group == 2, lcolor("`col2'") lwidth(thick) lpattern(dash))                ///
       (scatter y x if group == 2 & level == 1, mcolor("`col2'") msymbol(D) msize(vlarge) `lab1') ///
       (scatter y x if group == 2 & level == 2, mcolor("`col2'") msymbol(D) msize(vlarge) `lab2'), ///
    text(`pos1' `name1', size(medium) box fcolor(white) lcolor(white) margin(tiny))           ///
    text(`pos2' `name2', size(medium) box fcolor(white) lcolor(white) margin(tiny))           ///
    xline(1 2 3, lcolor("`grid'"))                                                            ///
    ylabel(`ylabels', angle(0) grid glcolor("`grid'") glwidth(medium)) yscale(range(0 `ymax'))                        ///
    xlabel(1 `"`level1'"' 3 `"`level2'"', noticks labsize(medium))                            ///
    xscale(range(0 4)) xtitle("") ytitle("`ytitle'", size(medlarge)) legend(off)              ///
    note("Made-up data. Design after Dessein, Lo, and Minami (2022), Panel A of Figure 3.",   ///
         size(vsmall) color(gs8))                                                             ///
    graphregion(color(white)) plotregion(lstyle(none) margin(zero)) xsize(6.5) ysize(4.6)
graph export "2023-08.png", width(1300) replace
graph export "2023-08.pdf", replace
