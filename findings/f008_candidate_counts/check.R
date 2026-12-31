source("R/votes.R")
# Independently count actual candidacies by removing the ballot option
# before grouping. Candidates outside the two recorded sex codes still count.
people <- subset(raw, Year >= 2008 & Poll_No == 0 & Party != "NOTA")
real <- aggregate(
  list(persons = people$Position),
  list(Year = people$Year, w.acno = people$Constituency_No), length
)
key <- function(x) paste(x$Year, x$w.acno)
persons <- real$persons[match(key(d), key(real))]
stopifnot(
  all(persons == d$candidates), all(d$ballots - persons == (d$Year != "2008")),
  all(d$femalemajcand_mod == (d$f_major > 0)),
  all(d$everpriorfmod == (d$everpriorf > 0))
)
denominators <- aggregate(
  list(
    contests = rep(1, nrow(d)), ballot_rows = d$ballots,
    candidates = persons, nota = d$ballots - persons, major_women = d$f_major
  ),
  list(year = d$Year), sum
)
write.csv(denominators, "findings/f008_candidate_counts/results/candidate_denominators.csv", row.names = FALSE)
