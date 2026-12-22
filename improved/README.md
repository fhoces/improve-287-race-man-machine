# The race between man and machine (Acemoglu and Restrepo, 2018): Table B1 in R

The authors' code is in Stata. This folder holds our translation to R of the part that makes Table B1 of the online appendix, and the
checks of it. What was improved, how it was checked and what it does not do: see the report, [../IMPROVEMENT-REPORT.md](../IMPROVEMENT-REPORT.md).

## What each file does

- `R/common.R`: pieces shared by the scripts (Lin's new job titles by occupation, the merge, the regressions of columns 1 to 5). Each block
  names the lines of the authors' Stata file it translates.
- `R/01_tableB1.R`: Table B1 from the occupation files the authors ship. With `raw` as second argument, from the occupation files made by `R/02`.
- `R/02_occdata_from_ipums.R`: the occupation files of 1980 and 2015 made again from the person records in the authors' package.
- `R/03_compare.R`: our occupation files against the authors', variable by variable.
- `R/04_counterfactual.R`: a side result on the pair "24% rather than 60%" of the appendix. It decides nothing.
- `R/05_check.R` and `published_tableB1.csv`: every printed value of columns 1 to 5 against our output.
- `run_all.sh`: runs the six steps in order. `input_sha256.txt`: the authors' files used, by hash.
- `out/`: our tables and the list of choices the paper does not state (`choices.tsv`). The run also writes five tables that repeat the
  authors' data by occupation (`lin1980.csv`, `occdata_1980.csv`, `occdata_2015.csv`, `b1_data.csv`, `b1_data_from_raw.csv`). They are
  not in the repository.

## Running

```
bash run_all.sh <folder of the unpacked package>
```

The folder is the one that holds `data`, `raw_data` and `xpaths`. The package is not in this repository: see "Where to get the original
materials" in the top `README.md`. R 4.4.0 with haven, sandwich, lmtest and MASS. About half a minute, 3 GB of memory.
