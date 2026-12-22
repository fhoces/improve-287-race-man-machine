# Shared pieces. Each block names the lines of the authors' Stata file it translates.
# MAIN = "long&stacked_diff.do", ACS = xpaths/create_occ1990dd_acs.do
suppressPackageStartupMessages({ library(haven); library(sandwich); library(lmtest) })

rd <- function(path) as.data.frame(zap_formats(zap_labels(zap_label(read_dta(path)))))

# ACS lines 23 to 114: every replace tests occ1990dd, never the new variable, so the order does not matter.
make_occ1990dd_acs <- function(d) {
  to <- c("473"=475, "19"=22, "426"=427, "36"=427, "13"=22, "37"=22, "169"=166, "234"=178, "678"=208,
          "597"=563, "595"=575, "534"=575, "764"=779, "706"=684, "708"=684, "709"=684, "703"=684,
          "724"=684, "723"=684, "644"=684, "645"=719, "734"=679, "736"=679, "745"=669, "825"=824, "583"=579)
  hit <- match(as.character(d), names(to))
  ifelse(is.na(hit), d, to[hit])
}

# MAIN lines 28 to 42: Lin's new job titles of 1980, summed by occ1990dd_acs.
lin1980 <- function(pkg, verbose = TRUE) {
  lin <- rd(file.path(pkg, "raw_data/new1980-wk.dta"))
  xw  <- rd(file.path(pkg, "xpaths/occ1980_occ1990dd.dta"))
  stopifnot(!anyDuplicated(xw$occ))
  m <- merge(lin, xw, by = "occ", all.y = TRUE)              # keep(2 3)
  if (verbose) cat("Lin rows:", nrow(lin), " matched:", sum(lin$occ %in% xw$occ),
                   " duplicated occ in Lin:", anyDuplicated(lin$occ),
                   " crosswalk rows without Lin:", sum(!(xw$occ %in% lin$occ)), "\n")
  m$occ1990dd_acs <- make_occ1990dd_acs(m$occ1990dd)
  z <- function(x) sum(x, na.rm = TRUE)                       # collapse (sum): missing counts as 0
  out <- data.frame(occ1990dd_acs = sort(unique(m$occ1990dd_acs)))
  for (v in list(c("newbroad1980","new"), c("new1980","newmaster"), c("titles1980","dot77_titles")))
    out[[v[1]]] <- as.numeric(tapply(m[[v[2]]], m$occ1990dd_acs, z)[as.character(out$occ1990dd_acs)])
  out
}

# MAIN lines 84 to 94, 103, 118, 131, 133 and 143, year 1980 only.
b1_data <- function(o80, o15, lin) {
  stopifnot(nrow(o80) == 304, nrow(o15) == 304, setequal(o80$occ1990dd_acs, o15$occ1990dd_acs))
  d <- merge(o80, lin, by = "occ1990dd_acs", all.x = TRUE)     # keep(1 3)
  d$employment2015 <- o15$employment[match(d$occ1990dd_acs, o15$occ1990dd_acs)]
  d$logemp     <- 100 * log(d$employment)
  d$change_cum <- (100 * log(d$employment2015) - d$logemp) / 35
  ok <- !is.na(d$titles1980) & d$titles1980 != 0
  d$novelvar   <- ifelse(ok, d$new1980 / d$titles1980, NA)
  d$log_titles <- ifelse(ok, log(d$titles1980), NA)
  d
}

# MAIN lines 135 to 139 and 153 to 168.
specs <- local({
  size <- c("logemp", "log_titles"); demo <- c("male", "foreigner", "black", "hispanic", "age")
  sect <- c("manufacturing", "primary", "services")
  list(c1 = "novelvar", c2 = c("novelvar", size), c3 = c("novelvar", size, demo),
       c4 = c("novelvar", size, demo, "edyears"), c5 = c("novelvar", size, sect, demo))
})
table_b1 <- function(d) {
  one <- function(k) {
    f <- lm(reformulate(specs[[k]], "change_cum"), d)
    ct <- coeftest(f, vcov = vcovHC(f, type = "HC1"))[-1, , drop = FALSE]   # Stata's ", r"
    data.frame(column = as.integer(substr(k, 2, 2)), term = rownames(ct), coef = ct[, 1], se = ct[, 2],
               r2 = summary(f)$r.squared, n = nobs(f), row.names = NULL)
  }
  do.call(rbind, lapply(names(specs), one))
}
# Column 6 is Stata's rreg, which has no exact twin in R. Side note only: MASS::rlm, Huber then biweight.
side_col6 <- function(d) {
  f0 <- reformulate(specs$c5, "change_cum")
  h <- MASS::rlm(f0, d, psi = MASS::psi.huber, maxit = 200)
  b <- MASS::rlm(f0, d, psi = MASS::psi.bisquare, init = coef(h), maxit = 200)
  summary(b)$coefficients["novelvar", 1:2]
}
print_b1 <- function(tb, col6, file) {
  sink(file); on.exit(sink())
  cat("Table B1, columns 1 to 5: coefficient (HC1 standard error), R-squared, observations\n\n")
  for (k in 1:5) { x <- tb[tb$column == k, ]
    cat(sprintf("Column %d  R2 %.2f  N %d\n", k, x$r2[1], x$n[1]))
    cat(sprintf("  %-14s %9.3f (%.3f)\n", x$term, x$coef, x$se), sep = ""); cat("\n") }
  cat(sprintf("Side note, column 6, MASS::rlm in place of Stata's rreg (decides nothing): novelvar %.3f (%.3f)\n", col6[1], col6[2]))
}
