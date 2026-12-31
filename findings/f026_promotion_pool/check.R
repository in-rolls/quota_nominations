source("R/careers.R")
# Count candidates from the immediately preceding municipal election. Each
# 2012 candidacy is exposed to two subsequent Assembly elections.
load("data/wardac2023.RData")
d <- subset(wardac2, w.nwards == 4)
d$cycle <- c("2008" = 2007, "2013" = 2012, "2015" = 2012, "2020" = 2017)[as.character(d$Year)]
make_pool <- function(pop) {
  pool <- lapply(seq_len(nrow(d)), function(j) {
    ids <- which(m$election == d$cycle[j] & m$acno == d$w.acno[j] & pop)
    selected <- unique(l$i[l$y == d$Year[j] & l$Party %in% c("AAAP", "AAP", "INC", "BJP")])
    c(eligible = length(ids), tickets = sum(ids %in% selected))
  })
  cbind(d[c("Year", "w.acno", "w.reswomen", "everpriorfmaj")], as.data.frame(do.call(rbind, pool)))
}
pool <- make_pool(p$women == 1)
stopifnot(all(pool$eligible > 0))
pool$rate <- pool$tickets / pool$eligible
pool$older <- pool$everpriorfmaj - pool$tickets
stopifnot(all(pool$older >= 0))
g <- aggregate(cbind(eligible, tickets, older) ~ w.reswomen, pool, sum)
g$rate <- g$tickets / g$eligible
write.csv(g, "findings/f026_promotion_pool/results/career_pool.csv", row.names = FALSE)
print(g)
pool_fit <- function(y, weights) {
  frame <- transform(pool, weight = weights)
  model <- lm(reformulate(c("w.reswomen", "factor(Year)", "factor(w.acno)"), y),
    data = frame, weights = weight
  )
  data.frame(y,
    weight = if (length(unique(weights)) > 1) "candidate" else "constituency",
    b = unname(coef(model)[2]), se = sqrt(vcovCR(model, cluster = pool$w.acno, type = "CR0")[2, 2])
  )
}
sens <- rbind(do.call(rbind, lapply(
  c("everpriorfmaj", "tickets", "older", "eligible", "rate"),
  function(y) pool_fit(y, rep(1, nrow(pool)))
)), pool_fit("rate", pool$eligible))
print(sens)
write.csv(sens, "findings/f026_promotion_pool/results/career_pool_models.csv", row.names = FALSE)
print(subset(pool, older > 0))

a <- subset(a, Poll_No == 0)
# Search across boundaries. A name match alone is insufficient evidence.
clean <- function(z) gsub("[^a-z]", "", sub("^(ms|dr|smt|mrs)[. ]+", "", tolower(z)))
v <- subset(a, Sex == "F" & Party %in% c("AAAP", "AAP", "INC", "BJP") & Year >= 2008)
v$key <- clean(v$Candidate)
m$key <- clean(m$eci_candname)
matched <- merge(v, m, by = "key")
other <- subset(matched, election < Year & acno != Constituency_No & gender == "F" &
  eci_party == Party & nchar(key) >= 9, select = c(election, eci_candname, acno, Year, Candidate, Constituency_No, Party))
write.csv(other, "findings/f026_promotion_pool/results/career_screen.csv", row.names = FALSE)
print(other)
stopifnot(nrow(other) > 0, sum(other$Candidate == "Sarita Chaudhary") == 1)
pool$expanded <- pool$everpriorfmaj
pool$expanded[pool$Year == 2015 & pool$w.acno == 45] <- 1
write.csv(pool_fit("expanded", rep(1, nrow(pool))), "findings/f026_promotion_pool/results/career_boundary.csv", row.names = FALSE)
stopifnot(sum(pool$tickets) == 13)
# Trace all 15 Table 4.3 events to their municipal source records. Some
# nominees stood locally more than once. Ages provide a consistency check.
events <- subset(l, y > yr & Sex == "F" & Party %in% c("AAAP", "AAP", "INC", "BJP") &
  paste(y, ac) %in% paste(d$Year, d$w.acno))
aff <- as.data.frame(readxl::read_excel("data/deposit/1_RawData/AE_WomenAffidavits.xls"))
k <- match(paste(events$y, events$ac, events$pos), paste(aff$Year, aff$Constituency_No, aff$Position))
traces <- with(events, data.frame(
  Year = y, AC = ac, Candidate, Party, previous_state = Contested > 1,
  municipal_year = yr, ward = m$wardname[i], local, local_party = m$eci_party[i],
  age_difference = aff$Age2[k] - m$age[i] - (y - yr)
))
stopifnot(length(unique(paste(traces$Year, traces$AC))) == 15)
write.csv(traces, "findings/f026_promotion_pool/results/career_events.csv", row.names = FALSE)
