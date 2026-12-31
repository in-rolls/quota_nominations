read_one <- function(dir, name) {
  e <- new.env()
  vars <- setdiff(load(file.path(dir, name), envir = e), ".Random.seed")
  stopifnot(length(vars) == 1)
  as.data.frame(e[[vars]])
}
# Check candidate denominators and ranks against the election returns, before
# the manual career and caste merges. NOTA competes for ballot rank but
# cannot receive a nomination.
raw <- read.csv("data/deposit/1_RawData/TCPD_GE_Delhi_2020-2-23.csv")
x <- subset(raw, Year >= 2008 & Poll_No == 0)
stopifnot(!anyDuplicated(x[c("Year", "Constituency_No", "Position")]))
x$rank_candidate <- ave(ifelse(x$Party == "NOTA", Inf, x$Position), x$Constituency_No, x$Year, FUN = rank)
x$major <- x$Party %in% c("BJP", "INC", "AAP", "AAAP")
x$f <- x$Sex == "F"
x$votes_pct <- x$Votes * 100 / x$Valid_Votes
x$party <- ifelse(x$Party == "AAAP", "AAP", x$Party)
# Statewide male nominees of each party in that year provide an observed
# vote-share benchmark, conditional on the realized slate of female nominations.
m <- subset(x, major & Sex == "M")
bench <- aggregate(list(avg_votes = m$votes_pct), list(party = m$party, Year = m$Year), mean)
x <- merge(x, bench, by = c("party", "Year"), all.x = TRUE)
stopifnot(nrow(x) == 3240, !anyNA(x$avg_votes[x$major]))
r <- with(x, aggregate(
  data.frame(
    ballots = 1 + 0 * Votes, candidates = as.integer(Party != "NOTA"),
    f_major = as.integer(f & major), major_count = as.integer(major),
    votes_women = f * votes_pct,
    votes_major = f * major * votes_pct,
    votes_bench = ifelse(f & major, avg_votes, 0),
    top3_raw = as.integer(f & Position <= 3), top3_person = as.integer(f & rank_candidate <= 3),
    top5_raw = as.integer(f & Position <= 5), top5_person = as.integer(f & rank_candidate <= 5)
  ),
  list(w.acno = Constituency_No, Year = Year), sum
))
d <- merge(subset(read_one("data/deposit/2_ProcessedData", "wardac2023.RData"), w.nwards == 4), r, by = c("w.acno", "Year"))
stopifnot(
  nrow(d) == 229, all(d$femalemajcandper == 100 * d$f_major / d$ballots),
  all(d$femalevoteshare == round(d$votes_women, 2)),
  all(d$femaletop3cand == (d$top3_raw > 0)),
  all(d$femaletop5cand == d$top5_raw)
)
d$w.acno <- factor(d$w.acno)
d$Year <- factor(d$Year)
estimate <- function(name, y) {
  fit <- lm(y ~ w.reswomen + w.acno + Year, data = d)
  stopifnot(nobs(fit) == 229)
  se <- sqrt(clubSandwich::vcovCR(fit, cluster = d$w.acno, type = "CR0")[2, 2])
  data.frame(
    outcome = name, base = mean(y[d$w.reswomen == 1]),
    b = unname(coef(fit)[2]), se = se
  )
}
