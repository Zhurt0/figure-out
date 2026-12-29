* =====================================================================
* 2024-03  Event study: circles on plain spikes, joint tests before and after
* =====================================================================
* Design after Figure 2 of:
*   Ash, Elliott, and W. Bentley MacLeod. 2024. "Mandatory Retirement for
*   Judges Improved the Performance of US State Supreme Courts." American
*   Economic Journal: Economic Policy 16 (1): 518–548.
*   https://doi.org/10.1257/pol.20210667
* If your figure follows this design, cite the paper.
* This code is our own, not the authors'. ALL NUMBERS BELOW ARE MADE UP:
* the picture shows how to draw the figure, not what the paper found.
* Runs as it is, in Stata 15 or later, without other files or commands.
* =====================================================================
version 15
clear all
set scheme s1color
set seed 202403

* ---------------------------------------------------------------------
* 1. YOUR DATA. One row per period, with these variables:
*      t       period relative to the reform
*      b, se   estimate and its standard error
*    The base period has b = 0 and se missing, so it gets no interval.
*    Replace this block with:  use "your_estimates.dta", clear
* ---------------------------------------------------------------------
set obs 17
generate t  = _n - 9
generate b  = rnormal(0, .04) - .25*(t >= 0) + .012*t*(t > 0)
generate se = .06 + .007*abs(t + 1) if t != -1
replace  b  = 0 if t == -1

* ---------------------------------------------------------------------
* 2. CHANGE THESE LINES
* ---------------------------------------------------------------------
local xtitle "Years before and after the reform"
local ytitle "Effect on the log outcome"
local blue   "4 76 164"                      // estimates and intervals
local ref    "92 92 92"                      // dashed lines
local grid   "199 200 202"
local base     -1                            // base period; the upright dashed line stands here
local ylabels  "-.6(.2).4"                   // ticks of the y-axis: lowest(step)highest
local yrange   "-.63 .43"                    // ends of the y-axis, a little wider than the ticks
local yformat  "%3.1f"                       // one decimal on the y-axis
local texty    .35                           // height of the two p-values
local textpre  -5                            // middle of the first p-value, on the x-axis
local textpost 4                             // and of the second
quietly summarize t                          // the x-axis follows from the data:
local xlabels "`r(min)'(1)`r(max)'"          // a tick for every period
local xrange  "`=r(min) - .4' `=r(max) + .4'" // and a little room at both ends
* p-values of the two joint tests. This takes the estimates as independent;
* with your own regression use -test- on the years before and after instead.
generate z2 = (b/se)^2
quietly summarize z2 if t < `base'
local pre = chi2tail(r(N), r(sum))
quietly summarize z2 if t > `base'
local post = chi2tail(r(N), r(sum))
foreach p in pre post {
    local `p' = cond(``p'' < .001, "< 0.001", "= " + string(``p'', "%5.3f"))
}

* ---------------------------------------------------------------------
* 3. DRAW
*    Leave this as it is, except for the note under the figure.
* ---------------------------------------------------------------------
generate lo = b - 1.96*se
generate hi = b + 1.96*se
twoway (rspike lo hi t, lcolor("`blue'") lwidth(vthick))                                     ///
       (scatter b t, msymbol(Oh) msize(large) mlwidth(thick) mcolor("`blue'")),              ///
    yline(0, lcolor("`ref'") lpattern(dash) lwidth(medthick))                                ///
    xline(`base', lcolor("`ref'") lpattern(dash) lwidth(medthick))                               ///
    text(`texty' `textpre' "Pre {it:p}-value `pre'") text(`texty' `textpost' "Post {it:p}-value `post'")         ///
    xlabel(`xlabels') ylabel(`ylabels', angle(0) format(`yformat') grid glcolor("`grid'") glwidth(medium)) ///
    xscale(range(`xrange')) yscale(range(`yrange')) xtitle("`xtitle'") ytitle("`ytitle'") legend(off) ///
    note("Made-up data. Design after Ash and MacLeod (2024), Figure 2.", size(vsmall) color(gs8)) ///
    graphregion(color(white)) plotregion(lstyle(none)) xsize(6.5) ysize(3.9)
graph export "2024-03.png", width(1300) replace
graph export "2024-03.pdf", replace
