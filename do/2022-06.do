* =====================================================================
* 2022-06  Regression discontinuity: binned means, straight lines, estimate printed
* =====================================================================
* Design after Figure 4 of:
*   Akhtari, Mitra, Diana Moreira, and Laura Trucco. 2022. "Political
*   Turnover, Bureaucratic Turnover, and the Quality of Public Services."
*   American Economic Review 112 (2): 442–493.
*   https://doi.org/10.1257/aer.20171867
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202206

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per unit, with these variables:
*      margin    distance to the cutoff at 0; units BELOW 0 are treated
*      treated   1 on the treated side of the cutoff, 0 on the other
*      y1, y2    one outcome per panel
*    The bandwidths come from your own estimation, for example rdrobust.
* ---------------------------------------------------------------------
set obs 8000
generate margin  = .5*runiform() - .25
generate treated = margin < 0
generate y1 = -.20 + .05*treated - .3*margin + rnormal(0, .2)
generate y2 = -.08 - .02*treated + .2*margin + rnormal(0, .2)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle  "Margin"
local ytitle  "Outcome (std)"
local title1  "First group"
local title2  "Second group"
local h1      .09                            // bandwidth of each panel
local h2      .16
* The estimate stands on a white box: choose a height where it hides no dot.
local place1  "-.04"                         // height of the printed estimate
local place2  "-.215"
local textx1  = .97*`h1'                      // where it starts on the x-axis; -.97 without "reverse"
local textx2  = .97*`h2'
local ylabels `"0 "0" -.25(.05)-.05"'         // labels of the y-axis: first(step)last; zero without decimals
local ymin    -.255                          // ends of the y-axis, a little beyond the labels
local ymax    .005
local bins    10                             // on each side
local reverse "reverse"                      // treated units on the right; empty for the usual axis
local dots    "44 92 156"
local fit     "172 52 76"
local grid    "199 201 203"

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
*    The estimate in each panel is computed here: a line on each side,
*    all units within the bandwidth equal, robust standard error.
* ---------------------------------------------------------------------
forvalues p = 1/2 {
    local h = `h`p''
    quietly regress y`p' i.treated##c.margin if abs(margin) < `h', vce(robust)
    local est = "RD estimate: " + string(_b[1.treated], "%5.3f") + " (" + string(_se[1.treated], "%6.4f") + ")"
    generate bin`p' = floor(margin/(`h'/`bins')) if abs(margin) < `h'
    egen bx`p' = mean(margin), by(bin`p')
    egen by`p' = mean(y`p') if !missing(bin`p'), by(bin`p')
    egen one`p' = tag(bin`p')
    twoway (scatter by`p' bx`p' if one`p', msymbol(O) msize(medlarge) mcolor("`dots'"))       ///
           (lfit y`p' margin if treated  & abs(margin) < `h', lcolor("`fit'") lwidth(thick))  ///
           (lfit y`p' margin if !treated & abs(margin) < `h', lcolor("`fit'") lwidth(thick)), ///
        xline(0, lcolor("116 116 116") lpattern(dash)) legend(off)                            ///
        text(`place`p'' `textx`p'' "`est'" "Bandwidth = `=string(`h', "%4.2f")'", placement(e) ///
             justification(left) size(medium) box fcolor(white) lcolor(white) margin(vsmall)) ///
        ylabel(`ylabels', format(%4.2f) angle(0) grid glcolor("`grid'") labsize(medium))      ///
        yscale(range(`ymin' `ymax')) xscale(`reverse' range(-`h' `h'))                        ///
        xlabel(-`h' 0 "0" `h', format(%4.2f) labsize(medium))                                 ///
        xtitle("`xtitle'", size(medlarge) margin(t=2)) ytitle("`ytitle'", size(medlarge))     ///
        title("`title`p''", size(large) color(black) position(11) span margin(b=3))           ///
        graphregion(color(white)) plotregion(lstyle(none) margin(l=2 r=2 t=0 b=0)) name(panel`p', replace) nodraw
}
graph combine panel1 panel2, rows(1) iscale(1.35) graphregion(color(white)) xsize(7.5) ysize(3.3) ///
    note("Made-up data. Design after Akhtari, Moreira, and Trucco (2022), Figure 4.", size(small) color(gs8))
graph export "2022-06.png", width(1300) replace
graph export "2022-06.pdf", replace
