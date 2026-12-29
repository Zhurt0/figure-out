* =====================================================================
* 2023-04  Bubble scatter: names beside the points, key for size and colour
* =====================================================================
* Design after Figure 1 of:
*   Clausing, Kimberly A., and Catherine Wolfram. 2023. "Carbon Border
*   Adjustments, Climate Clubs, and Subsidy Races When Climate Policies Vary."
*   Journal of Economic Perspectives 37 (3): 137–162.
*   https://doi.org/10.1257/jep.37.3.137
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202304

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per unit, with these variables:
*      name     text beside the bubble
*      region   1 to 6, sets the colour
*      x, y     position;  share  sets the AREA of the bubble (percent)
*      clock    where the name stands: 12 above, 3 right, 6 below, 9 left
* ---------------------------------------------------------------------
input str10 name byte region double(x y share) byte clock
"Alder"    1 58  88  9.0  3
"Birch"    1 17  62  1.6 12
"Cedar"    1 71 112  2.4  3
"Dogwood"  1 90  34  0.5  6
"Elm"      1 36 128  0.2  3
"Fir"      2 27  30  2.0  3
"Ginkgo"   2 48  12  0.4  3
"Hazel"    3 12 104  0.3 12
"Ivy"      3 24  92  1.1 12
"Juniper"  3 33  71  3.0  3
"Kapok"    3 42  52  0.2 12
"Larch"    3 47  38  0.8  3
"Maple"    3 62  47  0.1  3
"Nutmeg"   3 66  61  0.3  3
"Oak"      3 78  70  1.4 12
"Pine"     3 84  88  0.2  3
"Quince"   3 92 118  0.1 12
"Rowan"    3 73  27  0.2 12
"Spruce"   4  8 137  0.3  3
"Teak"     5  9  18  2.2 12
"Umbrella" 5 80  14  4.0  3
"Vine"     5 57 134  0.7  3
"Willow"   6 36   6  0.5  9
"Yew"      6 64   5  0.2 12
"Zelkova"  6 87  56  0.4  3
end

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Share of the unit that is covered (percent)"
local ytitle "Level of the policy (dollars)"
local names  `""Region A" "Region B" "Region C" "Region D" "Region E" "Region F""'
local cols   `""204 28 100" "4 156 76" "4 76 164" "132 44 140" "36 28 36" "252 156 28""'
local keytitle `""{stSerif:Area of the bubble:}" "{stSerif:share of the total}" "{stSerif:that is covered}""'
local size   3.3                             // width of a bubble with share = 1
local shares "3 1 0.1"                       // three bubbles in the size key, largest first
local unit   "%"                             // written after them
local xlabels "0(10)100"                     // labels and grid of the x-axis: first(step)last
local ylabels "0(50)150"                     // labels and grid of the y-axis
local xmin   0                               // ends of the x-axis
local xmax   100
local ymin   -15                             // height of the x-axis, a little below the lowest bubble
local ymax   150                             // upper end of the y-axis

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
*    One layer per bubble, large ones first, so that the size is the same in
*    the plot and in the key. The keys lie below the x-axis, therefore that
*    axis is drawn as lines and text.
* ---------------------------------------------------------------------
local u = (`ymax' - `ymin')/165              // u and v are small steps down and to the right:
local v = (`xmax' - `xmin')/100              // with them the keys keep their place on any scale
gsort -share
generate label = "{stSerif:" + name + "}"        // stSerif: a font with serifs, as in the original
forvalues i = 1/`=_N' {
    local c : word `=region[`i']' of `cols'
    local m "mlabel(label) mlabposition(`=clock[`i']') mlabcolor("`c'") mlabsize(small) mlabgap(1)"
    local plots `"`plots' (scatter y x in `i', msymbol(O) msize(`=`size'*sqrt(share[`i'])') mcolor("`c'") mlwidth(none) `m')"'
}
numlist "`xlabels'"
foreach k in `r(numlist)' {
    local under `"`under' (pci `ymin' `k' `ymax' `k', lcolor("199 201 203"))"'
    local under `"`under' (pci `ymin' `k' `=`ymin' - 3*`u'' `k', lcolor(black))"'
    local txt   `"`txt' text(`=`ymin' - 8*`u'' `k' "{stSerif:`k'}", size(medsmall))"'
}
numlist "`ylabels'"
foreach k in `r(numlist)' {
    local ylab `"`ylab' `k' "{stSerif:`k'}""'
}
local foot = `ymin' - 58*`u'                  // size key: circles that touch at the bottom
local kx = `xmin' + 43*`v'
forvalues i = 1/3 {
    local s : word `i' of `shares'
    local r = `size'*4.3/3.3*`u'*sqrt(`s')    // radius of the bubble on the y-axis
    local e = `ymin' - real(word("37 48 61", `i'))*`u'
    local top = `foot' + cond(`i' == 3, 0, 2*`r')
    local key `"`key' (scatteri `=`foot' + `r'' `kx', msymbol(Oh) msize(`=`size'*sqrt(`s')') mcolor(black))"'
    local key `"`key' (pci `top' `kx' `e' `=`kx' + 5*`v'', lcolor(black) lpattern(shortdash))"'
    local txt `"`txt' text(`e' `=`kx' + 5.5*`v'' "{stSerif:`s'`unit'}", placement(e) size(small))"'
}
forvalues g = 1/6 {                          // colour key: two columns of three
    local c : word `g' of `cols'
    local n : word `g' of `names'
    local ky = `ymin' - (37 + 11*mod(`g' - 1, 3))*`u'
    local kx = `xmin' + cond(`g' <= 3, 63, 79)*`v'
    local key `"`key' (scatteri `ky' `kx', msymbol(O) msize(medlarge) mcolor("`c'"))"'
    local txt `"`txt' text(`ky' `=`kx' + 1.5*`v'' "{stSerif:`n'}", placement(e) size(small))"'
}
foreach box in "12 57" "60 95" {             // frames of the two keys
    local x1 = `xmin' + real(word("`box'", 1))*`v'
    local x2 = `xmin' + real(word("`box'", 2))*`v'
    local y1 = `ymin' - 30*`u'
    local y2 = `ymin' - 66*`u'
    local key `"`key' (scatteri `y1' `x1' `y1' `x2' `y2' `x2' `y2' `x1' `y1' `x1', recast(line) lcolor(black))"'
}
twoway `under' `plots' `key' (pci `ymin' `xmin' `ymin' `xmax', lcolor(black))                 ///
       (pci `ymin' `xmin' `ymax' `xmin', lcolor(black)),                                      ///
    `txt' text(`=`ymin' - 19*`u'' `=`xmin' + 50*`v'' "{stSerif:`xtitle'}", size(medium))      ///
    text(`=`ymin' - 48*`u'' `=`xmin' + 14*`v'' `keytitle', placement(e) justification(left) size(small)) ///
    ylabel(`ylab', angle(0) labsize(medsmall) grid glcolor("199 201 203"))                    ///
    yscale(noline range(`=`ymin' - 67*`u'' `ymax'))                                           ///
    xscale(off range(`xmin' `xmax')) ytitle("{stSerif:`ytitle'}", size(medium) placement(n)) legend(off) ///
    note("Made-up data. Design after Clausing and Wolfram (2023), Figure 1.", size(vsmall) color(gs8)) ///
    graphregion(color(white) margin(r=5)) plotregion(lstyle(none) margin(zero)) xsize(6.5) ysize(5.6)
graph export "2023-04.png", width(1300) replace
graph export "2023-04.pdf", replace
