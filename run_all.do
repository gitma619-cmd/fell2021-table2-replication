* Run from the project root. Check data before replacing any results.
args mode
confirm file "code/prepare_data.py"
tempfile status
local python "python"
if c(os)!="Windows" local python "python3"
shell `python' code/prepare_data.py "`status'"
capture confirm file "`status'"
if _rc {
    display as error "Cannot run the data check. Verify Python 3 is on PATH and run python code/prepare_data.py for details."
    exit 601
}
type "`status'"
tempname report
file open `report' using "`status'", read text
file read `report' outcome
file close `report'
if "`outcome'"!="OK" exit 459
confirm file "data/ERCOT_Final.dta"
confirm file "data/MISO_Final_short.dta"
if "`mode'"=="check" exit
capture mkdir output

clear all
set more off
capture log close _all
log using "output/table2.log", text replace
display "Stata " c(stata_version) " " "MP=" c(MP) " " c(os)
set maxvar 20000
set matsize 10000

foreach cmd in ivlasso rlasso ivreg2 ranktest {
    which `cmd'
}

tempfile results
postfile t2 str5 panel byte column double(wind se_wind wind_congested se_wind_congested congested se_congested N r2 load se_load load2 se_load2 fuelratio se_fuelratio fuelratio2 se_fuelratio2) using "`results'"
do code/table2_miso.do
do code/table2_ercot.do
* Extract stored estimates with built-in Stata commands.
foreach region in miso ercot {
    local lastcol = cond("`region'"=="ercot",6,5)
    forvalues col=1/`lastcol' {
        estimates restore `region'`col'
        local term 1.segmented#c.wind
        if `col'==6 local term wind_seg
        display "`region' (`col') N=" e(N) " R2=" e(r2)
        foreach x in wind `term' segmented {
            display "`x' " _b[`x'] " (" _se[`x'] ")"
            assert _se[`x']>0 & _se[`x']<.
        }
        * Show controls only in columns where the journal reports them.
        local extra
        foreach z in tot_load c.tot_load#c.tot_load fuelratio c.fuelratio#c.fuelratio {
            local last = cond(strpos("`z'","load"),3,4)
            if inrange(`col',2,`last') local extra "`extra' (_b[`z']) (_se[`z'])"
            else local extra "`extra' (.) (.)"
        }
        post t2 ("`region'") (`col') (_b[wind]) (_se[wind]) (_b[`term']) (_se[`term']) (_b[segmented]) (_se[segmented]) (e(N)) (e(r2)) `extra'
    }
}
postclose t2
use "`results'", clear
isid panel column, sort
assert _N==11
foreach p in ercot miso {
    export delimited if panel=="`p'" using "output/table2_`p'.csv", replace
}
file open tex using "output/table2_replication.tex", write replace text
file write tex "\documentclass{article}" _n "\usepackage[margin=0.65in]{geometry}" _n "\usepackage{booktabs,graphicx}" _n "\begin{document}" _n "\begin{table}[p]\centering" _n "\setcounter{table}{1}" _n "\caption{Average Marginal Effect of Wind Generation on Environmental Damages}" _n "\resizebox{\linewidth}{!}{%" _n "\begin{tabular}{lrrrrrr}\toprule" _n
foreach p in ercot miso {
    local title "Panel A. ERCOT"
    if "`p'"=="miso" local title "Panel B. MISO"
    file write tex "\multicolumn{7}{l}{\textit{`title'}}\\" _n " & (1) & (2) & (3) & (4) & (5)"
    if "`p'"=="ercot" file write tex " & (6)"
    file write tex " \\\midrule" _n
    foreach v in wind se_wind wind_congested se_wind_congested congested se_congested load se_load load2 se_load2 fuelratio se_fuelratio fuelratio2 se_fuelratio2 N r2 {
        if "`v'"=="N" {
            local tail ""
            if "`p'"=="ercot" local tail " & Y"
            file write tex "Additional controls & N & N & Y & Y & Y`tail' \\" _n
            file write tex "Zonal load & N & N & N & Y & Y`tail' \\" _n
            if "`p'"=="ercot" local tail " & N"
            file write tex "Fully interacted & N & N & N & N & Y`tail' \\" _n
            if "`p'"=="ercot" file write tex "IV & N & N & N & N & N & Y \\" _n
        }
        local label ""
        if "`v'"=="load" local label "Load"
        if "`v'"=="load2" local label "Load\(^2\)"
        if "`v'"=="fuelratio" local label "Fuelratio"
        if "`v'"=="fuelratio2" local label "Fuelratio\(^2\)"
        if "`v'"=="wind" local label "Wind"
        if "`v'"=="wind_congested" local label "Wind \(\times\) Congested"
        if "`v'"=="congested" local label "Congested"
        if "`v'"=="N" local label "Observations"
        if "`v'"=="r2" local label "\(R^2\)"
        file write tex "`label'"
        forvalues i=1/11 {
            if panel[`i']!="`p'" continue
            local fmt %12.2f
            if inlist("`v'","N","congested","se_congested") local fmt %15.0fc
            if "`v'"=="r2" local fmt %9.3f
            if strpos("`v'","se_")==1 & abs(`v'[`i'])<10 local fmt %12.3f
            if "`v'"=="wind_congested" & abs(`v'[`i'])<10 local fmt %12.3f
            if strpos("`v'","fuelratio") local fmt %12.3e
            if strpos("`v'","load2") local fmt %12.6f
            local val = strtrim(string(`v'[`i'],"`fmt'"))
            if substr("`v'",1,3)=="se_" local val "(`val')"
            if missing(`v'[`i']) local val ""
            file write tex " & `val'"
        }
        file write tex " \\" _n
    }
    if "`p'"=="ercot" file write tex "\midrule" _n
}
file write tex "\bottomrule\end{tabular}}" _n "\par\smallskip\begin{minipage}{\linewidth}\footnotesize" _n "Notes. Outcome: total damage. Wind is in dollars per MWh. Standard errors clustered by month-year in parentheses. Columns (1)--(5) use OLS. ERCOT (6) uses IV with LASSO-selected instruments." _n "\end{minipage}\end{table}" _n "\end{document}" _n
file close tex
display "Table 2 complete"
log close



