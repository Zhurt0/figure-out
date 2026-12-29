version 15
clear all
set seed 202601
* The made-up estimates of do/2026-01.do: t period, b estimate, lo and hi ends of the 95 percent interval
set obs 18
generate t  = _n - 8
generate b  = cond(t < 0, rnormal(0, .1), 1.5*(1 - exp(-(t + 1)/4)) + rnormal(0, .08))
generate se = .18 + .02*abs(t)
replace  b  = 0 if inlist(t, -7, -1)
generate lo = b - 1.96*se if !inlist(t, -7, -1)
generate hi = b + 1.96*se if !inlist(t, -7, -1)
* THE FIGURE
set scheme s1color
twoway (rcap lo hi t, lcolor("49 49 49") lwidth(medthick) msize(medium)) ///
    (scatter b t, msymbol(Oh) msize(large) mlwidth(medthick)             ///
        mcolor("49 49 49")),                                             ///
    legend(off) graphregion(color(white)) plotregion(lstyle(none))       ///
    yline(0, lcolor("145 145 145") lpattern(dash))                       ///
    xline(0, lcolor("145 145 145") lpattern(dash))
graph export "step4.png", width(1300) replace
