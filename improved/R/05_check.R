# Every printed cell of Table B1, columns 1 to 5 (online appendix, printed page B-3), against out/tableB1*.csv.
# Prints one line per file and stops with an error when a cell differs in its printed digits.
p <- read.csv("published_tableB1.csv"); bad <- 0
for (f in c("out/tableB1.csv", "out/tableB1_from_raw.csv")) {
  o <- read.csv(f); m <- merge(p, o, by = c("column", "term"), all = TRUE, suffixes = c("_pub", ""))
  if (anyNA(m)) stop("cells missing in ", f)
  g <- cbind(coef = sprintf("%.3f", m$coef) != sprintf("%.3f", m$coef_pub), se = sprintf("%.3f", m$se) != sprintf("%.3f", m$se_pub),
             r2 = sprintf("%.2f", m$r2) != sprintf("%.2f", m$r2_pub), n = m$n != m$n_pub)
  cat(f, ": rows", nrow(m), " cells compared", length(g), " different", sum(g), "\n"); bad <- bad + sum(g)
}
if (bad) quit(status = 1)
