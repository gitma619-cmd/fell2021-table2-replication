capture confirm file config.do
if _rc == 601 {
    confirm file ../config.do
    cd ..
}
do config.do
set more off
use "data/MISO_Final_short.dta", clear
unab required : $totaldmg wind segmented hour month year dow monthyear tot_load fuelratio spp_wind loadmw1-loadmw8 loadSouth loadIESO loadSPP loadPJM loadTVA TempCelsiusIN TempCelsiusMN TempCelsiusMI TempCelsiusMO TempCelsiusMT TempCelsiusND TempCelsiusWI
confirm numeric variable `required'
assert inlist(segmented,0,1) if !missing(segmented)
*Generate squared load terms
forvalues i = 1/8 {
gen loadmw_sq`i' = loadmw`i'^2
}
*Base Regressions - Table 2 in main text

reg $totaldmg wind segmented c.wind#i.segmented  i.hour#i.month i.month#i.year i.dow, cl(monthyear)
estimates store miso1

reg $totaldmg wind segmented c.wind#i.segmented c.tot_load##c.tot_load  c.fuelratio##c.fuelratio i.hour#i.month i.month#i.year i.dow spp_wind, cl(monthyear)
estimates store miso2


reg $totaldmg wind segmented c.wind#i.segmented c.tot_load##c.tot_load c.fuelratio##c.fuelratio ///
c.TempCelsiusIN##c.TempCelsiusIN c.TempCelsiusMN##c.TempCelsiusMN  c.TempCelsiusMI##c.TempCelsiusMI c.TempCelsiusMO##c.TempCelsiusMO  c.TempCelsiusMT##c.TempCelsiusMT c.TempCelsiusND##c.TempCelsiusND  c.TempCelsiusWI##c.TempCelsiusWI ///
c.loadIESO##c.loadIESO c.loadSPP##c.loadSPP c.loadPJM##c.loadPJM c.loadTVA##c.loadTVA ///
i.hour#i.month i.month#i.year i.dow c.spp_wind##c.spp_wind, cl(monthyear)
estimates store miso3


reg $totaldmg wind segmented c.wind#i.segmented loadmw1-loadmw8 loadmw_sq1-loadmw_sq8 c.loadSouth##c.loadSouth  c.fuelratio##c.fuelratio ///
c.TempCelsiusIN##c.TempCelsiusIN c.TempCelsiusMN##c.TempCelsiusMN  c.TempCelsiusMI##c.TempCelsiusMI c.TempCelsiusMO##c.TempCelsiusMO  c.TempCelsiusMT##c.TempCelsiusMT c.TempCelsiusND##c.TempCelsiusND  c.TempCelsiusWI##c.TempCelsiusWI ///
c.loadIESO##c.loadIESO c.loadSPP##c.loadSPP c.loadPJM##c.loadPJM c.loadTVA##c.loadTVA ///
i.hour#i.month i.month#i.year i.dow c.spp_wind##c.spp_wind, cl(monthyear)
estimates store miso4


reg $totaldmg wind segmented c.wind#i.segmented loadmw1-loadmw8 c.loadmw1#i.segmented c.loadmw2#i.segmented c.loadmw3#i.segmented c.loadmw4#i.segmented ///
c.loadmw5#i.segmented c.loadmw6#i.segmented c.loadmw7#i.segmented c.loadmw8#i.segmented loadmw_sq1-loadmw_sq8  c.loadmw_sq1#i.segmented c.loadmw_sq2#i.segmented ///
c.loadmw_sq3#i.segmented c.loadmw_sq4#i.segmented c.loadmw_sq5#i.segmented c.loadmw_sq6#i.segmented c.loadmw_sq7#i.segmented c.loadmw_sq8#i.segmented c.loadSouth##c.loadSouth#i.segmented /// 
c.fuelratio##c.fuelratio c.fuelratio#i.segmented c.fuelratio#c.fuelratio#i.segmented ///
c.TempCelsiusIN##c.TempCelsiusIN#i.segmented  c.TempCelsiusMI##c.TempCelsiusMI#i.segmented c.TempCelsiusMN##c.TempCelsiusMN#i.segmented c.TempCelsiusMO##c.TempCelsiusMO  c.TempCelsiusMT##c.TempCelsiusMT c.TempCelsiusND##c.TempCelsiusND c.TempCelsiusWI##c.TempCelsiusWI ///
c.loadSPP##c.loadSPP#i.segmented c.loadIESO##c.loadIESO#i.segmented  c.loadPJM##c.loadPJM#i.segmented  c.loadTVA##c.loadTVA#i.segmented   ///
i.hour#i.month#i.segmented i.month#i.year#i.segmented i.dow#i.segmented c.spp_wind##c.spp_wind#i.segmented, cl(monthyear)
estimates store miso5


