source("R/votes.R")
# Keep both the number of women and the event of at least one.
ranks <- data.frame(
  year = d$Year, constituency = d$w.acno,
  count = d$top5_raw, any_woman = as.integer(d$top5_raw >= 1),
  count_people = d$top5_person, any_people = as.integer(d$top5_person >= 1)
)
stopifnot(
  sum(ranks$count == 2) == 11, all(ranks$any_woman[ranks$count == 2] == 1),
  all(ranks$any_woman %in% 0:1), all(ranks$any_people >= ranks$any_woman)
)
write.csv(subset(ranks, count > 1 | count != count_people),
  "findings/f009_top_five/results/top_five_changes.csv",
  row.names = FALSE
)
