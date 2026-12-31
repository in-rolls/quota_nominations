library(clubSandwich)
raw <- as.data.frame(readxl::read_excel(
  "data/deposit/1_RawData/CandidateElectionData_original.xlsx",
  col_types = "text"
))
raw <- subset(raw, !eci_candname %in% "NOTA")
h <- as.data.frame(readxl::read_excel("data/match.xls"))
a <- read.csv("data/tcpd.csv")
load("data/deposit/2_ProcessedData/mcdall_03022021.RData")
load("data/wardac2023.RData")
key <- function(x) paste(x$election, x$commonname, x$eci_pos)
hk <- paste(h$ElectionYear, h$CommonName, h$WardPosition)
stopifnot(
  !anyDuplicated(hk), !anyDuplicated(key(raw)), !anyDuplicated(key(mcdall)),
  all(hk %in% key(raw)), all(key(mcdall) %in% key(raw)),
  nrow(raw) == 7531, length(hk) == 7527, nrow(mcdall) == 7530
)
missing <- raw[!key(raw) %in% hk, c("election", "commonname", "eci_pos", "eci_candname")]
missing$in_analysis <- key(missing) %in% key(mcdall)
print(missing)
write.csv(missing, "findings/f012_missing_links/results/unlisted.csv", row.names = FALSE)

# Restrict the identity review to local winners marked No. Require the same
# constituency and a later contest. Retain ambiguous pairs for inspection.
normalize <- function(x) gsub("[^a-z]", "", tolower(x))
local <- subset(h, WardPosition == 1 & IsContestedEver == "No")
pairs <- merge(
  transform(local, name = normalize(MCDCandidateName)),
  transform(subset(a, Year <= 2020), name = normalize(Candidate)),
  by.x = c("ACNumber", "name"), by.y = c("Constituency_No", "name")
)
pairs <- subset(pairs, Year > ElectionYear, select = c(
  ACNumber, ElectionYear, CommonName, MCDCandidateName, Year, Candidate, Sex, Party, Position
))
# Each proposed link has contemporaneous evidence in coverage.md.
pairs$reviewed_link <- with(pairs, ElectionYear == 2012 &
  paste(CommonName, Year, Candidate) %in% c(
    "128 2013 Desh Raj Raghav", "166 2015 Parmila Tokas", "168 2013 Anil Kumar Sharma"
  ))
print(pairs)
write.csv(pairs, "findings/f012_missing_links/results/winner_screen.csv", row.names = FALSE)
links <- subset(pairs, reviewed_link)
stopifnot(nrow(links) == 3, sum(links$Sex == "F") == 1)
d <- subset(wardac2, w.nwards == 4)
women <- subset(links, Sex == "F" & Party %in% c("INC", "BJP", "AAAP", "AAP"))
change <- paste(d$w.acno, d$Year) %in% paste(women$ACNumber, women$Year)
stopifnot(nrow(d) == 229, sum(change) == 1, all(d$everpriorfmaj[change] == 0))
compare <- function(add) {
  x <- transform(d, outcome = everpriorfmaj + add * change)
  model <- lm(outcome ~ w.reswomen + factor(w.acno) + factor(Year), x)
  se <- sqrt(vcovCR(model, cluster = x$w.acno, type = "CR0")[2, 2])
  data.frame(add,
    n = nobs(model), events = sum(x$outcome),
    one = sum(x$outcome[x$w.reswomen == 1]), b = unname(coef(model)[2]), se
  )
}
result <- rbind(compare(FALSE), compare(TRUE))
print(result)
stopifnot(all(result$events == 15:16), all(result$one == 1:2))
write.csv(result, "findings/f012_missing_links/results/missing_link_effect.csv", row.names = FALSE)
