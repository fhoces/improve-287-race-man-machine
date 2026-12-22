# Improvement report: new job titles and employment growth

| | |
|---|---|
| Study | The Race between Man and Machine: Implications of Technology for Growth, Factor Shares, and Employment |
| Authors | Daron Acemoglu and Pascual Restrepo, 2018 |
| Version used | American Economic Review 108(6), https://doi.org/10.1257/aer.20160696, with its online appendix. The census score before was read on the working paper (NBER 22252, revised June 2017), whose table has other numbers |
| Census score before | 4 of 7: licensed software, needs Stata |
| Census score after | 7 of 7: Table B1 is reproduced from the person records in the authors' package; marks "our translation (Stata to R)" and "raw data as shipped by the authors". It follows from the census project's ruling of 20 November 2026 on raw files that authors ship |
| Date | 22 December 2026 |
| Done by | Claude Opus 5.6 (claude-opus-5-6); plan by Claude Fable 5.2; under the census project's improvement protocol |
| Cost | 2.60 dollars at API list prices: 1.25 for the code and its checks and 1.35 for the second check, both of 22 December |

## 1. Summary
The authors publish their data and code, and the code needs Stata, which is paid software. This repository translates to R the part that makes
Table B1, the paper's estimate of how new job titles relate to employment growth, and runs it from the Census and American Community Survey
records in their package. Every printed value of columns 1 to 5 comes out the same, including the baseline of 4.153 (standard error 1.143).

## 2. What the authors published
A package with five Stata scripts, a readme and all data for the table: an extract of 31,363,163 person records from IPUMS, Lin's counts of
new job titles, Dorn's occupation crosswalks, and the occupation files built from them. No log or result file. Two places hold it:

- openICPSR project 113138, https://doi.org/10.3886/E113138V1 (a copy was read on 20 November 2026).
- The data archive page of the first author at MIT, https://economics.mit.edu/people/faculty/daron-acemoglu/data-archive. The copy used here
  was fetched from there on 22 December 2026. It holds the same files, except for the licence file, which only openICPSR has.

Not opened: the supplementary zip on the journal's article page, and https://dspace.mit.edu/handle/1721.1/128856.

## 3. What was improved
- **Table B1 in R** (`R/common.R`, `R/01_tableB1.R`). The main script's lines for the 1980 to 2015 change: Lin's data by occupation, the
  growth rate, the share of new job titles, and the regressions of columns 1 to 5 with robust standard errors.
- **The occupation files in R** (`R/02_occdata_from_ipums.R`). The scripts that turn person records into 304 occupations, for 1980 and 2015,
  with the recoding of the newer survey codes. `R/03_compare.R` compares the result with the files the authors ship.
- **A check** (`R/05_check.R`, `published_tableB1.csv`) of every printed value of columns 1 to 5.
- **A side result** (`R/04_counterfactual.R`) on a claim in the text that no script of the package computes. See section 4.

## 4. How it was checked
Run by the implementing agent, then by a second agent on 22 December 2026 from a fresh copy of the code: every computed output file was the same,
byte for byte. The rows marked "second check" were added by that agent.

| Check | Result |
|---|---|
| Package: sizes, line counts and row counts against those recorded for the openICPSR copy | passed |
| Lin's 469 rows all match the crosswalk; 303 of 304 occupations have a share, as the appendix says | passed |
| Table B1, columns 1 to 5, from the authors' occupation files: 74 printed values | passed, all equal |
| Column 3, the baseline | 4.153 (1.143), printed 4.153 (1.143) |
| Column 1, no controls | 2.602 (1.264), printed 2.602 (1.264) |
| The run from the person records does not use the authors' occupation files (second check: run on a copy of the package without its `data` folder) | passed, the same files and the same Table B1 |
| The two lists of occupation recodes, read by script from the authors' Stata files and compared with ours (second check) | passed: 24 and 26 lines, all equal |
| The occupation files and Table B1 computed again in Python, with code written separately (second check) | passed: files equal to 12 digits, the 74 values equal, also in the single precision Stata uses |
| The significance stars of columns 1 to 5 (second check, recomputed from our values) | passed, all equal |
| Occupation files rebuilt from the person records, against the authors' files, 1980 and 2015 | passed: employment equal to the unit (93,785,100 and 143,863,873), the nine other variables of the table equal to 6 digits |
| Table B1 from the rebuilt files | passed, the same table |
| The check itself, with one printed value changed on purpose | it reports the difference, as it should |
| The text's claim that employment growth "would have been 24% rather than 60%" without the extra growth of occupations with new job titles | **miss** |

