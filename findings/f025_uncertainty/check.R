# Compare inference conventions on identical observations within each sample.
library(clubSandwich)
load("data/wardac2023.RData")
panel <- read.csv("data/Municipal_TurnoutMappingResData.csv")
panel$size <- 1
panel$cycle <- panel$election
state <- transform(wardac2, cycle = c(
  "2008" = 2007, "2013" = 2012, "2015" = 2012, "2020" = 2017
)[as.character(Year)])

make_panel <- function(wards) {
  totals <- aggregate(cbind(size, reswomen, resSC) ~ acno + cycle, wards, sum)
  p <- merge(state, totals, by.x = c("w.acno", "cycle"), by.y = c("acno", "cycle"))
  stopifnot(nrow(p) == 272)
  subset(p, size == 4)
}
published <- make_panel(panel)
panel$acno[panel$wardno == "212" & panel$cycle %in% c(2007, 2012)] <- 55
expanded <- make_panel(panel)
stopifnot(nrow(published) == 229, nrow(expanded) == 235)

inference <- function(p) {
  m <- lm(femalemajcand_mod ~ reswomen + factor(w.acno) + factor(Year), data = p)
  n <- nobs(m)
  g <- length(unique(p$w.acno))
  b <- unname(coef(m)["reswomen"])
  se0 <- sqrt(vcovCR(m, cluster = p$w.acno, type = "CR0")[2, 2])
  se1 <- sqrt(vcovCR(m, cluster = p$w.acno, type = "CR1S")[2, 2])
  t2 <- coef_test(m, vcov = "CR2", cluster = p$w.acno, coefs = 2)
  stopifnot(
    g == 68, m$rank == 72, n == nrow(p),
    isTRUE(all.equal(se1, se0 * sqrt(g / (g - 1) * (n - 1) / (n - m$rank))))
  )
  se <- c(se0, se0, se1, t2$SE)
  df <- c(Inf, g - 1, g - 1, t2$df_Satt)
  width <- qt(.975, df) * se
  data.frame(n,
    method = c("CR0 normal", "CR0 t", "CR1S t", "CR2 Satterthwaite"),
    b, se, df, p = 2 * pt(-abs(b / se), df), lower = b - width, upper = b + width
  )
}
tests <- rbind(inference(published), inference(expanded))
stopifnot(
  abs(tests$p[7] - .0922837166109235) < 1e-10,
  abs(tests$b[7] - .10050691376031416) < 1e-10
)
print(tests)
write.csv(tests, "findings/f025_uncertainty/results/table3_inference.csv", row.names = FALSE)

# Optional external check. Read only CSV members, never execute archive scripts.
args <- commandArgs(trailingOnly = TRUE)
if (length(args)) {
  member <- function(name) read.csv(unz(args[1], name))
  align <- function(a, b) {
    idx <- match(a, b)
    stopifnot(!anyDuplicated(a), !anyDuplicated(b), length(a) == length(b), !anyNA(idx))
    idx
  }
  for (yr in c(2012, 2017)) {
    w <- subset(panel, cycle == yr)
    r <- member(paste0("ward", yr, ".csv"))
    j <- align(w$wardno, r$ward)
    stopifnot(
      nrow(w) == 272, all(w$acno == r$ac_no[j]),
      all(w$resSC == as.logical(r$sc[j])), all(w$reswomen == as.logical(r$women[j]))
    )
    message(yr, " matched all 272 ward assignments")
  }
  z <- member("independent_assembly_outcomes.csv")
  j <- align(paste(expanded$Year, expanded$w.acno), paste(z$year, z$ac_no))
  stopifnot(
    all(expanded$reswomen == z$women[j]), all(expanded$resSC == z$sc[j]),
    all(expanded$size == z$wards[j]), all(expanded$femalemajcand_mod == z$any_f_major[j])
  )
  message("Matched all 235 constituency-election records for Table 3 column 1")
}
