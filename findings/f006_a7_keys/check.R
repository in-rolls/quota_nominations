source("R/state.R")
save_result <- function(x, name) {
  write.csv(x, paste0("findings/f006_a7_keys/results/exhibits_", name, ".csv"), row.names = FALSE)
}
original <- elections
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
acmajor$unlinked <- as.integer(paste(acmajor$nextyear, acmajor$id) %in% paste(original$Year, original$pid))
keys <- c("Year", "Constituency_No", "pid", "Position")
aff <- readxl::read_excel(file.path(deposit, "1_RawData/AE_WomenAffidavits.xls"))
bg <- readxl::read_excel(file.path(deposit, "1_RawData/AE_WomenCasteBackground.xlsx"), sheet = "FinalDataSheet")
joined <- merge(aff[keys], bg[keys], by = keys)
stopifnot(
  !anyDuplicated(aff[keys]), nrow(aff) == 243, nrow(joined) == 243,
  sum(duplicated(joined)) == 12
)
save_result(aggregate(list(copies = rep(1, nrow(joined))), joined, length) |>
  subset(copies > 1), "A7_duplicates")
# Audit both sides before applying the complete-case rule. Repeated rows
# are interchangeable for this model only if their background fields agree.
unique_bg <- unique(as.data.frame(bg[c(keys, "castecategory")]))
stopifnot(!anyDuplicated(unique_bg[keys]))
all_keys <- merge(as.data.frame(aff[keys]), unique_bg, by = keys, all.x = TRUE)
stopifnot(nrow(all_keys) == nrow(aff), !anyDuplicated(all_keys[keys]))
multiplicity <- aggregate(list(matches = rep(1, nrow(joined))), joined, length)
ledger <- merge(as.data.frame(aff[keys]), multiplicity, by = keys, all.x = TRUE)
ledger$matches[is.na(ledger$matches)] <- 0
stopifnot(
  sum(ledger$matches == 0) == 12, sum(ledger$matches == 1) == 222,
  sum(ledger$matches > 1) == 9
)
save_result(subset(ledger, matches != 1), "A7_keys")
# Check the complete-case estimates using candidate keys instead of
# dropping rows based on equality of the regression variables.
raw_women <- subset(original, woman == 1 & Year >= 2008)
stopifnot(identical(raw_women$Candidate, f$Candidate))
records <- raw_women[match(a[keep], b), keys]
stopifnot(!anyNA(records), nrow(unique(records)) == 173)
clean <- acmajor[!duplicated(records), ]
stopifnot(
  nrow(clean) == nrow(unique(acmajor)),
  identical(clean, unique(acmajor))
)
est <- coef(summary(lm(spec, data = clean)))
stopifnot(abs(est["criminal", "Estimate"] - .1900179186) < 1e-9)
