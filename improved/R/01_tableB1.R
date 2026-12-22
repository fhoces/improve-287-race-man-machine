# Tier 1. Table B1 from the occupation files the authors ship. Usage: Rscript R/01_tableB1.R <package folder>
# Tier 2 rerun: Rscript R/01_tableB1.R <package folder> raw   (uses out/occdata_YYYY.csv made by 02)
a <- commandArgs(TRUE); pkg <- a[1]; raw <- length(a) > 1 && a[2] == "raw"
source("R/common.R")
for (p in c("haven","sandwich","lmtest","MASS")) cat(p, as.character(packageVersion(p)), "\n"); cat(R.version.string, "\n")
lin <- lin1980(pkg); if (!raw) write.csv(lin, "out/lin1980.csv", row.names = FALSE)
cat("groups in lin1980:", nrow(lin), " with zero titles:", sum(lin$titles1980 == 0), "\n")
occ <- function(y) if (raw) read.csv(sprintf("out/occdata_%d.csv", y)) else rd(file.path(pkg, sprintf("data/occdata_%d.dta", y)))
d <- b1_data(occ(1980), occ(2015), lin)
s <- if (raw) "_from_raw" else ""
write.csv(d, sprintf("out/b1_data%s.csv", s), row.names = FALSE)
n <- sum(!is.na(d$novelvar)); cat("occupations:", nrow(d), " with a share:", n, " without:", d$occ1990dd_acs[is.na(d$novelvar)], "\n")
cat("employment 1980:", sum(d$employment), " 2015:", sum(d$employment2015), "\n")
if (n != 303) stop("S1: not 303 occupations with a share")
tb <- table_b1(d); write.csv(tb, sprintf("out/tableB1%s.csv", s), row.names = FALSE)
f <- sprintf("out/tableB1%s.txt", s); print_b1(tb, side_col6(d), f); cat(readLines(f), sep = "\n")
