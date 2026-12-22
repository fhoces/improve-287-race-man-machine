# Improvement of "The Race between Man and Machine: Implications of Technology for Growth, Factor Shares, and Employment" (Acemoglu and Restrepo)

American Economic Review 108(6), 2018, pp. 1488 to 1542.

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

This repository holds one improvement made by the census of quantitative analyses of AI and the US economy: the part of the authors' Stata code
that makes Table B1 of the online appendix, translated to R and checked value by value against the printed table. Everything is in `improved/`.
It holds none of the authors' materials and none of their data.

## Where to get the original materials

- **The paper**: https://doi.org/10.1257/aer.20160696 (American Economic Review). The working paper is NBER 22252,
  https://www.nber.org/papers/w22252. The online appendix, with Table B1, is on the journal's article page.
- **The authors' package** (Stata scripts, readme, and the data for the table, 1.6 GB): openICPSR project 113138,
  https://www.openicpsr.org/openicpsr/project/113138 (doi https://doi.org/10.3886/E113138V1, free sign-in). The same files are in the Dropbox
  folder linked as "Replication Files" on the data archive page of the first author,
  https://economics.mit.edu/people/faculty/daron-acemoglu/data-archive.
- **The person records** (an IPUMS extract of the Census and the American Community Survey, 1980 to 2015) and Lin's counts of new job titles
  are inside that package. We do not download anything from IPUMS.

## Running

R 4.4.0 with haven, sandwich, lmtest and MASS. Unpack the package, then from `improved/`:

    bash run_all.sh <folder of the unpacked package>           # all steps, about half a minute
    Rscript --vanilla R/05_check.R                              # the 74 printed values against ours

The last lines of `run_all.sh` say `different 0` twice. Details in `improved/README.md`.
