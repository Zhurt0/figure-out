* =====================================================================
* 2023-06  Scatter of about a hundred units, each with its three-letter code
* =====================================================================
* Design after Figure 3 of:
*   Jedwab, Remi, Paul Romer, Asif M. Islam, and Roberto Samaniego. 2023.
*   "Human Capital Accumulation at Work: Estimates for the World and
*   Implications for Development." American Economic Journal: Macroeconomics
*   15 (3): 191–223.
*   https://doi.org/10.1257/mac.20210002
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 2023016

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per unit, with these variables:
*      code   short name, three letters
*      x, y   the two values
* ---------------------------------------------------------------------
local consonants "BCDFGHJKLMNPRSTVWZ"
set obs 90
generate code = substr("`consonants'", 1 + mod(_n, 18), 1) + substr("QXZ", 1 + floor((_n - 1)/36), 1) ///
              + substr("`consonants'", 1 + mod(7*_n + floor(_n/18), 18), 1)
generate x = 3 + 5*rbeta(2, 2)
generate y = 20 - 4*(x - 5.2)^2/3 + rnormal(0, 4.5)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Log of the first variable"
local ytitle "Second variable (percent)"
local ink    "36 28 36"
local xmin   2.7                             // ends of the x-axis: leave room for the codes beside the outer dots
local xmax   8.3
local width  .046                            // width of a code, as a share of the x-axis
local height .026                            // height of a code, as a share of the y-axis

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
*    First a place for each code: right of its dot, or else left, above or
*    below, whichever comes first without touching another dot or code. The
*    dots with most neighbours choose first.
* ---------------------------------------------------------------------
quietly summarize x
local w = `width'*(r(max) - r(min))
quietly summarize y
local h = `height'*(r(max) - r(min))
generate crowd = .
forvalues i = 1/`=_N' {
    quietly count if abs(x - x[`i']) < 2*`w' & abs(y - y[`i']) < 2*`h'
    quietly replace crowd = r(N) in `i'
}
gsort -crowd code
generate clock = 3
generate codex = .
generate codey = .
forvalues i = 1/`=_N' {
    foreach c in 3 9 12 6 2 10 4 8 {
        local cx = x[`i'] + `w'*cond(inlist(`c', 2, 3, 4), .8, cond(inlist(`c', 8, 9, 10), -.8, 0))
        local cy = y[`i'] + `h'*cond(inlist(`c', 10, 12, 2), 1.15, cond(inlist(`c', 4, 6, 8), -1.15, 0))
        quietly count if (abs(codex - `cx') < 1.05*`w' & abs(codey - `cy') < `h')                  ///
                       | (abs(x - `cx') < .8*`w' & abs(y - `cy') < .9*`h' & _n != `i')
        if r(N) == 0 {
            quietly replace clock = `c'  in `i'
            quietly replace codex = `cx' in `i'
            quietly replace codey = `cy' in `i'
            continue, break
        }
    }
}
quietly count if missing(codex)
display as text "Codes without a free place, to be set by hand: " r(N)
twoway (scatter y x, msymbol(O) msize(medsmall) mcolor("`ink'") mlabel(code) mlabvposition(clock) ///
            mlabcolor("`ink'") mlabsize(vsmall) mlabgap(.8)),                                 ///
    xscale(range(`xmin' `xmax')) ylabel(, angle(0) grid glcolor("199 201 203") glwidth(medium))   ///
    xtitle("`xtitle'", size(medlarge) margin(t=2)) ytitle("`ytitle'", size(medlarge)) legend(off) ///
    note("Made-up data. Design after Jedwab et al. (2023), Figure 3.",  ///
         size(vsmall) color(gs8))                                                             ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6.5) ysize(4.9)
graph export "2023-06.png", width(1300) replace
graph export "2023-06.pdf", replace
