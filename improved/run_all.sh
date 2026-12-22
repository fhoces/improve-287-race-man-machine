#!/bin/bash
# Usage: bash run_all.sh <folder of the authors' package, unpacked>. Writes to out/. About half a minute, 2 to 3 GB of memory.
set -euo pipefail
pkg="$1"; cd "$(dirname "$0")"; mkdir -p out
Rscript --vanilla R/01_tableB1.R "$pkg"                 # Table B1 from the occupation files the authors ship
Rscript --vanilla R/02_occdata_from_ipums.R "$pkg"      # the same occupation files from the IPUMS extract
Rscript --vanilla R/03_compare.R "$pkg"                 # ours against theirs
Rscript --vanilla R/01_tableB1.R "$pkg" raw             # Table B1 again, from our occupation files
Rscript --vanilla R/04_counterfactual.R                 # side result, decides nothing
Rscript --vanilla R/05_check.R                          # every printed cell of columns 1 to 5
