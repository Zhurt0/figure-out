* =====================================================================
* 2024-10  Event study: four outcomes, two kinds of event, one legend
* =====================================================================
* Design after Figure 5 of:
*   Fenizia, Alessandra, and Raffaele Saggio. 2024. "Organized Crime and
*   Economic Growth: Evidence from Municipalities Infiltrated by the Mafia."
*   American Economic Review 114 (7): 2171–2200.
*   https://doi.org/10.1257/aer.20221687
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202410

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per panel, group and period, with these variables:
*      panel   1 to 4, one per outcome
*      group   1 = the event studied, 2 = the same event for another reason
*      t       period relative to the event
*      b       estimate;  lo, hi   ends of the 95 percent interval
*    In the base period b, lo and hi are all 0.
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 120
egen panel = seq(), from(1) to(4) block(30)
egen group = seq(), from(1) to(2) block(15)
egen t     = seq(), from(-5) to(9)
generate size = cond(panel == 1, -.12, cond(panel == 2, .08, cond(panel == 3, -.05, 0)))
generate b  = rnormal(0, .006) + size*(1 - exp(-(t + 1)/2))*(group == 1 & t >= 0)
generate se = cond(group == 1, .012, .005) + cond(group == 1, .0025, .001)*abs(t + 1)
replace  b  = 0 if t == -1
replace  se = 0 if t == -1
generate lo = b - 1.96*se
generate hi = b + 1.96*se

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
label define panel 1 "Log(first outcome)" 2 "Log(second outcome)" ///
                   3 "Log(third outcome)" 4 "Log(fourth outcome)"
label values panel panel
local name1  "Event studied"
local name2  "Same event, other reason"
local xtitle "Years relative to the event"
local blue   "28 60 148"                     // first group, squares, solid line
local orange "244 132 36"                    // second group, triangles, dotted line
local red    "237 28 36"                     // upright line
local event  -.5                             // where it stands: between the last period before and the first after
local grid   "199 200 202"
local yformat "%4.2f"                        // two decimals on the y-axis
quietly summarize t                          // the x-axis follows from the data:
local xlabels "`r(min)'(1)`r(max)'"          // a tick for every period

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
* by() draws one panel per outcome with one legend under all of them.
twoway (rcap lo hi t if group == 1, lcolor("`blue'") lwidth(medthick) msize(medium))         ///
       (connected b t if group == 1, msymbol(S) msize(medlarge) mcolor("`blue'")             ///
            lcolor("`blue'") lwidth(medthick))                                               ///
       (rcap lo hi t if group == 2, lcolor("`orange'") lwidth(medthick) msize(medium))       ///
       (connected b t if group == 2, msymbol(T) msize(medlarge) mcolor("`orange'")           ///
            lcolor("`orange'") lpattern(vshortdash) lwidth(medthick)),                        ///
    by(panel, cols(2) yrescale xrescale ixtitle b1title("") legend(position(6)) graphregion(color(white)) ///
        note("Made-up data. Design after Fenizia and Saggio (2024), Figure 5.", size(vsmall) color(gs8))) ///
    subtitle(, position(11) nobox size(medium)) xline(`event', lcolor("`red'") lpattern(dash) lwidth(medthick)) ///
    xlabel(`xlabels', labsize(small))                                                       ///
    ylabel(#5, angle(0) labsize(small) format(`yformat') grid glcolor("`grid'") glwidth(medium))           ///
    xtitle("`xtitle'", size(small)) ytitle("") plotregion(lstyle(none))                                   ///
    legend(order(2 "`name1'" 4 "`name2'") rows(1) size(small) region(lcolor(black) lwidth(medium))) ///
    xsize(6.5) ysize(5.4)
graph export "2024-10.png", width(1300) replace
graph export "2024-10.pdf", replace
