library(clubSandwich)
load("data/wardac2023.RData")
d <- subset(wardac2, w.nwards == 4)
d$y <- d$everpriorfmaj
fit <- function(x, test, ac = NA, year = NA) {
  m <- lm(y ~ w.reswomen + factor(w.acno) + factor(Year), x)
  stopifnot(nrow(x) == nobs(m))
  data.frame(test, ac, year,
    n = nobs(m), events = sum(x$y),
    b = unname(coef(m)[2]), se = sqrt(vcovCR(m, cluster = x$w.acno, type = "CR0")[2, 2])
  )
}
stopifnot(nrow(d) == 229, sum(d$y) == 15, all(d$y <= d$femalemajcand))
base <- fit(d, "original")
# The slope changes by the residualized exposure divided by its squared
# length for each added event. Check that identity against full refits.
r <- residuals(lm(w.reswomen ~ factor(w.acno) + factor(Year), d))
delta <- r / sum(r^2)
flip <- function(i) {
  x <- d
  add <- 1 - 2 * x$y[i]
  x$y[i] <- x$y[i] + add
  z <- fit(x, if (add == 1) "add" else "remove", x$w.acno[i], x$Year[i])
  stopifnot(abs(z$b - base$b - add * delta[i]) < 1e-10)
  z
}
cases <- do.call(rbind, lapply(which(d$femalemajcand > 0), flip))
omit <- do.call(rbind, lapply(sort(unique(d$w.acno)), function(k) {
  fit(subset(d, w.acno != k), "omit", k)
}))
out <- rbind(base, cases, omit)
out$change <- out$b - base$b
stopifnot(sum(cases$test == "add") == 36, sum(cases$test == "remove") == 15)
write.csv(out, "findings/f013_influence/results/influence.csv", row.names = FALSE)
for (z in split(out, out$test)) {
  print(z[c(which.min(z$b), which.max(z$b)), ])
  print(c(n = nrow(z), positive = sum(z$b > 0), excludes_zero = sum(z$b > 1.96 * z$se)))
}
print(subset(out, ac == 44))
print(sum(abs(subset(out, test == "add")$change) >= abs(subset(out, ac == 44 & year == 2015)$change) - 1e-10))

tokas <- d
i <- which(tokas$w.acno == 44 & tokas$Year == 2015)
stopifnot(length(i) == 1, tokas$y[i] == 0)
tokas$y[i] <- 1
after <- do.call(rbind, lapply(sort(unique(tokas$w.acno)), function(k) {
  fit(subset(tokas, w.acno != k), "omit_after_tokas", k)
}))
stopifnot(
  nrow(after) == 68, nrow(omit) == 68,
  abs(after$b[after$ac == 44] - omit$b[omit$ac == 44]) < 1e-10
)
print(after[c(which.min(after$b), which.max(after$b)), ])
print(sum(after$b > 1.96 * after$se))
write.csv(after, "findings/f013_influence/results/influence_tokas.csv", row.names = FALSE)
