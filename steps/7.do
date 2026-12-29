version 15
clear all
set seed 202601
* Made-up estimates: t period, b estimate, lo and hi ends of the 95 percent interval. Period -1 is the base period
set obs 17
generate t  = _n - 7
generate b  = cond(t < 0, rnormal(0, .1), 1.5*(1 - exp(-(t + 1)/4)) + rnormal(0, .08))
generate se = .18 + .02*abs(t)
replace  b  = 0 if t == -1
generate lo = b - 1.96*se if t != -1
generate hi = b + 1.96*se if t != -1
* THE FIGURE
set scheme s1color
twoway (rcap lo hi t, lcolor("49 49 49") lwidth(medthick) msize(medium)) ///
    (scatter b t, msymbol(Oh) msize(large) mlwidth(medthick)             ///
        mcolor("49 49 49")),                                             ///
    legend(off) graphregion(color(white)) plotregion(lstyle(none))       ///
    yline(0, lcolor("145 145 145") lpattern(dash))                       ///
    xline(0, lcolor("145 145 145") lpattern(dash))                       ///
    xlabel(-6 "-6" -5 "-5" -4 "-4" -3 "-3" -2 "-2" -1 "-1" 0 "0" ///
        1 "+1" 2 "+2" 3 "+3" 4 "+4" 5 "+5" 6 "+6" 7 "+7" 8 "+8"          ///
        9 "+9" 10 "+10", angle(45) labsize(small))                       ///
    ylabel(, angle(0) labsize(small) nogrid)                             ///
    xtitle("Years since the event")                                      ///
    ytitle("Effect on the outcome (percentage points)")                  ///
    text(-.4 10 "Average effect: 1.07", placement(w) size(small))        ///
    note("Made-up data. Design after Andersen, Colmsjö, Parise, and Peijnenburg (2026), Figure 1.", ///
        size(vsmall) color(gs8)) xsize(6.5) ysize(4.8)
graph export "step7.png", width(1300) replace