The 74 values are 32 coefficients, 32 standard errors, 5 R-squared and 5 counts, each compared at the digits printed. The script says 128 cells
because it repeats the R-squared and the count on every line of a column.

About the miss. The appendix gives no formula, and no script of the authors computes the pair. Total employment in the authors' own files grows by
53.4 percent, not 60. That is 50.1 million jobs, which agrees with the "50 million or so" of the article's introduction. Three readings
of the sentence were fixed in advance and each was run once. They give 36.0, 36.0 and 52.4 percent in place of 24
(`out/counterfactual.txt`). In the first two, new job titles go with about 33 percent of the growth, where the paper says about 60. The authors
may have used another formula. No further reading was tried. The pair does not decide the score: the census project ruled on 20 November 2026 that
the coefficient of column 3 decides and that the pair is a side check. The miss stands as a claim of the text that this repository does not reproduce.

## 5. What it does not do
- It does not run the authors' Stata code. The code here is a translation.
- It does not cover Table B2, Table B3, the figures, or the years 1990, 2000 and 2010.
- Column 6 (3.334, standard error 1.146) uses a Stata routine with no exact equivalent in R. A similar routine gives 3.326 (1.140). It is a side note
  and not a match.
- It does not download the person records from IPUMS again. It starts from the extract the authors ship. How they drew it, for example the limit to
  ages 17 to 65, is in no script and was not checked.
- It says nothing on the model, which is the main part of the paper, nor on whether new job titles cause employment growth.

## 6. Choices the paper does not state
All are in `out/choices.tsv`. The ones that matter:

- Column 3 decides the match, and the pair 24 and 60 does not (ruling of the census project, 20 November 2026). The authors call column 3 their
  baseline. Column 1 also matches.
- The appendix says workers aged 16 to 64. The extract holds ages 17 to 65 and no script filters on age. The code was followed.
- The authors' script drops three occupation codes that the appendix does not mention: no occupation reported, unemployed, and military. They hold
  1,635,040 of the 95,420,140 employed in 1980 and 528,001 of 144,391,874 in 2015. The code was followed.
- Averages by occupation cover everyone with that occupation in the records, employed or not, as in the authors' script. Employment counts only the
  employed.
- One of the 304 occupations, power plant operators, has no row in Lin's data and so no share. It leaves the regressions, as in the paper (303).
- The authors' extract counts as raw data (ruling of the census project, 20 November 2026).

## 7. How to get the data
Download the package from openICPSR (free, with a sign-in) or from the MIT page above, and unpack it (1.6 GB). Nothing else is needed. Nothing
of the package is in this repository: no person record, no file of the authors, and none of the tables that repeat their data row by row
(Lin's counts of new job titles by occupation and the merged occupation tables). The run writes those five tables into `out/`. They are not kept in
the repository, and `.gitignore` lists them. `input_sha256.txt` lists the files used.

## 8. How to run it
From the folder `improved/`. R 4.4.0 with haven 2.5.4, sandwich 3.1.1, lmtest 0.9.40 and MASS 7.3.60.2. About half a minute on a laptop, with 3 GB of memory.

```
bash run_all.sh <folder of the unpacked package>
```

The folder is the one that holds `data`, `raw_data` and `xpaths`. The last lines printed should say `different 0` twice.

To run only from the person records, without the authors' occupation files:

```
mkdir -p out
Rscript --vanilla R/02_occdata_from_ipums.R <folder of the unpacked package>
Rscript --vanilla R/01_tableB1.R <folder of the unpacked package> raw
```

## 9. Files
- `improved/R/`: the translation. Each block names the lines of the Stata script it comes from.
- `improved/out/`: Table B1 as we compute it (`tableB1.csv`, `tableB1.txt`, and the same from the rebuilt occupation files), the comparison of the
  occupation files (`compare_occdata.csv`), the side result (`counterfactual.txt`) and the choices (`choices.tsv`). The five tables written by the
  run that repeat the authors' data are not kept.
- `improved/published_tableB1.csv`: the printed values of columns 1 to 5. `improved/input_sha256.txt`: the authors' files used.
  `improved/run_all.sh`: runs everything.
- The authors' scripts are not copied here. They are in the package.
