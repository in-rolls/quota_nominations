library(clubSandwich)
load("data/wardac2023.RData")
w <- read.csv("data/Municipal_TurnoutMappingResData.csv")
stopifnot(
  nrow(w) == 816, !anyDuplicated(w[c("election", "wardno")]),
  all(w$resSC == (w$resstatus %in% c("SC", "SCW"))),
  all(w$reswomen == (w$resstatus %in% c("W", "SCW")))
)
w$n <- 1
w$both <- as.integer(w$resstatus == "SCW")
a <- aggregate(cbind(n, reswomen, resSC, both) ~ acno + election, w, sum)
d <- wardac2
d$election <- c("2008" = 2007, "2013" = 2012, "2015" = 2012, "2020" = 2017)[as.character(d$Year)]
d <- merge(d, a, by.x = c("w.acno", "election"), by.y = c("acno", "election"), all.x = TRUE)
stopifnot(nrow(d) == 272, !anyDuplicated(d[c("w.acno", "Year")]))
stopifnot(all(d$n == d$w.nwards), all(d$reswomen == d$w.reswomen))
d <- subset(d, w.nwards == 4)
stopifnot(nrow(d) == 229, all(d$n == 4), all(d$reswomen == d$w.reswomen))
d$w.acno <- factor(d$w.acno)
d$Year <- factor(d$Year)
ys <- c("femalemajcand_mod", "everpriorfmaj", "femalerecontesting_majmod", "fprior_rec_maj")
estimate <- function(x, y, rhs) {
  m <- lm(reformulate(c("w.reswomen", "w.acno", "Year", rhs), y), data = x)
  stopifnot(nobs(m) == nrow(x))
  se <- sqrt(vcovCR(m, cluster = x$w.acno, type = "CR0")[2, 2])
  data.frame(y,
    n = nobs(m), clusters = length(unique(x$w.acno)),
    b = unname(coef(m)[2]), se
  )
}
specs <- list(
  main = NULL, sc = "resSC", joint = c("resSC", "both"),
  by_cycle = c("resSC:Year", "both:Year")
)
models <- do.call(rbind, lapply(names(specs), function(s) {
  do.call(rbind, lapply(ys, function(y) {
    cbind(spec = s, estimate(d, y, specs[[s]]))
  }))
}))

x <- read.csv("data/tcpd.csv")
x <- subset(x, Year >= 2008 & Poll_No == 0 & Sex == "F" &
  Party %in% c("AAAP", "AAP", "BJP", "INC"))
key <- function(year, id) paste(year, id)
history <- as.data.frame(readxl::read_excel("data/match.xls"))
x$local <- FALSE
for (yr in unique(x$Year)) {
  pos <- paste0(if (yr == 2015) "Postion" else "Position", yr)
  h <- subset(history, IsContestedEver == "Yes" & ElectionYear < yr &
    history[[paste0("Match", yr)]] == "Yes")
  x$local[x$Year == yr] <- with(subset(x, Year == yr), key(Constituency_No, Position)) %in%
    key(h$ACNumber, h[[pos]])
}
raw_flags <- function(panel, people) {
  flag <- function(test) {
    as.integer(key(panel$Year, panel$w.acno) %in%
      key(people$Year, people$Constituency_No)[test])
  }
  with(people, data.frame(
    femalemajcand_mod = flag(Contested >= 1),
    femalerecontesting_majmod = flag(Contested > 1),
    femalerecontest_incmaj = flag(Contested > 1 & Incumbent),
    everpriorfmaj = flag(local), ftotnewcandmajmod = flag(!local & Contested == 1)
  ))
}
raw <- raw_flags(d, x)
for (y in names(raw)) stopifnot(all(d[[y]] == raw[[y]]))
links <- subset(x, Year %in% c(2008, 2013) & Constituency_No %in% 43:44 &
  Party == "INC", select = c(
  Year, Constituency_No, Candidate, Party,
  Position, pid, Contested, Incumbent
))
fix <- x$Year == 2013 & x$pid %in% c("AEDL101273", "AEDL101289")
stopifnot(sum(fix) == 2, all(x$Contested[fix] == 1), all(!x$Incumbent[fix]))
x$Contested[fix] <- 2 # Lower bound sufficient for the repeat indicator.
x$Incumbent[fix] <- TRUE
repaired <- d
repaired[names(raw)] <- raw_flags(d, x)
impact <- do.call(rbind, lapply(names(raw), function(y) {
  do.call(rbind, lapply(c("original", "linked"), function(version) {
    m <- if (version == "original") d else repaired
    cbind(version, events = sum(m[[y]]), estimate(m, y, NULL))
  }))
}))

# Same constituency and Congress ticket, with a different ID in 2013.
stopifnot(
  nrow(links) == 4, all(links$Position[links$Year == 2008] == 1),
  all(links$Position[links$Year == 2013] == 3),
  !any(x$local[fix]), identical(impact$events + 0, c(51, 51, 17, 19, 9, 11, 15, 15, 26, 25))
)
d$first_local <- d$everpriorfmaj - d$fprior_rec_maj
stopifnot(
  all(d$first_local %in% 0:1), sum(d$first_local) == 11,
  all(d$fprior_rec_maj == with(x, key(d$Year, d$w.acno) %in%
    key(Year, Constituency_No)[local & Contested > 1]))
)
models <- rbind(models, cbind(spec = "first", estimate(d, "first_local", NULL)))
stopifnot(
  all(round(models$b[1:3], 3) == c(.102, .059, .064)),
  all(round(models$se[1:3], 3) == c(.049, .027, .035))
)

