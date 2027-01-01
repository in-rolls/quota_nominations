source("R/votes.R")

# Use ballot counts from the state returns to distinguish shares from flags.
outcomes <- c("everpriorfmod", "everpriorfper", "everpriorfmaj", "everpriorfmajper")
stopifnot(
  nrow(d) == 229, !anyNA(d[outcomes]), all(d$ballots > 0),
  all(d$everpriorfmod == (d$everpriorf > 0)),
  all(d$everpriorfmaj %in% 0:1),
  all(d$everpriorfper == 100 * d$everpriorf / d$ballots),
  all(d$everpriorfmajper == 100 * d$everpriorfmaj / d$ballots)
)
check <- function(y) {
  fit <- lm(y ~ w.reswomen + factor(w.acno) + factor(Year), data = d)
  c(distinct = length(unique(y)), maximum = max(y),
    baseline = mean(y[d$w.reswomen == 1]), estimate = unname(coef(fit)[2]))
}
results <- data.frame(column = 1:4, outcome = outcomes, t(vapply(d[outcomes], check, numeric(4))))
stopifnot(
  all(results$distinct == c(2, 16, 2, 11)),
  all(round(results$baseline, 3) == c(.088, .688, .011, .061)),
  all(round(results$estimate, 3) == c(.105, 1.035, .059, .730))
)
write.csv(results, "findings/f031_table_four_note/results/columns.csv", row.names = FALSE)
