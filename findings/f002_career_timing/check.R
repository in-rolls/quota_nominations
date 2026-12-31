source("R/careers.R")
samples <- list(all = p, open = subset(p, open), major = subset(p, major == 1), no_prior = subset(p, earlier == 0))
models <- do.call(rbind, lapply(names(samples), function(s) {
  do.call(rbind, lapply(c("contestmla", "later", "immediate", "next_major", "next_compatible"), function(y) {
    cbind(sample = s, fit(samples[[s]], y, NULL))
  }))
}))
print(models)
write.csv(models, "findings/f002_career_timing/results/career_windows.csv", row.names = FALSE)
counts <- aggregate(
  cbind(rows = rep(1, nrow(p)), p[c("contestmla", "earlier", "later", "immediate", "next_major")]),
  p[c("election", "women")], sum
)
write.csv(counts, "findings/f002_career_timing/results/career_counts.csv", row.names = FALSE)
print(counts)
# Cross-check the long join against the year columns in the original workbook.
matched <- as.matrix(h[paste0("Match", years)]) == "Yes"
matched[is.na(matched)] <- FALSE
last_year <- years[max.col(matched, ties.method = "last")]
next_year <- vapply(h$ElectionYear, function(year) {
  min(a$Year[a$Poll_No == 0 & a$Year > year])
}, numeric(1))
prior_only <- idx[last_year < h$ElectionYear]
stopifnot(
  all(rowSums(matched) > 0), length(prior_only) == 109,
  sum(m$election[prior_only] == 2017) == 73,
  all(p$later[idx] == (last_year > h$ElectionYear)),
  all(p$immediate[idx] == matched[cbind(seq_len(nrow(h)), match(next_year, years))]),
  all(p$immediate <= p$later), all(p$later <= p$contestmla)
)

# Hold each column's sample fixed across the three outcome definitions.
background <- c("highedu", "criminal", "highcases", "lntotalassets", "lnage")
complete <- subset(p, is.finite(lntotalassets) & is.finite(lnage))
complete <- complete[complete.cases(complete[background]), ]
table1 <- do.call(rbind, lapply(1:4, function(column) {
  x <- if (column <= 2) p else complete
  spec <- c(if (column > 2) background, if (column %% 2 == 0) "acno")
  do.call(rbind, lapply(c("contestmla", "later", "immediate"), function(y) {
    cbind(column, fit(x, y, spec))
  }))
}))
original <- subset(table1, y == "contestmla")
stopifnot(
  all(original$n == c(7530, 7530, 4108, 4108)),
  all(round(original$b, 3) == c(-.059, -.058, -.059, -.059))
)
write.csv(table1, "findings/f002_career_timing/results/table1_timing.csv", row.names = FALSE)
