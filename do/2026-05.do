* =====================================================================
* 2026-05  Stacked areas on a log scale, down from parity at 1
* =====================================================================
* Design after Figure 3 of:
*   Brouillette, Jean-Félix, Charles I. Jones, and Peter J. Klenow. 2025.
*   "Race and Economic Well-Being in the United States." American Economic
*   Review: Insights 7 (4): 429–446.
*   https://doi.org/10.1257/aeri.20240467
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202605

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per year, with these variables:
*      year           calendar year
*      down1 - down3  parts that lower the ratio, in logs (zero or less)
*      up1 - up2      parts that raise the ratio, in logs (zero or more)
*    The ratio of the two groups is exp(sum of the parts); 1 is parity.
*    Replace this block with:  use "your_parts.dta", clear
* ---------------------------------------------------------------------
set obs 36
generate year  = 1986 + _n - 1
generate down1 = -.10 - .008*(_n - 1) + rnormal(0, .010)
generate down2 = -.34 + .005*(_n - 1) + .05*sin(_n/4) + rnormal(0, .015)
generate down3 = -.20 + .02*cos(_n/5) + rnormal(0, .012)
generate up1   = .025 + .012*sin(_n/6) + runiform(0, .006)
generate up2   = .018 + .010*cos(_n/3) + runiform(0, .008)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local fill_d1 "76 191 190"
local fill_d2 "80 189 146"
local fill_d3 "180 210 123"
local fill_u1 "56 131 186"
local fill_u2 "137 72 144"
* names of the parts, each with its place: y, x
local name_d1 `".88 2011 "Part 1""'
local name_d2 `".70 1994 "Part 2""'
local name_d3 `".435 2003 "Part 3""'
local name_u1 `"1.145 1996 "Part 4""'
local name_u2 `"1.145 2012 "Part 5""'
local arrow   "1.10 1996 1.012 1996"          // from the name to its thin layer: y x y x
local xlabels "1990(5)2020"                  // ticks of the x-axis: first(step)last
local ylabels `".5 "0.5" .6 "0.6" .8 "0.8" 1"'  // ticks of the y-axis, each with its text
local yrange ".40 1.18"                      // lowest and highest value of the y-axis

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
* edges of the layers: downwards from 1, then upwards from 1
generate one   = 1
generate edge1 = exp(down1)
generate edge2 = exp(down1 + down2)
generate edge3 = exp(down1 + down2 + down3)
generate edge4 = exp(up1)
generate edge5 = exp(up1 + up2)
local edge "fintensity(inten100) lalign(center) lcolor(black) lwidth(thin)"
quietly summarize year
twoway (rarea one edge1 year,   fcolor("`fill_d1'") `edge')                                  ///
       (rarea edge1 edge2 year, fcolor("`fill_d2'") `edge')                                  ///
       (rarea edge2 edge3 year, fcolor("`fill_d3'") `edge')                                  ///
       (rarea one edge4 year,   fcolor("`fill_u1'") `edge')                                  ///
       (rarea edge4 edge5 year, fcolor("`fill_u2'") `edge')                                  ///
       (pcarrowi `arrow', lcolor(black) mcolor(black) lwidth(medthin) msize(medium)),        ///
    text(`name_d1', size(medlarge)) text(`name_d2', size(medlarge))                          ///
    text(`name_d3', size(medlarge)) text(`name_u1', size(medlarge))                          ///
    text(`name_u2', size(medlarge))                                                          ///
    yscale(log range(`yrange')) ylabel(`ylabels', angle(0) nogrid labsize(medlarge))         ///
    xlabel(`xlabels' `r(max)' " ", labsize(medlarge)) xscale(range(`r(min)' `r(max)'))       ///
    xtitle("") ytitle("") legend(off)                                                        ///
    note("Made-up data. Design after Brouillette, Jones, and Klenow (2025), Figure 3.", size(vsmall) color(gs8)) ///
    graphregion(color(white) margin(r=5)) plotregion(lstyle(none) margin(zero)) xsize(6.5) ysize(4.5)
graph export "2026-05.png", width(1300) replace
graph export "2026-05.pdf", replace
