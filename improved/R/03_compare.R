# Our occupation files against the ones the authors ship, on every variable of Table B1. Usage: Rscript R/03_compare.R <package folder>
pkg <- commandArgs(TRUE)[1]; source("R/common.R"); res <- NULL
for (y in c(1980, 2015)) {
  a <- rd(file.path(pkg, sprintf("data/occdata_%d.dta", y))); b <- read.csv(sprintf("out/occdata_%d.csv", y))
  cat(y, "same codes:", setequal(a$occ1990dd_acs, b$occ1990dd_acs), nrow(a), nrow(b), "\n"); b <- b[match(a$occ1990dd_acs, b$occ1990dd_acs), ]
  for (v in c("employment","manufacturing","primary","services","age","foreigner","hispanic","black","male","edyears")) {
    gap <- abs(a[[v]] - b[[v]]); rel <- ifelse(a[[v]] == 0, gap, gap / abs(a[[v]]))
    res <- rbind(res, data.frame(year = y, variable = v, max_gap = max(gap), max_relative_gap = max(rel), rows_off_6_digits = sum(rel > 5e-7)))
  }
}
print(res, digits = 3); write.csv(res, "out/compare_occdata.csv", row.names = FALSE)
if (any(res$rows_off_6_digits > 0)) cat("S2: a variable differs\n") else cat("all equal to 6 digits\n")
