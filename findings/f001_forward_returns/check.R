source("R/state.R")
save_result <- function(x, name) {
  write.csv(x, paste0("findings/f001_forward_returns/results/exhibits_", name, ".csv"), row.names = FALSE)
}
# Recontest points backward. Keep the same baseline participants when
# comparing prior and subsequent participation for years with follow-up.
base <- subset(read.csv("data/tcpd.csv"), Poll_No == 0 & Year >= 2008)
stopifnot(nrow(base) == 3240, sum(base$Party == "NOTA") == 210, sum(base$Recontest) == 526)
save_result(aggregate(
  cbind(rows = rep(1, nrow(base)), prior = as.integer(Recontest)) ~ PartyType,
  transform(base, PartyType = ifelse(Party == "NOTA", "NOTA", ifelse(Sex %in% c("M", "F"), "sample", "other"))),
  sum
), "baseline")
add_returns <- function(e) {
  k <- function(yr, id) paste(yr, id)
  ids <- k(e$Year, e$pid)
  e$prior <- as.integer(k(e$previous, e$pid) %in% ids)
  e$later <- as.integer(k(e$following, e$pid) %in% ids)
  e$next_major <- as.integer(k(e$following, e$pid) %in% ids[e$major])
  e$next_same <- as.integer(k(e$following, e$pid) %in% ids & paste(k(e$following, e$pid), e$Party) %in% paste(ids, e$Party))
  # No subsequent election is observed for the final cohort.
  e[is.na(e$following), c("later", "next_major", "next_same")] <- NA_integer_
  e
}
compare <- function(e, version) {
  e <- subset(add_returns(e), Year >= 2008)
  do.call(rbind, lapply(c("all", "major", "winner"), function(group) {
    do.call(rbind, lapply(c("published", "past", "prior", "later", "next_major", "next_same"), function(outcome) {
      s <- e[e[[group]] & (outcome == "published" | !is.na(e$following)), ]
      s$y <- s[[if (outcome == "published") "past" else outcome]]
      m <- lm(y ~ woman + factor(Year) + factor(Constituency_No), data = s)
      se <- sqrt(clubSandwich::vcovCR(m, cluster = s$Constituency_No, type = "CR0")[2, 2])
      data.frame(version, group, outcome, n = nrow(s), female = sum(s$woman), female_returns = sum(s$y * s$woman), male_returns = sum(s$y * (1 - s$woman)), mean = mean(s$y), b = unname(coef(m)[2]), se)
    }))
  }))
}
tracking <- subset(add_returns(elections), Year >= 2008)
birla <- subset(tracking, Candidate == "Rakhi Birla" & Year == 2013)
stopifnot(
  nrow(birla) == 1, birla$past == 0, birla$later == 1, birla$following == 2015,
  all(is.na(tracking$later) == (tracking$Year == 2020)),
  all(tracking$next_same <= tracking$later, na.rm = TRUE),
  all(tracking$next_major <= tracking$later, na.rm = TRUE)
)
cohorts <- do.call(rbind, lapply(split(tracking, tracking$Year), function(x) {
  data.frame(
    year = x$Year[1], next_election = x$following[1], candidates = nrow(x),
    previously_ran = sum(x$past), next_contest = sum(x$later),
    winners = sum(x$winner), winning_returnees = sum(x$later[x$winner])
  )
}))
save_result(cohorts, "cohorts")
unmodified <- compare(elections, "unmodified")
original <- elections
elections$pid[elections$pid == "AEDL101273"] <- "AEDL102577"
elections$pid[elections$pid == "AEDL101289"] <- "AEDL102588"
pair <- compare(elections, "two_links")
elections$pid[elections$pid == "AEDL100347"] <- "AEDL101065"
linked <- compare(elections, "three_links")
survival <- rbind(unmodified, pair, linked)
stopifnot(all(round(subset(unmodified, outcome == "published")$b, 3) == c(-.089, -.246, -.310)))
save_result(survival, "survival")
check_lag <- with(original, paste(previous, pid) %in% paste(Year, pid))
check <- subset(transform(original, check_lag = check_lag), Year >= 2008)
stopifnot(sum(check$past != check$check_lag) == 5)
save_result(aggregate(cbind(
  n = rep(1, nrow(check)), past, prior = as.integer(check$check_lag),
  discrepancies = as.integer(check$past != check$check_lag)
) ~ Year, check, sum), "timing")
winners <- subset(elections, Year >= 2008 & Year < 2020 & winner & woman == 1,
  select = c(Year, Candidate, Constituency_No, pid, following)
)
winners$original_return <- with(winners, paste(following, pid) %in% paste(original$Year, original$pid))
winners$linked_return <- with(winners, paste(following, pid) %in% paste(elections$Year, elections$pid))
stopifnot(nrow(winners) == 12, sum(winners$original_return) == 9, sum(winners$linked_return) == 12)
save_result(winners, "winners")

# A7 loses candidate identifiers during preparation. Recover them only when
# the published characteristics uniquely select one candidate in the vote file.
load(file.path(deposit, "2_ProcessedData/acmajor.RData"))
f <- subset(elections, woman == 1 & Year >= 2008)
key <- function(a, b, c, d) paste(a, b, c, d)
a <- with(acmajor, key(Year, Constituency_No, votes, margin))
b <- with(f, key(Year, Constituency_No, Vote_Share_Percentage, Margin_Percentage))
spec <- progress~factor(Year) + factor(Constituency_No) + majcand + votes + margin + criminal + highedu + lnage + lntotalassets + caste_muslim + caste_sc + caste_obc
keep <- complete.cases(model.frame(spec, acmajor, na.action = na.pass))
stopifnot(!any(a[keep] %in% b[duplicated(b)]), all(a %in% b), all(acmajor$progress == f$past[match(a, b)]))
acmajor <- acmajor[keep, ]
acmajor$id <- f$pid[match(a[keep], b)]
acmajor$nextyear <- f$following[match(a[keep], b)]
acmajor$later <- as.integer(paste(acmajor$nextyear, acmajor$id) %in% paste(elections$Year, elections$pid))
# Attach original-ID returns using the current candidacy, before any ID repairs.
tracking <- subset(tracking, woman == 1)
current <- key(tracking$Year, tracking$Constituency_No, tracking$Vote_Share_Percentage, tracking$Margin_Percentage)
rows <- match(a[keep], current)
stopifnot(
  !anyNA(rows), all(tracking$woman[rows] == 1),
  all(tracking$past[rows] == acmajor$progress), !anyNA(tracking$later[rows])
)
acmajor$unlinked <- tracking$later[rows]
stopifnot(nrow(acmajor) == 184, nrow(unique(acmajor)) == 173, all(acmajor$Year < 2020))
a7 <- do.call(rbind, lapply(c(FALSE, TRUE), function(deduplicate) {
  s <- if (deduplicate) unique(acmajor) else acmajor
  do.call(rbind, lapply(c("progress", "unlinked", "later"), function(outcome) {
    s$progress <- s[[outcome]]
    m <- lm(spec, data = s)
    t <- coef(summary(m))
    t <- t[!grepl("factor|Intercept", rownames(t)), ]
    data.frame(outcome, n = nobs(m), term = rownames(t), b = t[, 1], se = t[, 2], p = t[, 4], row.names = NULL)
  }))
}))
save_result(a7, "A7")
