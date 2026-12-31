library(clubSandwich)
a <- read.csv("data/tcpd.csv")
# Audit forward tracking symmetrically. Each proposed link repairs one transition.
winners <- subset(a, Poll_No == 0 & Year %in% c(2008, 2013, 2015) & Position == 1,
  select = c(Year, Constituency_No, Candidate, Sex, Party, pid, Recontest)
)
winners$following <- c("2008" = 2013, "2013" = 2015, "2015" = 2020)[as.character(winners$Year)]
a <- subset(a, Poll_No == 0)
winners$forward <- paste(winners$following, winners$pid) %in% paste(a$Year, a$pid)
pairs <- read.csv("findings/f003_winner_ids/winner_links.csv")
ii <- match(paste(pairs$year, pairs$from), paste(winners$Year, winners$pid))
jj <- match(paste(winners$following[ii], pairs$to), paste(a$Year, a$pid))
stopifnot(!anyNA(ii), !anyNA(jj), all(!winners$forward[ii]), all(winners$Sex[ii] == a$Sex[jj]))
winners$reviewed <- winners$forward
winners$reviewed[ii] <- TRUE
cross <- data.frame(winners[ii, c("Year", "Constituency_No", "Candidate", "Party")],
  next_year = a$Year[jj], next_ac = a$Constituency_No[jj],
  next_name = a$Candidate[jj], next_party = a$Party[jj]
)
write.csv(cross, "findings/f003_winner_ids/results/career_links.csv", row.names = FALSE)
print(cross)
winner_est <- function(y, sample = winners) {
  winners <- sample
  model <- lm(reformulate(c("I(Sex=='F')", "factor(Year)", "factor(Constituency_No)"), y), winners)
  data.frame(y,
    women = sum(winners[[y]][winners$Sex == "F"]), men = sum(winners[[y]][winners$Sex == "M"]),
    b = unname(coef(model)[2]), se = sqrt(vcovCR(model, cluster = winners$Constituency_No, type = "CR0")[2, 2])
  )
}
result <- do.call(rbind, lapply(c("Recontest", "forward", "reviewed"), winner_est))
write.csv(result, "findings/f003_winner_ids/results/career_winners.csv", row.names = FALSE)
print(result)

# The same person may stand in two seats. Two appearances on the same
# ballot, however, cannot represent a single candidate.
general <- subset(a, Year >= 2008 & Sex %in% c("F", "M"))
person_year <- paste(general$Year, general$pid)
duplicated_key <- duplicated(person_year) | duplicated(person_year, fromLast = TRUE)
collisions <- general[duplicated_key, c("Year", "Constituency_No", "Position", "Candidate", "Party", "pid")]
collisions$same_ballot <- ave(collisions$Constituency_No, collisions$Year, collisions$pid,
  FUN = function(x) length(unique(x))
) == 1
stopifnot(nrow(collisions) == 12, sum(collisions$same_ballot) == 6)
write.csv(collisions, "findings/f003_winner_ids/results/career_collisions.csv", row.names = FALSE)

# Use one-election links. A match in one year does not license renaming
# every occurrence of either ID across the whole state history.
stopifnot(
  !anyDuplicated(ii), !anyDuplicated(jj),
  all(pairs$source != ""), all(a$Year[jj] == winners$following[ii])
)
target <- winners$pid
target[ii] <- pairs$to
major_party <- function(x) ifelse(x == "AAAP", "AAP", x)
next_keys <- paste(a$Year, a$pid)
compare_links <- function(ids, version) {
  k <- paste(winners$following, ids)
  winners$any_ticket <- k %in% next_keys
  winners$major_ticket <- k %in% next_keys[major_party(a$Party) %in% c("BJP", "INC", "AAP")]
  winners$same_party <- paste(k, major_party(winners$Party)) %in% paste(next_keys, major_party(a$Party))
  winners$unambiguous <- winners$any_ticket & !k %in% next_keys[duplicated(next_keys)]
  stopifnot(all(winners$any_ticket == if (version == "original") winners$forward else winners$reviewed))
  do.call(rbind, lapply(
    c("any_ticket", "major_ticket", "same_party", "unambiguous"),
    function(y) cbind(version, winner_est(y, winners))
  ))
}
comparisons <- rbind(compare_links(winners$pid, "original"), compare_links(target, "reviewed"))
stopifnot(all(comparisons$women[5:7] == c(12, 11, 10)))
write.csv(comparisons, "findings/f003_winner_ids/results/career_ticket_types.csv", row.names = FALSE)
