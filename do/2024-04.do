* =====================================================================
* 2024-04  Weekly series with grey blocks for two dated periods, broken line
* =====================================================================
* Design after Figure 4 of:
*   Ganong, Peter, Fiona Greig, Pascal Noel, Daniel M. Sullivan, and Joseph
*   Vavra. 2024. "Spending and Job-Finding Impacts of Expanded Unemployment
*   Benefits: Evidence from Administrative Micro Data." American Economic
*   Review 114 (9): 2898–2939.
*   https://doi.org/10.1257/aer.20220973
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202404

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per week, with these variables:
*      day   date of the week (daily date)
*      y     the outcome; missing in weeks that are left out,
*            so that the line is broken there
*    Replace this block with:  use "your_weeks.dta", clear
* ---------------------------------------------------------------------
set obs 58
generate day = td(05jan2022) + 7*(_n - 1)
format   day %td
generate y = 2.6 + rnormal(0, .15)
replace  y = 2.6 + 2.1*(1 - exp(-(day - td(20apr2022))/25)) + rnormal(0, .15) if inrange(day, td(20apr2022), td(31aug2022))
replace  y = 3.3 + rnormal(0, .15) if day > td(31aug2022)
replace  y = 4.1 + rnormal(0, .15) if day > td(01dec2022)
replace  y = .  if inrange(day, td(01dec2022), td(21dec2022))

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local ytitle `" "Outcome per week" "(percent)" "'
local start1 = td(20apr2022)                 // first block: start and end
local end1   = td(31aug2022)
local text1  `" "First" "programme" "in place" "'
local start2 = td(01dec2022)                 // second block: start and end
local end2   = td(15feb2023)
local text2  `" "Second" "programme" "in place" "'
local texty  1                               // height of the two texts
local textgap 5                              // days between the start of a block and its text
local bottom 0                               // lower end of the blocks and of the y-axis
local top    6.2                             // upper end of both
local ylabels "0(2)6"                        // ticks of the y-axis: lowest(step)highest
local month1 = tm(2022m2)                    // first month named under the x-axis
local month2 = tm(2023m2)                    // last one
local mstep  2                               // a name every so many months
local xmin = td(20dec2021)                   // ends of the x-axis, a little wider than the data
local xmax = td(15mar2023)
local line   "4 92 172"
local grid   "199 200 202"

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
*    The blocks are see-through, so the grid stays visible.
* ---------------------------------------------------------------------
local xl ""
forvalues m = `month1'(`mstep')`month2' {
    local d  = dofm(`m')
    local xl `"`xl' `d' "`=string(`d', "%tdMon_CCYY")'""'
}
local t1 = `start1' + `textgap'
local t2 = `start2' + `textgap'
twoway (scatteri `top' `start1' `top' `end1', recast(area) base(`bottom') color("0 0 0%11") lwidth(none))    ///
       (scatteri `top' `start2' `top' `end2', recast(area) base(`bottom') color("0 0 0%11") lwidth(none))    ///
       (connected y day, cmissing(n) lcolor("`line'") mcolor("`line'") lwidth(medthick)      ///
           msymbol(S) msize(medsmall)),                                                      ///
    text(`texty' `t1' `text1', placement(e) justification(left) size(medsmall))              ///
    text(`texty' `t2' `text2', placement(e) justification(left) size(medsmall))              ///
    xlabel(`xl', labsize(small)) ylabel(`ylabels', angle(0) labsize(medsmall) grid glcolor("`grid'") glwidth(medium)) ///
    yscale(range(`bottom' `top')) xscale(range(`xmin' `xmax'))                  ///
    xtitle("") ytitle(`ytitle', size(medsmall)) legend(off)                                  ///
    note("Made-up data. Design after Ganong et al. (2024), Figure 4.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none) margin(zero)) xsize(6.5) ysize(3.7) scale(1.15)
graph export "2024-04.png", width(1300) replace
graph export "2024-04.pdf", replace
