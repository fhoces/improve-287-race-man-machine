# Tier 3, side result that decides nothing: the pair "24% rather than 60%" of the appendix. The authors publish no code
# or formula for it. Three readings were fixed before anything was run; each is run once.
d <- read.csv("out/b1_data.csv"); tb <- read.csv("out/tableB1.csv")
b <- tb$coef[tb$column == 3 & tb$term == "novelvar"]                 # log points x 100 per year, per unit of the share
cf <- function(x, ref) 100 * (sum(x$employment2015 * exp(-35 * b * (x$N - ref) / 100)) / sum(x$employment) - 1)
act <- function(x) 100 * (sum(x$employment2015) / sum(x$employment) - 1)
all <- transform(d, N = ifelse(is.na(novelvar), 0, novelvar)); s <- transform(d[!is.na(d$novelvar), ], N = novelvar)
r <- data.frame(reading = c("A: all 304 occupations, against a share of zero (no share counts as zero)",
                            "B: the 303 occupations with a share, against a share of zero",
                            "C: the 303 occupations, against the mean share"),
                actual = c(act(all), act(s), act(s)), counterfactual = c(cf(all, 0), cf(s, 0), cf(s, mean(s$N))))
r$part_explained <- 100 * (1 - r$counterfactual / r$actual)
r$rounds_to_60_and_24 <- round(r$actual) == 60 & round(r$counterfactual) == 24
sink("out/counterfactual.txt"); cat("Growth of total employment 1980 to 2015, percent. The authors print 60 and 24.\n"); print(r, digits = 4, right = FALSE)
cat("jobs added, millions:", (sum(d$employment2015) - sum(d$employment)) / 1e6, " mean share:", mean(s$N), "\n"); sink()
