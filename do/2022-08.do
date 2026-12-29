* =====================================================================
* 2022-08  Two maps side by side: five grey classes, a line and named towns
* =====================================================================
* Design after Figure 3 of:
*   Cao, Yiming, and Shuo Chen. 2022. "Rebel on the Canal: Disrupted Trade
*   Access and Social Conflict in China, 1650–1911." American Economic Review
*   112 (5): 1555–1590.
*   https://doi.org/10.1257/aer.20201283
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202208

* ---------------------------------------------------------------------
* 1. YOUR DATA. Made-up districts on a crooked grid stand in for a real
*    boundary file. One row per corner of a district, with these variables:
*      id, corner   district, and order of its corners; the last row is empty
*      px, py       place of the corner
*      value1       the outcome before, value2 after
*    For a real map:  spshape2dta your_shapefile   (Stata 15) gives a file
*    with _ID, _X and _Y in the same form. Merge your values to it.
* ---------------------------------------------------------------------
matrix JX = .75*matuniform(60, 60)
matrix JY = .75*matuniform(60, 60)
set obs 456
generate id  = _n
generate col = mod(_n - 1, 19)
generate row = floor((_n - 1)/19)
generate mid = 9 + 1.5*sin(row/5) - .25*(row - 13)
keep if abs(col - mid) < 4.8 + cos(row/3) + .8*runiform()
generate near = exp(-abs(col - mid - 1.3*sin(row/3))/1.7)
generate value1 = max(0, 5*near*runiform() + .5*rnormal() - .1)
generate value2 = max(0, .3*value1 + .55*rnormal() - .1)
expand 10
bysort id: generate corner = _n
local dx "0 1 2 2 2 1 0 0 0"
local dy "0 0 0 1 2 2 2 1 0"
generate c  = 2*col + real(word("`dx'", corner))
generate r  = 2*row + real(word("`dy'", corner))
generate px = (c + JX[r + 1, c + 1])/2
generate py = (r + JY[r + 1, c + 1])/2
* The line and the towns, in the same file: lx, ly in order; towns at some points
local n = _N
set obs `=_N + 70'
generate ly = 22.5 - (_n - `n' - 1)*.3 if _n > `n'
generate lx = 9.5 + 1.5*sin(ly/5) - .25*(ly - 13) + 1.3*sin(ly/3) + .06*rnormal() if _n > `n'
generate town = ""
forvalues j = 1/7 {
    quietly replace town = "Town " + word("A B C D E F G", `j') in `=`n' + 1 + round(11.3*(`j' - 1))'
}

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local title1  "Before"
local title2  "After"
local cuts    "0 .5 1 2"                     // upper ends of the classes but the last
local names   `""0" "(0, 0.5]" "(0.5, 1]" "(1, 2]" "(2, 8]""'
local shades  `""white" "229 229 231" "209 210 212" "183 184 187" "157 158 162""'
local borders "120 121 125"
local line    "The new road"
local xmin    -2.8                           // ends of the picture on the x-axis; room for the legend on the left
local xmax    19
local gap     .7                             // from a town to its name, in units of the x-axis
local corner  7                              // corner of the legend, as on a clock: 1, 5, 7 or 11

* ---------------------------------------------------------------------
* 3. DRAW. One layer per class; each district is a closed area.
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
local box "placement(e) size(medium) box fcolor(white) lcolor(white) margin(tiny)"
forvalues p = 1/2 {
    generate class`p' = 1 if !missing(value`p')
    foreach c of local cuts {
        quietly replace class`p' = class`p' + 1 if value`p' > `c' & !missing(value`p')
    }
    local layers ""
    local keys ""
    forvalues k = 1/5 {
        local s : word `k' of `shades'
        local name : word `k' of `names'
        local look `"fcolor("`s'") fintensity(100) lcolor("`borders'") lwidth(medthin)"'
        local layers `"`layers' (area py px if class`p' == `k', nodropbase cmissing(n) `look')"'
        local keys `"`k' "`name'" `keys'"'
    }
    local towns ""
    forvalues i = 1/`=_N' {                  // names of the towns on white
        if town[`i'] != "" local towns `"`towns' text(`=ly[`i']' `=lx[`i'] + `gap'' "`=town[`i']'", `box')"'
    }
    twoway `layers' (line ly lx, lcolor("50 48 50") lwidth(vthick))                           ///
        (scatter ly lx if town != "", msymbol(O) msize(vlarge) mcolor(black)),                ///
        `towns'                                                                              ///
        legend(order(`keys' 6 "`line'") cols(1) position(`corner') ring(0) symxsize(6) rowgap(*.4) ///
               size(small) region(lcolor(black) fcolor(white)))                            ///
        title("`title`p''", size(large) color(black)) xscale(off range(`xmin' `xmax')) yscale(off) ///
        ylabel(, nogrid) xlabel(, nogrid) aspectratio(1.35)                                    ///
        graphregion(color(white) margin(zero)) plotregion(lstyle(none) margin(small)) name(map`p', replace) nodraw
}
graph combine map1 map2, rows(1) imargin(zero) graphregion(color(white)) xsize(6.5) ysize(5.2) ///
    note("Made-up data and made-up districts. Design after Cao and Chen (2022), Figure 3.", size(vsmall) color(gs8))
graph export "2022-08.png", width(1300) replace
graph export "2022-08.pdf", replace
