capture confirm file config.do
if _rc == 601 {
    confirm file ../config.do
    cd ..
}
do config.do
set more off
use "data/ERCOT_Final.dta", clear
unab required : $totaldmg wind segmented hour month year dow monthyear tot_load fuelratio TempCelsius spp_wind spp_load load_h load_n load_s load_w day CREZ_voltmiles TempCelsius1-loadt_PrecipSQ31
confirm numeric variable `required'
assert inlist(segmented,0,1) if !missing(segmented)
*Base Regression - Table 2 in Text (columns 1-5)

reg $totaldmg wind segmented c.wind#i.segmented i.hour#i.month i.month#i.year i.dow, cl(monthyear)    
estimates store ercot1

reg $totaldmg wind segmented c.wind#i.segmented c.tot_load##c.tot_load c.fuelratio##c.fuelratio  i.hour#i.month i.month#i.year i.dow, cl(monthyear)
estimates store ercot2

reg $totaldmg wind segmented c.wind#i.segmented c.tot_load##c.tot_load c.fuelratio##c.fuelratio c.TempCelsius##c.TempCelsius c.spp_wind##c.spp_wind c.spp_load##c.spp_load i.hour#i.month i.month#i.year i.dow, cl(monthyear)
estimates store ercot3

reg $totaldmg wind segmented c.wind#i.segmented c.load_h##c.load_h c.load_n##c.load_n c.load_s##c.load_s c.load_w##c.load_w c.fuelratio##c.fuelratio c.TempCelsius##c.TempCelsius c.spp_wind##c.spp_wind c.spp_load##c.spp_load i.hour#i.month i.month#i.year i.dow, cl(monthyear)
estimates store ercot4

reg $totaldmg wind segmented c.wind#i.segmented c.load_h##c.load_h#i.segmented c.load_n##c.load_n#i.segmented c.load_s##c.load_s#i.segmented c.load_w##c.load_w#i.segmented c.fuelratio##c.fuelratio#i.segmented c.TempCelsius##c.TempCelsius#i.segmented c.spp_wind##c.spp_wind#i.segmented c.spp_load##c.spp_load#i.segmented i.hour#i.month#i.segmented i.month#i.year#i.segmented i.dow#i.segmented, cl(monthyear)
estimates store ercot5
* ERCOT lines 147-157 and 169-171. Keep station order for the instrument ranges.
gen d01 = 0
replace d01 = 1 if year==2011 & month==1 & day==1 & hour==0
forvalues j=1/31 {
    foreach x in TempCelsius WindDir WindSpd CloudCover onehrPrcp {
        confirm numeric variable `x'`j'
        gen crez_`x'`j' = CREZ_voltmiles*`x'`j'
    }
}
gen wind_seg = wind*segmented
* Exclude the initial hour only during selection.
ivlasso $totaldmg wind c.load_h##c.load_h c.load_n##c.load_n  c.load_s##c.load_s  c.load_w##c.load_w c.fuelratio##c.fuelratio c.TempCelsius##c.TempCelsius c.spp_wind##c.spp_wind c.spp_load##c.spp_load i.hour#i.month i.dow i.month#i.year i.hour#i.month i.dow i.month#i.year (wind_seg segmented= c.CREZ_voltmiles##c.CREZ_voltmiles c.CREZ_voltmiles#c.CREZ_voltmiles#c.CREZ_voltmiles c.CREZ_voltmiles#c.tot_load c.CREZ_voltmiles#c.wind TempCelsius1-loadt_PrecipSQ31 crez_TempCelsius1-crez_onehrPrcp31) if d01!=1, idstats first
global ivlist `=e(zselected)' 
display "Selected instruments: $ivlist"
ivreg2 $totaldmg wind (wind_seg segmented = $ivlist) c.load_h##c.load_h c.load_n##c.load_n  c.load_s##c.load_s  c.load_w##c.load_w c.fuelratio##c.fuelratio c.TempCelsius##c.TempCelsius c.spp_wind##c.spp_wind c.spp_load##c.spp_load i.hour#i.month i.dow i.month#i.year, cl(monthyear)
estimates store ercot6


