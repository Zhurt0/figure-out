* =====================================================================
* 2023-07  Outcome along a dose, three groups, two panels, one legend
* =====================================================================
* Design after Figure 1 of:
*   Oh, Suanna. 2023. "Does Identity Affect Labor Supply?" American Economic
*   Review 113 (8): 2055–2083.
*   https://doi.org/10.1257/aer.20211826
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202307

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per panel, group and dose, with these variables:
*      panel   1 or 2;  g  group, 1 to 3;  dose  the x-variable
*      y       mean of the outcome;  lo, hi   ends of the 95 percent interval
*    Replace this block with:  use "your_means.dta", clear
* ---------------------------------------------------------------------
set obs 24
generate panel = ceil(_n/12)
generate g     = 1 + mod(ceil(_n/4) - 1, 3)
generate dose  = real(word("5 15 30 45", 1 + mod(_n - 1, 4)))
generate y     = cond(panel == 1, .25 + .13*g + .004*dose, .30 + .004*dose*(2*g - 3)) + rnormal(0, .01)
generate se    = .034 - .0003*dose + runiform(0, .006)
generate lo    = y - 1.96*se
generate hi    = y + 1.96*se

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Dose (minutes)"
local ytitle "Share with the outcome"
local panel1 "Setting 1"
local panel2 "Setting 2"
local xlabels "0(10)50"                      // labels of the x-axis: first(step)last
local ylabels `"0 "0" .2 "0.2" .4 "0.4" .6 "0.6" .8 "0.8" 1 "1""'     // labels of the y-axis: value "text"
local names  `" "Group 1" "Group 2" "Group 3" "'
local cols   `" "91 116 184" "41 164 73" "240 83 61" "'
local marks  "O T S"
local band   "224 225 226"                   // bands, the same grey for all groups

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
label define panel 1 "`panel1'" 2 "`panel2'"
label values panel panel
local bands ""
local lines ""
local keys  ""
forvalues k = 1/3 {
    local c : word `k' of `cols'
    local s : word `k' of `marks'
    local n : word `k' of `names'
    local bands `"`bands' (rarea lo hi dose if g == `k', color("`band'") fintensity(100) lwidth(none))"'
    local lines `"`lines' (connected y dose if g == `k', msymbol(`s') msize(large) color("`c'") lwidth(thick))"'
    local keys  `"`keys' `=`k' + 3' "`n'""'
}
* All bands come first, so that no band lies on a line
twoway `bands' `lines',                                                                                      ///
    by(panel, rows(1) iscale(*1.2) iyaxes ixaxes iytitle ixtitle imargin(medium)                             ///
        l1title("") b1title("") graphregion(color(white))                                                    ///
        legend(position(6)) note("Made-up data. Design after Oh (2023), Figure 1.",                          ///
            size(small) color(gs8)))                                                                         ///
    subtitle(, nobox size(large) margin(b=4))                                                                ///
    ylabel(`ylabels', angle(0) labsize(medlarge)                                                             ///
        grid gmin gmax glcolor("199 200 202") glpattern(solid) glwidth(medthick))                            ///
    xlabel(`xlabels', labsize(medlarge)) xtitle("`xtitle'", size(medlarge)) ytitle("`ytitle'", size(medlarge)) ///
    legend(order(`keys') rows(1) size(medlarge) symxsize(10) region(lcolor("35 31 32")))                     ///
    xscale(lwidth(medthick)) yscale(lwidth(medthick)) plotregion(lstyle(none)) xsize(8) ysize(3.8)
graph export "2023-07.png", width(1300) replace
graph export "2023-07.pdf", replace
