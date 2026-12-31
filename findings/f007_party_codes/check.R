source("R/careers.R")
major_state <- l$Party %in% c("AAAP", "AAP", "INC", "BJP")
# Table A6 uses the following municipal cycle as its cutoff.
window <- soon | (l$yr == 2012 & l$y == 2015)
p$major_window <- flag(window & major_state)
p$major_without_aaap <- flag(window & l$Party %in% c("INC", "BJP", "AAP"))
print(with(p, table(major_without_aaap, majormla2)))
women <- subset(na.omit(p), women == 1 & is.finite(lntotalassets) & is.finite(lnage))
print(with(women, table(major_window, majormla2)))
changed <- subset(l, window & sex == "F" & Party == "AAAP" & !p$majormla2[i],
  select = c(yr, local, y, Candidate, Party)
)
stopifnot(
  setequal(changed$Candidate, c("Farhana Anjum", "a Dhanwati Chandela a")),
  all(women$major_window >= women$majormla2),
  sum(women$majormla2) == 10, sum(women$major_window) == 12
)
write.csv(changed, "findings/f007_party_codes/results/appendix_A6_tickets.csv", row.names = FALSE)
stopifnot(all(p$major_without_aaap == p$majormla2), nrow(women) == 972)
appendix <- do.call(rbind, lapply(c("majormla2", "major_window"), function(y) {
  mod <- lm(reformulate(c(
    "election", "acno", "major", "wardvotesper", "mov", "criminal",
    "highedu", "age", "lntotalassets", "muslim", "sccand", "obc"
  ), y), women)
  data.frame(y,
    n = nobs(mod), events = sum(women[[y]]), b = coef(mod)[["major"]],
    se = sqrt(vcovCR(mod, cluster = women$acno, type = "CR0")["major", "major"])
  )
}))
write.csv(appendix, "findings/f007_party_codes/results/career_A6.csv", row.names = FALSE)
print(appendix)
