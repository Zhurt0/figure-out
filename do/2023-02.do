* =====================================================================
* 2023-02  Paths around an event: two outcomes, seven groups, one legend
* =====================================================================
* Design after Figure 1 of:
*   Bertheau, Antoine, Edoardo Maria Acabbi, Cristina Barceló, Andreas Gulyas,
*   Stefano Lombardi, and Raffaele Saggio. 2023. "The Unequal Consequences of
*   Job Loss across Countries." American Economic Review: Insights 5 (3):
*   393–408.
*   https://doi.org/10.1257/aeri.20220006
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202302

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per group and period, with these variables:
*      g       group, 1 to 7
*      t       period relative to the event
*      y1, y2  the two outcomes, percent change since before the event
*    Replace this block with:  use "your_paths.dta", clear
* ---------------------------------------------------------------------
set obs 77
generate g  = ceil(_n/11)
generate t  = mod(_n - 1, 11) - 5
generate y1 = rnormal(0, .5) + cond(t >= 0, (18 - 5*g)*(1 - exp(-(t + 1)/2)), 0)
generate y2 = rnormal(0, .3) + cond(t >= 0, (4*g - 14)*exp(-t/3), 0)

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle  "Year relative to the event"
local title1  "First outcome"
local title2  "Second outcome"
local ytitle1 `" "Outcome 1 (percent change" "relative to before the event)" "'
local ytitle2 `" " " "Outcome 2 (percent)" "'       // a first, empty line keeps the panels level
local xlabels "-5(1)5"                       // labels of the x-axis: first(step)last
quietly summarize t
local xmin    = r(min) - .15                 // ends of the x-axis, a little beyond the data
local xmax    = r(max) + .15
* one entry per group: name, colour, marker, line pattern
local names   `" "Group 1" "Group 2" "Group 3" "Group 4" "Group 5" "Group 6" "Group 7" "'
local cols    `" "36 68 156" "116 116 180" "4 140 68" "164 204 124" "188 44 44" "244 76 36" "244 124 132" "'
local marks   "O D T O D S T"
local pats    "solid dash solid dash solid dash longdash"

* ---------------------------------------------------------------------
* 3. DRAW. The legend is a third, empty graph beside the lower panel.
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
generate none = .
foreach y in y1 y2 none {
    local `y'_plots ""
    forvalues g = 1/7 {
        local c : word `g' of `cols'
        local m : word `g' of `marks'
        local p : word `g' of `pats'
        local look lcolor("`c'") mcolor("`c'") msymbol(`m') lpattern(`p') lwidth(medthick) msize(large)
        local `y'_plots `"``y'_plots' (connected `y' t if g == `g', `look')"'
    }
}
local keys ""
forvalues g = 1/7 {
    local n : word `g' of `names'
    local keys `"`keys' `g' "`n'""'
}
forvalues k = 1/2 {
    twoway `y`k'_plots', xline(0, lcolor(black) lpattern(dash) lwidth(medthick))                ///
        ylabel(, angle(0) labsize(medlarge) grid glcolor("196 200 200") glpattern(solid))       ///
        xlabel(`xlabels', labsize(medlarge)) xscale(range(`xmin' `xmax')) legend(off)           ///
        xtitle("`xtitle'", size(medlarge)) ytitle(`ytitle`k'', size(medlarge))                  ///
        title("`title`k''", size(large) color(black) position(11) span)                         ///
        graphregion(color(white)) plotregion(lstyle(none)) name(p`k', replace) nodraw
}
twoway `none_plots', legend(order(`keys') cols(1) ring(0) position(0) size(medlarge)               ///
        region(lcolor(black))) xscale(off) yscale(off) ylabel(, nogrid) fxsize(27)              ///
    graphregion(color(white)) plotregion(lstyle(none)) name(key, replace) nodraw
graph combine p1 p2 key, cols(2) colfirst holes(3) iscale(.6) xsize(6.6) ysize(5.8)             ///
    graphregion(color(white)) imargin(small)                                                    ///
    note("Made-up data. Design after Bertheau et al. (2023), Figure 1.", size(vsmall) color(gs8))
graph export "2023-02.png", width(1300) replace
graph export "2023-02.pdf", replace
