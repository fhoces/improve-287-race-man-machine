# Tier 2. The occupation files of 1980 and 2015 from the IPUMS extract in the package.
# PREP = edit_census_data.do, RECODE = xpaths/recode_acs.do. Usage: Rscript R/02_occdata_from_ipums.R <package folder> [year ...]
a <- commandArgs(TRUE); pkg <- a[1]; years <- if (length(a) > 1) as.integer(a[-1]) else c(1980L, 2015L)
source("R/common.R")
big <- file.path(pkg, "raw_data/ipums_man_vs_machine_aer.dta")

# RECODE, line by line and in its order: each replace tests occ as the earlier ones left it.
recode_acs <- function(occ) {
  steps <- list(list(130, c(135,136,137)), list(200, 205), list(320, c(4465,430)), list(560, c(565,3930,3945,3955)),
    list(620, c(630,640,650)), list(6000, 6005), list(4960, c(726,4965)), list(720, c(2825,725,735,740,425)),
    list(1000, c(1005,1006,1107,1106,1007,1030,1050,1105)), list(1860, 1815), list(1960, c(1950,1965)),
    list(2020, c(2015,2016,2025)), list(2100, c(2105,2160,2145)), list(3130, c(3255,3256,3258)), list(3240, 3245),
    list(3410, c(3420,3535)), list(3650, c(3645,3646,3647,3648,3649,3655)), list(4550, c(9415,9050)),
    list(5930, c(5940,5165)), list(6350, c(6355,6540,6515,7315)), list(6760, 6765), list(7620, c(7630,7550)),
    list(8960, c(8965,8860,7855)), list(8230, c(8255,8256)))
  for (s in steps) occ[occ %in% s[[2]]] <- s[[1]]
  occ
}

# PREP lines 83 to 96. Stata counts a missing educd as larger than any number, hence the last line.
edyears <- function(e) {
  y <- numeric(length(e)); r <- function(lo, hi, v) y[!is.na(e) & e >= lo & e <= hi] <<- v
  r(10,17,2.5); r(20,26,6.5); r(30,30,9); r(40,40,10); r(50,50,11); r(60,65,12); r(70,71,13); r(80,90,14); r(100,101,16)
  y[is.na(e) | e >= 110] <- 18; y
}
btw <- function(x, lo, hi) as.numeric(!is.na(x) & x >= lo & x <= hi)

yr <- read_dta(big, col_select = "year")[[1]]; run <- rle(as.numeric(yr)); rm(yr)
stopifnot(!anyDuplicated(run$values))                       # one block of rows per year
blocks <- data.frame(year = run$values, n = run$lengths, skip = cumsum(run$lengths) - run$lengths); print(blocks)

for (y in years) {
  b <- blocks[blocks$year == y, ]
  d <- as.data.frame(zap_formats(zap_labels(read_dta(big, skip = b$skip, n_max = b$n,
         col_select = c("year","perwt","sex","age","hispan","bpld","racesing","educd","empstat","occ","ind1990")))))
  stopifnot(all(d$year == y), nrow(d) == b$n)
  cat("\n", y, "rows", nrow(d), " missing by column:", paste(names(d), colSums(is.na(d))), "\n")
  cat("weights whole:", all(d$perwt == round(d$perwt)), " zero or negative:", sum(d$perwt <= 0),
      " ages", range(d$age), " racesing values:", sort(unique(d$racesing)), "\n")
  d$employment <- as.numeric(!is.na(d$empstat) & d$empstat == 1)                     # PREP 37-38
  cat("employed, weighted, before the drop:", sum(d$perwt * d$employment), "\n")
  d$manufacturing <- btw(d$ind1990, 100, 392); d$primary <- btw(d$ind1990, 10, 50)   # PREP 60-62
  d$services <- btw(d$ind1990, 580, 932)
  d$edyears <- edyears(d$educd)                                                      # PREP 83-96
  d$foreigner <- btw(d$bpld, 15000, 95000); d$male <- as.numeric(d$sex %in% 1)       # PREP 105-107
  d$hispanic <- as.numeric(!(d$hispan %in% 0))                                       # PREP 109-110
  d$black <- as.numeric(d$racesing %in% 2 & d$hispan %in% 0)                         # PREP 112-137
  if (y >= 2010) d$occ <- recode_acs(d$occ)                                          # PREP 154-157
  xw <- rd(file.path(pkg, sprintf("xpaths/occ%s_occ1990dd.dta", if (y >= 2010) "2007" else y)))
  d$occ1990dd <- xw$occ1990dd[match(d$occ, xw$occ)]
  cat("person rows without a crosswalk match:", sum(is.na(d$occ1990dd)), "\n")
  stopifnot(!anyNA(d$occ1990dd))                                                     # assert(2 3)
  d <- d[!(d$occ1990dd %in% c(999, 991, 905)), ]                                     # PREP 160
  cat("rows kept:", nrow(d), "\n")
  d$g <- make_occ1990dd_acs(d$occ1990dd)
  # PREP 166-168: sum of employment and weighted means over every person kept, employed or not
  W <- rowsum(d$perwt, d$g); out <- data.frame(occ1990dd_acs = as.numeric(rownames(W)))
  out$employment <- rowsum(d$perwt * d$employment, d$g)[, 1]
  for (v in c("manufacturing","services","primary","age","foreigner","hispanic","black","male","edyears")) {
    stopifnot(!anyNA(d[[v]])); out[[v]] <- rowsum(d$perwt * d[[v]], d$g)[, 1] / W[, 1] }
  out$year <- y; write.csv(out, sprintf("out/occdata_%d.csv", y), row.names = FALSE)
  cat("groups:", nrow(out), " employment:", format(sum(out$employment), digits = 12), "\n"); rm(d); invisible(gc())
}
