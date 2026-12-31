invisible(capture.output(source("R/careers.R")))
load("data/wardac2023.RData")
d <- subset(wardac2, w.nwards == 4)
new <- read.csv("data/state_ages.csv")
old <- subset(a, Year >= 2008 & Poll_No == 0 & Party != "NOTA")
ballot <- function(x) with(x, paste(Year, Constituency_No, Position))
k <- match(ballot(old), ballot(new))
stopifnot(length(k) == 3030, !anyNA(k), !anyDuplicated(k), all(old$Votes == new$Votes[k]))
# Two tied candidates changed rank. A third name changed in Rohini.
tie <- with(old, Year == 2020 & Constituency_No == 40 & Position %in% 17:18)
stopifnot(sum(tie) == 2, all(old$Votes[tie] == 24))
k[tie] <- rev(k[tie])
mismatch <- toupper(old$Candidate) != toupper(new$Candidate[k])
stopifnot(sum(mismatch) == 1, old$Candidate[mismatch] == "Vijender Kumar")
k[mismatch] <- NA_integer_
j <- match(with(l, paste(y, ac, pos)), ballot(old))
z <- data.frame(
  local_year = l$yr, ward = m$commonname[l$i], local = l$local,
  state_year = l$y, ac = l$ac, rank = l$pos, candidate = l$Candidate,
  local_age = m$age[l$i], state_age = new$Age[k[j]], sex_conflict = l$sex != l$Sex
)
z$age_difference <- with(z, state_age - local_age - (state_year - local_year))
z$group <- ifelse(z$state_year %in% c(2009, 2017), "by-election",
  ifelse(is.na(z$age_difference), "missing age",
    ifelse(abs(z$age_difference) <= 1, "within one",
      ifelse(abs(z$age_difference) < 5, "two to four", "five or more")
    )
  )
)
print(table(z$local_year, z$group))
print(subset(z, group == "five or more", select = c(local_year, local, state_year, candidate, age_difference)), row.names = FALSE)
write.csv(z, "findings/f023_age_screen/results/ages.csv", row.names = FALSE)
stopifnot(
  nrow(z) == 505, sum(!is.na(z$age_difference)) == 289,
  sum(abs(z$age_difference) >= 10, na.rm = TRUE) == 29
)
sensitivity <- do.call(rbind, lapply(c(Inf, 10, 5, 2), function(limit) {
  valid <- is.na(z$age_difference) | abs(z$age_difference) < limit
  x <- p
  x$any_year <- flag(valid)
  x$forward <- flag(valid & later)
  x$major_next <- flag(valid & soon & l$Party %in% c("AAAP", "AAP", "INC", "BJP"))
  do.call(rbind, lapply(c("any_year", "forward", "major_next"), function(y) {
    cbind(limit, fit(x, y, NULL))
  }))
}))
print(sensitivity[c("limit", "y", "women_events", "men_events", "b", "se")])
write.csv(sensitivity, "findings/f023_age_screen/results/age_sensitivity.csv", row.names = FALSE)
primary <- with(l, y > yr & Sex == "F" & Party %in% c("AAAP", "AAP", "INC", "BJP") &
  paste(y, ac) %in% paste(d$Year, d$w.acno))
print(table(z$group[primary]))
stopifnot(sum(primary) == 19, all(abs(z$age_difference[primary]) <= 1, na.rm = TRUE))
