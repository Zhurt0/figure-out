* =====================================================================
* 2025-01  Six small panels, one scale, the same comparison line in each
* =====================================================================
* Design after Figure 1 of:
*   Abramitzky, Ran, Leah Boustan, Elisa Jácome, Santiago Pérez, and Juan
*   David Torres. 2024. "Law-Abiding Immigrants: The Incarceration Gap between
*   Immigrants and the US-Born, 1870–2020." American Economic Review: Insights
*   6 (4): 453–471.
*   https://doi.org/10.1257/aeri.20230459
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202501

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per panel and year, with these variables:
*      panel        1 to 6
*      year         every ten years at first, then every year
*      group        rate of the group of this panel
*      comparison   rate of the comparison group, the same in all panels
*      few          1 if the group's rate rests on few observations
*    Replace this block with:  use "your_rates.dta", clear
* ---------------------------------------------------------------------
set obs 26
generate year = cond(_n <= 12, 1870 + 10*(_n - 1), 2005 + _n - 12)
generate comparison = 500 + 8*(year - 1870) + 60*sin(year/9) + cond(year > 2000, rnormal(0, 70), 0)
expand 6
bysort year: generate panel = _n
generate slope = cond(panel == 1, 6, cond(panel == 2, 13, cond(panel == 3, 3, cond(panel == 4, 5, cond(panel == 5, 16, 7)))))
generate group = 300 + 90*mod(panel, 4) + slope*(year - 1870) + rnormal(0, cond(year > 2000, 90, 60))
generate few   = inlist(panel, 3, 4) & (year > 2000 | year == 1910)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local ytitle "Outcome rate (per 100k)"
local t1 "Panel A. All groups"
local t2 "Panel B. Group 1"
local t3 "Panel C. Group 2"
local t4 "Panel D. Group 3"
local t5 "Panel E. Group 4"
local t6 "Panel F. All others"
local name_g "Group of the panel"
local name_c "Comparison group"
local cg     "247 144 28"
local cc     "0 140 193"
local dense  2000                            // small markers from this year on
local xlabels "1880(20)2020"                 // ticks of the x-axis: first(step)last
local ylabels "0(500)3500"                   // ticks of the y-axis, the same in all panels
local yformat "%9.0fc"                       // no decimals, comma for thousands

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
sort panel year
forvalues p = 1/6 {
    twoway (line group year, lcolor("`cg'") lwidth(medthick))                                ///
           (line comparison year, lcolor("`cc'") lwidth(medthick))                           ///
           (scatter group year if year < `dense' & !few, msymbol(O) msize(medium) mcolor("`cg'"))   ///
           (scatter comparison year if year < `dense', msymbol(S) msize(medium) mcolor("`cc'"))     ///
           (scatter group year if year >= `dense' & !few, msymbol(O) msize(small) mcolor("`cg'"))   ///
           (scatter comparison year if year >= `dense', msymbol(S) msize(small) mcolor("`cc'"))     ///
           (scatter group year if few, msymbol(X) msize(medium) mlwidth(medthick) mcolor("`cg'"))      ///
           if panel == `p',                                                                  ///
        title("`t`p''", position(11) span size(large) color(black) margin(b=4))                          ///
        ytitle("`ytitle'") xtitle("") xlabel(`xlabels', labsize(medsmall))                                 ///
        ylabel(`ylabels', angle(0) labsize(medsmall) format(`yformat') grid gmin gmax glcolor("199 200 202")) ///
        legend(order(3 "`name_g'" 4 "`name_c'") cols(1) ring(0) position(11) symxsize(3)     ///
            region(lcolor(black) lwidth(medthick)))                                          ///
        graphregion(color(white) margin(r=4)) plotregion(lstyle(none))                     ///
        xsize(4) ysize(2.6) name(p`p', replace) nodraw
}
graph combine p1 p2 p3 p4 p5 p6, cols(2) iscale(*.72) xsize(6.5) ysize(6.5) graphregion(color(white)) ///
    note("Made-up data. Crosses: few observations. Design after Abramitzky et al. (2024), Figure 1.", size(vsmall) color(gs8))
graph export "2025-01.png", width(1300) replace
graph export "2025-01.pdf", replace
