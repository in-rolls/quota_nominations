library(clubSandwich)
a <- read.csv("data/tcpd.csv")
h <- as.data.frame(readxl::read_excel("data/match.xls"))
load("data/wardac2023.RData")
w <- read.csv("data/Municipal_TurnoutMappingResData.csv")
pair <- subset(a, Constituency_No == 55 & Year %in% c(2015, 2020) & Party == "BJP",
  select = c(Year, Constituency_No, Candidate, Party, Position, pid, Contested)
)
local <- subset(h, ElectionYear == 2017 & ACNumber == 55 & MCDCandidateName == "kiran")
stopifnot(
  nrow(pair) == 2, all(pair$Position == 2), all(pair$Contested == 1),
  identical(pair$pid, c("AEDL100640", "AEDLJA6")),
  nrow(local) == 1, local$Match2015 == "No", local$Match2020 == "Yes",
  local$Position2020 == 2
)
print(pair)
write.csv(pair, "findings/f014_trilokpuri/results/trilokpuri_records.csv", row.names = FALSE)
panel <- wardac2
panel$election <- c("2008" = 2007, "2013" = 2012, "2015" = 2012, "2020" = 2017)[as.character(panel$Year)]
evaluate <- function(map) {
  if (map == "move_212_both_cycles") {
    w$acno[w$election %in% c(2007, 2012) & w$wardno == "212"] <- 55
  }
  totals <- aggregate(
    cbind(n = rep(1, nrow(w)), reswomen = w$reswomen),
    w[c("acno", "election")], sum
  )
  x <- merge(panel, totals, by.x = c("w.acno", "election"), by.y = c("acno", "election"))
  x <- subset(x, n == 4)
  i <- x$w.acno == 55 & x$Year == 2020
  stopifnot(sum(i) == 1, x$everpriorfmaj[i] == 1, x$femalerecontesting_majmod[i] == 0)
  do.call(rbind, lapply(c(FALSE, TRUE), function(link) {
    y <- x$femalerecontesting_majmod + link * i
    m <- lm(y ~ reswomen + factor(w.acno) + factor(Year), x)
    data.frame(map, link,
      n = nobs(m), rows55 = sum(x$w.acno == 55), events = sum(y),
      b = unname(coef(m)[2]), se = sqrt(vcovCR(m, cluster = x$w.acno, type = "CR0")[2, 2])
    )
  }))
}
z <- rbind(evaluate("original"), evaluate("move_212_both_cycles"))
stopifnot(
  all(z$n == c(229, 229, 235, 235)), all(z$events[1:2] == 17:18),
  abs(diff(z$b[1:2])) < 1e-12
)
print(z)
write.csv(z, "findings/f014_trilokpuri/results/trilokpuri_effect.csv", row.names = FALSE)
