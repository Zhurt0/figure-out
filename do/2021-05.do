* =====================================================================
* 2021-05  Distribution at a threshold: binned dots and a fit on each side
* =====================================================================
* Design after Figure 9 of:
*   Zinovyeva, Natalia, and Maryna Tverdostup. 2021. "Gender Identity,
*   Coworking Spouses, and Relative Income within Households." American
*   Economic Journal: Applied Economics 13 (4): 258–284.
*   https://doi.org/10.1257/app.20180542
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202105

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per unit (person, couple, firm), with these:
*      x        the variable with the threshold, from 0 to 1
*      panel    1 or 2, the two kinds of units
*    Units exactly at the threshold are allowed; they are shown in and out.
*    Replace the made-up lines with:  use "your_units.dta", clear
* ---------------------------------------------------------------------
set obs 60000
generate panel = 1 + (_n > 30000)
generate x = cond(panel == 1, rbeta(2.2, 2.4), rbeta(1.6, 1.9))
* made up: in the second panel some units move from just below to above
replace x = .6 + .3*runiform()^2 if panel == 2 & x < .6 & runiform() < .4*exp(-(.6 - x)/.12)
replace x = .6 if runiform() < .0015

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local cut    .6                              // the threshold
local width  .02                              // width of a bin; the threshold must be a multiple of it
local bw     .08                              // bandwidth of the smooth lines
local xtitle "Running variable (share)"
local ytitle "Fraction of units"
label define panel 1 "Panel A. First kind of units" 2 "Panel B. Second kind of units", replace
local name_all  "All"
local name_excl = "Excluding " + string(`cut', "%3.1f")
local light  "116 190 234"
local dark   "63 99 124"
local xlabels "0(.1)1"                       // ticks of the x-axis: first(step)last
local xformat "%2.1f"                        // decimals of the labels of the x-axis
local ylabels "0(.01).05"                    // ticks of the y-axis: first(step)last
local yformat "%4.2f"                        // decimals of the labels of the y-axis

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
* count the units in each bin, with and without those at the threshold
label values panel panel
generate at_cut = abs(x - `cut') < 1e-6
generate bin = `width'*floor(x/`width' + 1e-4) + `width'/2
generate one = 1
collapse (sum) all = one at_cut, by(panel bin)
generate excl = all - at_cut
foreach v in all excl {
    bysort panel: egen total = total(`v')
    replace `v' = `v'/total
    drop total
}
local fit "degree(1) bwidth(`bw') lcolor("`dark'") lpattern(dash) lwidth(medthick)"
twoway (scatter all bin,  msymbol(O) msize(medlarge) mcolor("`light'"))                                       ///
       (scatter excl bin, msymbol(X) msize(small) mlwidth(medthick) mcolor("`dark'"))                         ///
       (lpoly excl bin if bin < `cut', `fit')                                                                 ///
       (lpoly excl bin if bin > `cut', `fit'),                                                                ///
    by(panel, iyaxes ixaxes iytitle ixtitle l1title("") b1title("") legend(position(6)) graphregion(color(white)) ///
        note("Made-up data. Design after Zinovyeva and Tverdostup (2021), Figure 9.", size(small) color(gs8))) ///
    subtitle(, position(11) nobox size(medlarge))                                                             ///
    xline(`cut', lcolor(black) lwidth(thin))                                                                  ///
    xlabel(`xlabels', format(`xformat') labsize(medium))                                                      ///
    ylabel(`ylabels', angle(0) format(`yformat') labsize(medium) grid gmin gmax glcolor("199 200 202"))       ///
    xtitle("`xtitle'", size(medlarge)) ytitle("`ytitle'", size(medlarge))                                     ///
    legend(order(1 "`name_all'" 2 "`name_excl'") rows(1) size(medium) region(lcolor(black)))                  ///
    plotregion(lstyle(none)) xsize(8) ysize(3.8)
graph export "2021-05.png", width(1300) replace
graph export "2021-05.pdf", replace
