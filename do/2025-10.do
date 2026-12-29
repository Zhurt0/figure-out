* =====================================================================
* 2025-10  Five lines with own colour and dash, named at the right end
* =====================================================================
* Design after Figure 2 of:
*   Kuruc, Kevin, Melissa LoPalo, and Sean O'Connor. 2025. "The Willingness to
*   Pay for a Cooler Day: Evidence from 50 Years of Major League Baseball
*   Games." American Economic Journal: Applied Economics 17 (1): 126–159.
*   https://doi.org/10.1257/app.20220606
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202510

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per week, with these variables:
*      week      week of the season
*      y1 - y5   outcome of each unit as percent of its first week
*    Give the units in the order in which they end, the highest first.
*    Replace this block with:  use "your_weeks.dta", clear
* ---------------------------------------------------------------------
set obs 26
generate week = _n + 1
local k 0
foreach level in 92 86 80 74 68 {
    local ++k
    generate y`k' = `level' + 5*cos((week + 3*`k')/3) + rnormal(0, 1.8)
}

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local ytitle "Outcome as percent of opening week"
local names  `" "Unit one" "Unit two" "Unit three" "Unit four" "Unit five" "'
local xlab   `"1 "April" 6 "May" 10 "June" 14 "July" 19 "August" 24 "September""'
local colours `" "0 88 168" "62 60 147" "201 36 53" "243 110 34" "230 161 37" "'
local dashes "_- solid shortdash longdash dash"
local gap    3                                // least distance between two names
local ylabels "60(5)100"                     // ticks of the y-axis: first(step)last
local yrange "58 100"                        // lowest and highest value of the y-axis
local xrange  "-1 27"                        // ends of the x-axis; the last week is where the names stand

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
* The names stand on a second y axis at the height where each line ends.
* Lines that end close together get their names moved apart.
sort week
local lines
local ends
local above .
forvalues g = 1/5 {
    local col : word `g' of `colours'
    local das : word `g' of `dashes'
    local nam : word `g' of `names'
    local lines `"`lines' (line y`g' week, yaxis(1 2) lcolor("`col'") lpattern(`das') lwidth(thick))"'
    local at = min(y`g'[_N], `above' - `gap')
    local above = `at'
    local ends `"`ends' `at' "`nam'""'
}
twoway `lines',                                                                              ///
    ylabel(`ylabels', axis(1) angle(0) grid glcolor("199 200 202") glwidth(medthick) labsize(medium)) ///
    ylabel(`ends', axis(2) angle(0) noticks labgap(2) labsize(medium) nogrid)                          ///
    yscale(range(`yrange') axis(1)) yscale(range(`yrange') axis(2) lstyle(none))             ///
    xlabel(`xlab', labsize(medium)) xscale(range(`xrange'))                                  ///
    ytitle("`ytitle'", axis(1) size(medlarge) margin(r=2)) ytitle("", axis(2))               ///
    xtitle("") legend(off)                                                                   ///
    note("Made-up data. Design after Kuruc, LoPalo, and O'Connor (2025), Figure 2.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none) margin(zero)) xsize(6.6) ysize(4)
graph export "2025-10.png", width(1300) replace
graph export "2025-10.pdf", replace
