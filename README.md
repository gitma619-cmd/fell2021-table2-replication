# ARE 202A | Replication of Table 2 in Fell, Kaffine, and Novan (2021)

**Jie Ma** · [Project repository](https://github.com/gitma619-cmd/fell2021-table2-replication) · [Replicated Table 2 (PDF)](output/table2_replication.pdf) · [Stata log](output/table2.log) · [Replication script](run_all.do)

This project reproduces all 11 specifications in Table 2 (p. 255) of Harrison Fell, Daniel T. Kaffine, and Kevin Novan (2021), [“Emissions, Transmission, and the Environmental Value of Renewable Energy,”](https://doi.org/10.1257/pol.20190258) *American Economic Journal: Economic Policy*, 13(2), 241–272. The table examines how transmission congestion changes the environmental benefits of wind generation in ERCOT and MISO.

## Main findings

In column (5), one additional MWh of wind generation is associated with a reduction in environmental damages of **$52.35 in ERCOT** and **$88.89 in MISO** when transmission is uncongested. Under congestion, the estimated reductions fall to **$40.00** and **$75.84**, respectively. These estimates use the sum of the unrounded Wind and Wind × Congested coefficients.

| Market and column | Wind | Wind × Congested | Observations | R² |
|---|---:|---:|---:|---:|
| Panel A · ERCOT (5), OLS | −52.35 (1.887) | 12.36 (2.263) | 43,824 | 0.919 |
| Panel A · ERCOT (6), IV | −54.65 (3.183) | 19.99 (8.599) | 43,823 | 0.915 |
| Panel B · MISO (5), OLS | −88.89 (4.731) | 13.06 (3.776) | 35,000 | 0.952 |

Coefficients are in dollars per MWh. Parentheses contain standard errors clustered by month and year jointly. The [ERCOT estimates](output/table2_ercot.csv) and [MISO estimates](output/table2_miso.csv) report every column at full precision.

## Comparison with the published table

Across all 11 columns, the coefficients on Wind, Wind × Congested, and Congested, their standard errors, and R² match the published values at the reported precision. Observation counts match in 10 of 11 columns.

- **ERCOT (6).** The paper reports 43,824 observations. Stata uses 43,823. Several selected instruments, including `CloudCover6` and `WindDir7`, are missing at midnight on January 1, 2011. The authors explicitly exclude this hour during instrument selection. The final IV regression has no explicit time restriction, but Stata drops the same hour because of the missing values.
- **MISO (3).** The coefficient on squared load is −0.0001500698, which rounds to −0.0002 at four decimal places. The paper reports −0.0001. The available files do not explain this last-digit difference.

## Estimation

The dependent variable is hourly environmental damages (`tot_d_elec`). Both panels include hour-by-month, month-by-year, and day-of-week fixed effects. Columns (1)–(5) use OLS. Each regression uses observations with complete data for its own specification.

- [Panel A · ERCOT](code/table2_ercot.do) introduces load, fuel prices, temperature, and neighboring-market conditions, then replaces aggregate load with four zonal loads. Column (5) interacts controls and fixed effects with congestion.
- [Panel B · MISO](code/table2_miso.do) includes SPP wind from column (2) onward. Columns (4) and (5) use eight zonal loads, their squares, and southern load. Following the authors’ code, column (5) interacts temperature terms for Indiana, Michigan, and Minnesota with congestion. The other four state temperature controls enter without those interactions.
- **ERCOT (6)** treats Congested and Wind × Congested as endogenous. The script uses `ivlasso` to select instruments from weather and transmission variables, then passes the selected instruments to `ivreg2` for two-stage least squares. Stata flags unidentified coefficients in two intermediate fits. In the final fit, the estimated covariance matrix of the moment conditions lacks full rank. Stata therefore omits the overidentification statistic and advises caution in interpreting the IV standard errors and model tests.

## Reproduction instructions

### 1. Obtain the data

The analysis uses the authors’ prepared datasets from the [AEA Data and Code Repository, openICPSR 119513 V1](https://doi.org/10.3886/E119513V1). The datasets are excluded from Git. The driver looks for missing files in the [latest public Release](https://github.com/gitma619-cmd/fell2021-table2-replication/releases/latest) of this project. **No data Release was available at the time of writing.** Until redistribution rights are confirmed and the files are published, place authorized copies in the following locations before running Stata.

```text
data/ERCOT_Final.dta
data/MISO_Final_short.dta
```

The separate MISO weather file is unnecessary for Table 2. The [data preparation script](code/prepare_data.py) verifies both SHA-256 checksums before estimation. It reuses verified local files and saves a downloaded file only after its checksum matches. An unavailable asset or checksum mismatch stops the run before estimation. The local run reproduced the submitted CSV and LaTeX files exactly. Automatic retrieval from a live Release has not been independently tested.

### 2. Set up the software

The replication was run on Windows using StataNow/MP 19.5. The driver sets `maxvar` to 20,000. The data check requires Python 3.8 or later on the system path as `python` on Windows or `python3` on macOS and Linux. It uses only the Python standard library.

Install any missing Stata packages once.

```stata
ssc install pdslasso
ssc install lassopack
ssc install ivreg2
ssc install ranktest
```

### 3. Run the analysis

In a fresh Stata session, change the path below to the directory containing [run_all.do](run_all.do). All other paths are relative.

```stata
cd "path/to/Table2_Replication"
do run_all.do check
do run_all.do
```

The optional first run checks the inputs without changing the outputs. The full run repeats the check, clears memory, estimates both panels, and replaces the two CSV files, [LaTeX table](output/table2_replication.tex), and [execution log](output/table2.log). Instrument selection may take several minutes. The log records `Table 2 complete` on success. Compile the LaTeX file separately to regenerate the PDF.

