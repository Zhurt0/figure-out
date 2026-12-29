* =====================================================================
* 2023-01  Three panels of long trends: colour, dash and hollow marker per group
* =====================================================================
* Design after Figure 1 of:
*   Hanson, Gordon, Pia Orrenius, and Madeline Zavodny. 2023. "US Immigration
*   from Latin America in Historical Perspective." Journal of Economic
*   Perspectives 37 (1): 199–222.
*   https://doi.org/10.1257/jep.37.1.199
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202301

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per year, one variable per group (shares, 0 to 1):
*      year           census year or other date
*      a1 - a4        the groups of the first panel, later period
*      b1 - b4        the groups of the second panel, later period
*      c1 - c6        the groups of the third panel, earlier period
*    Replace this block with:  use "your_shares.dta", clear
* ---------------------------------------------------------------------
input year  a1   a2   a3   a4    b1   b2   b3   b4    c1   c2   c3   c4   c5   c6
      1860  .    .    .    .     .    .    .    .    .060 .011 .021 .003 .034 .001
      1870  .    .    .    .     .    .    .    .    .064 .018 .024 .006 .031 .001
      1880  .    .    .    .     .    .    .    .    .061 .027 .025 .011 .033 .002
      1890  .    .    .    .     .    .    .    .    .066 .035 .029 .014 .036 .004
      1900  .    .    .    .     .    .    .    .    .071 .046 .028 .017 .035 .007
      1910  .    .    .    .     .    .    .    .    .069 .052 .031 .016 .037 .011
      1920  .    .    .    .     .    .    .    .    .074 .055 .030 .019 .038 .010
      1930  .    .    .    .     .    .    .    .    .078 .059 .033 .021 .036 .013
      1970 .042 .021 .003 .012  .081 .015 .052 .006   .    .    .    .    .    .
      1980 .038 .022 .006 .013  .074 .021 .050 .010   .    .    .    .    .    .
      1990 .035 .025 .008 .012  .069 .030 .051 .011   .    .    .    .    .    .
      2000 .029 .026 .013 .015  .058 .036 .047 .015   .    .    .    .    .    .
      2010 .027 .031 .017 .014  .051 .043 .046 .019   .    .    .    .    .    .
      2020 .022 .034 .020 .013  .047 .055 .044 .024   .    .    .    .    .    .
end

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local ytitle  "Share of the population"
local title_a `""Panel A. Groups within one region," "1970–2020""'
local title_b `""Panel B. Large regions," "1970–2020""'
local title_c `""Panel C. An earlier period," "1860–1930""'
local names_a `"1 "Group A1" 2 "Group A2" 3 "Group A3" 4 "Group A4""'
local names_b `"1 "Region B1" 2 "Region B2" 3 "Region B3" 4 "Region B4""'
local names_c `"1 "Group C1" 2 "Group C2" 3 "Group C3" 4 "Group C4" 5 "Group C5" 6 "Group C6""'
* labels of the axes in each panel: first(step)last
local xlab_a  "1980(20)2020"
local xlab_b  "1980(20)2020"
local xlab_c  "1870(20)1930"
local ylab_a  "0(.01).05"
local ylab_b  "0(.02).1"
local ylab_c  "0(.02).1"
* colour, dash and marker of the first to the sixth line
local colours `" "35 31 32" "148 149 152" "0 157 225" "0 154 77" "210 107 157" "231 90 37" "'
local dashes  "solid solid shortdash _- dash _--"
local markers "Oh Sh Dh Th + X"

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
* "key" is a fourth graph without data: it holds only the legend of panel C
foreach p in a b c key {
    local v = cond("`p'" == "key", "c", "`p'")
    local n = cond("`v'" == "c", 6, 4)
    local lines
    forvalues g = 1/`n' {
        local col : word `g' of `colours'
        local das : word `g' of `dashes'
        local mar : word `g' of `markers'
        local lines `"`lines' (connected `v'`g' year if !missing(`v'`g') & "`p'" != "key","'
        local lines `"`lines' lcolor("`col'") lpattern(`das') lwidth(medthick)"'
        local lines `"`lines' msymbol(`mar') mcolor("`col'") msize(medlarge) mlwidth(medthick))"'
    }
    local box "cols(1) symxsize(14) keygap(2) rowgap(.6) size(medium) region(lcolor(black) lwidth(medthick))"
    local leg "legend(order(`names_`v'') position(6) `box')"
    if "`p'" == "c"   local leg "legend(off)"
    if "`p'" == "key" local leg "legend(order(`names_c') position(9) ring(0) `box') xscale(off) yscale(off)"
    local grid = cond("`p'" == "key", "nogrid", "grid gmin gmax")
    twoway `lines',                                                                          ///
        title(`title_`p'', position(11) span justification(left) size(medlarge) color(black) margin(b=3)) ///
        ytitle("`ytitle'", size(medlarge)) xtitle("") xlabel(`xlab_`v'', labsize(medium))    ///
        ylabel(`ylab_`v'', angle(0) labsize(medium) format(%4.2f) `grid' glcolor("199 200 202")) ///
        `leg' graphregion(color(white)) plotregion(lstyle(none)) xsize(3) ysize(3) name(`p', replace) nodraw
}
graph combine a b c key, cols(2) iscale(*.7) xsize(6) ysize(6.2) graphregion(color(white))  ///
    note("Made-up data. Design after Hanson, Orrenius, and Zavodny (2023), Figure 1.", size(vsmall) color(gs8))
graph export "2023-01.png", width(1300) replace
graph export "2023-01.pdf", replace
