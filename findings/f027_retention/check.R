source("R/panel.R")
# Track the 2013 cohort to any Delhi major-party ticket, including a move.
x$pid[fix & x$Constituency_No == 43] <- "AEDL102577"
x$pid[fix & x$Constituency_No == 44] <- "AEDL102588"
cohort <- merge(subset(x, Year == 2013), subset(d, Year == 2013),
  by.x = "Constituency_No", by.y = "w.acno"
)
cohort$returned <- cohort$pid %in% x$pid[x$Year == 2015]
returns <- aggregate(
  list(candidates = rep(1, nrow(cohort)), returned = cohort$returned),
  list(reserved = cohort$reswomen), sum
)
stopifnot(
  !anyDuplicated(cohort$pid), all(returns$candidates == c(2, 8, 6)),
  all(returns$returned == c(0, 3, 2))
)
repeat15 <- subset(x, Year == 2015 & Contested > 1 &
  Constituency_No %in% d$w.acno[d$Year == 2015])
repeat15$major2013 <- repeat15$pid %in% x$pid[x$Year == 2013]
stopifnot(nrow(repeat15) == 7, sum(repeat15$major2013) == 4)

outputs <- list(links = links, impact = impact, returns = returns, repeat15 = repeat15[c("Constituency_No", "Candidate", "Party", "Last_Party", "major2013")])
for (name in names(outputs)) write.csv(outputs[[name]], paste0("findings/f027_retention/results/", name, ".csv"), row.names = FALSE)
# The paper's retention interpretation requires a prior major-party ticket.
all_people <- read.csv("data/tcpd.csv")
maj <- subset(all_people, Poll_No == 0 & Party %in% c("AAP", "AAAP", "BJP", "INC"))
maj$pid[maj$pid == "AEDL101273"] <- "AEDL102577"
maj$pid[maj$pid == "AEDL101289"] <- "AEDL102588"
normalize <- function(p) ifelse(p == "AAAP", "AAP", p)
prev <- c("2008" = 2003, "2013" = 2008, "2015" = 2013, "2020" = 2015)
for (kind in c("ever_major", "last_major", "last_same_party")) {
  ok <- vapply(seq_len(nrow(x)), function(i) {
    prior <- maj$pid == x$pid[i] & maj$Year < x$Year[i]
    if (kind != "ever_major") prior <- prior & maj$Year == prev[as.character(x$Year[i])]
    if (kind == "last_same_party") prior <- prior & normalize(maj$Party) == normalize(x$Party[i])
    any(prior, na.rm = TRUE)
  }, logical(1))
  d[[kind]] <- as.integer(key(d$Year, d$w.acno) %in% key(x$Year, x$Constituency_No)[ok])
}
retention <- do.call(rbind, lapply(
  c("ever_major", "last_major", "last_same_party"),
  function(y) cbind(events = sum(d[[y]]), estimate(d, y, NULL))
))
print(retention)
write.csv(retention, "findings/f027_retention/results/retention.csv", row.names = FALSE)
different <- subset(d, last_major != last_same_party, select = c(w.acno, Year))
stopifnot(
  nrow(different) == 1, different$w.acno == "24", different$Year == "2020",
  all(retention$events == c(18, 14, 13))
)
switch <- subset(x, Year %in% c(2015, 2020) & Constituency_No == 24 &
  Candidate == "Krishna Tirath", select = c(Year, Constituency_No, Candidate, Party, pid))
stopifnot(nrow(switch) == 2, length(unique(switch$pid)) == 1)
write.csv(switch, "findings/f027_retention/results/switch.csv", row.names = FALSE)
