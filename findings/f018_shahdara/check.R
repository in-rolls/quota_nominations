load("data/wardac2023.RData")
d <- subset(wardac2, w.nwards == 4)
invisible(capture.output(source("R/careers.R")))
aff <- as.data.frame(readxl::read_excel("data/deposit/1_RawData/AE_WomenAffidavits.xls"))
# Check the municipal profile against all three plausible ballot positions.
j <- which(m$election == 2012 & m$commonname == 239 & m$eci_pos == 1)
z <- subset(aff, Year == 2015 & Constituency_No == 62 & grepl("Preeti", Candidate),
  select = c(Position, Candidate, Party, pid, Votes, Age2, Total_Assets, Contested, Recontest)
)
stopifnot(
  length(j) == 1, m$age[j] == 53, m$mynetaID[j] == 2062,
  setequal(z$Position, c(4, 9, 10)), length(unique(z$pid)) == 2
)
z$recorded <- z$Position %in% l$pos[l$i == j & l$y == 2015]
z$age_residual <- z$Age2 - m$age[j] - 3
# MyNeta 2012 profile 2062, Other Elections, Delhi Election 2015.
z$declaration_agrees <- z$Total_Assets == 26037168
z$Total_Assets <- NULL
stopifnot(
  identical(z$Position[z$recorded], 10), identical(z$Position[z$declaration_agrees], 4),
  all(z$Party == "IND"), all(!z$Recontest)
)
print(z)
write.csv(z, "findings/f018_shahdara/results/shahdara.csv", row.names = FALSE)
r <- subset(d, w.acno == 62 & Year == 2015)
stopifnot(
  nrow(r) == 1, r$everpriorf == 1, r$fprior_rec == 1,
  r$femalerecontestingcand == 0, r$everpriorfmaj == 0
)
