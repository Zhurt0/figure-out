* =====================================================================
* 2025-02  Ratio as dots above, its two parts below, three named event lines
* =====================================================================
* Design after Figure 3 of:
*   Ang, Desmond, Panka Bencsik, Jesse Bruhn, and Ellora Derenoncourt. 2025.
*   "Community Engagement with Law Enforcement after High-Profile Acts of
*   Police Violence." American Economic Review: Insights 7 (1): 124–140.
*   https://doi.org/10.1257/aeri.20230572
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202502

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per week, with these variables:
*      day     date of the week (daily date)
*      a, b    the two parts of the ratio, as levels
*    The ratio and the percent changes since the week before the main
*    event are made from these.
*    Replace this block with:  use "your_weeks.dta", clear
* ---------------------------------------------------------------------
set obs 52
generate day = td(03jan2022) + 7*(_n - 1)
format   day %td
generate a = 1000*(1 + rnormal(0, .02))
generate b = 8*(1 + rnormal(0, .04))
replace  a = a*.9  if inrange(day, td(07mar2022), td(20jun2022))
replace  a = a*1.2 if day > td(20jun2022)
replace  b = b*.6  if day > td(20jun2022)
replace  b = b*1.3 if day > td(12sep2022)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local event1 = td(07mar2022)
local event2 = td(20jun2022)                 // the main event
local event3 = td(12sep2022)
local text1  `" "Week of 7 Mar" "first event" "'
local text2  `" "Week of 20 Jun" "main event" "'
local text3  `" "Week of 12 Sep" "third event" "'
local title1 "Ratio of A to B"
local title2 "A and B"
local ytop   "A per unit of B"
local yleft  "Percent change in A"
local yright "Percent change in B"
local cola   "4 92 172"
local colb   "164 44 52"
local grid   "199 200 202"

* ---------------------------------------------------------------------
* 3. DRAW
* ---------------------------------------------------------------------
generate ratio = a/b
foreach v in a b {
    quietly summarize `v' if day == `event2' - 7
    generate d`v' = 100*(`v'/r(mean) - 1)
}
local events  xline(`event1', lcolor("108 108 116") lpattern(dash) lwidth(thick))            ///
              xline(`event2', lcolor("220 36 44") lpattern(solid) lwidth(thick))             ///
              xline(`event3', lcolor("4 164 76") lpattern(longdash_shortdash) lwidth(thick))
local xaxis   xlabel(`=td(01jan2022)' `=td(01apr2022)' `=td(01jul2022)' `=td(01oct2022)' `=td(31dec2022)', ///
              format(%tdMon_dd)) xscale(range(`=td(25dec2021)' `=td(07jan2023)')) xtitle("")
local look    legend(off) graphregion(color(white) margin(r=4)) plotregion(lstyle(none) margin(zero))
local left    angle(0) grid gmin gmax glcolor("`grid'") glwidth(medium)
local gap     box fcolor(white) lcolor(white) margin(vsmall)          // the grid stops behind the text
* An unseen right axis in the upper panel and labgap() in the lower one make both equally wide.
twoway (scatter ratio day, mcolor("`cola'") msymbol(O) msize(medlarge))                      ///
       (scatter db day, yaxis(2) msymbol(none)),                                             ///
    `events' `xaxis' `look' ylabel(0(100)400, `left') yscale(range(-15 480))                 ///
    ylabel(-100(50)100, axis(2) angle(0) labcolor(white) tlcolor(white))                     ///
    yscale(axis(2) lcolor(white)) ytitle("`yright'", axis(2) color(white)) ytitle("`ytop'")  ///
    text(470 `=`event1' - 4' `text1', orientation(vertical) placement(sw) justification(right) `gap') ///
    text(470 `=`event2' - 4' `text2', orientation(vertical) placement(sw) justification(right) `gap') ///
    text(470 `=`event3' + 4' `text3', orientation(vertical) placement(se) justification(right) `gap') ///
    title("`title1'", size(medlarge) color(black) position(11) span) name(upper, replace) nodraw
twoway (line da day, lcolor("`cola'") lwidth(thick))                                      ///
       (line db day, yaxis(2) lcolor("`colb'") lwidth(thick)),                            ///
    `events' `xaxis' `look' ylabel(-50(25)50, `left' labgap(1.5)) yscale(range(-53 62))                  ///
    ylabel(-100(50)100, axis(2) angle(0)) yscale(range(-106 124) axis(2))                    ///
    yline(0, lcolor(black)) ytitle("`yleft'") ytitle("`yright'", axis(2) orientation(rvertical)) ///
    text(42 `=td(01aug2022)' "A", color("`cola'") size(medlarge))                            ///
    text(-29 `=td(01aug2022)' "B", color("`colb'") size(medlarge))                           ///
    title("`title2'", size(medlarge) color(black) position(11) span) name(lower, replace) nodraw
graph combine upper lower, cols(1) xsize(5) ysize(6.7) graphregion(color(white)) iscale(.62) ///
    note("Made-up data. Design after Ang et al. (2025), Figure 3.", size(vsmall) color(gs8))
graph export "2025-02.png", width(1300) replace
graph export "2025-02.pdf", replace
