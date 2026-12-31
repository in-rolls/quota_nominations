source("R/votes.R")
# A16 reports four components of Table 3.2. Locate nomination rows that
# do not enter any of those components. Retain the author's group coding
# and examine how the date of the match affects the accounting.
bg <- read_one("data/deposit/2_ProcessedData", "mlabackground.RData")
parts <- c("caste_mjr_forward", "caste_mjr_obc", "caste_mjr_muslim", "caste_mjr_sc")
miss <- subset(bg, rowSums(bg[parts], na.rm = TRUE) != femalemajcand)
stopifnot(nrow(miss) == 3, all(miss$femalemajcand == 1))
f <- readxl::read_excel("data/deposit/1_RawData/AE_WomenCasteBackground.xlsx",
  sheet = "FinalDataSheet"
)
# For the changed IDs use the earlier documented Congress winner in
# the same seat. For the 2015 switch use the actual 2015 nomination.
source_id <- c(AEDL101273 = "AEDL102577", AEDL101289 = "AEDL102588", AEDL100877 = "AEDL100877")
source_year <- c(AEDL101273 = 2008, AEDL101289 = 2008, AEDL100877 = 2015)
corrected <- d
for (i in seq_len(nrow(miss))) {
  p <- miss$pid[i]
  donor <- subset(f, pid == source_id[[p]] & Year == source_year[[p]] &
    Constituency_No == miss$Constituency_No[i] & Party == "INC")
  group <- unique(donor$castecategory)
  stopifnot(length(group) == 1, group %in% c("OBC", "Forward"))
  row <- d$w.acno == miss$Constituency_No[i] & d$Year == miss$Year[i]
  stopifnot(sum(row) == 1)
  field <- paste0("caste_", tolower(group), "majper")
  corrected[[field]][row] <- d[[field]][row] + 100 / d$ballots[row]
}
fields <- paste0("caste_", c("forward", "obc", "muslim", "sc"), "majper")
stopifnot(
  sum(abs(rowSums(d[fields]) - d$femalemajcandper) > 1e-8) == 3,
  max(abs(rowSums(corrected[fields]) - d$femalemajcandper)) < 1e-8
)
# Keep a missing category in the original ledger. Only the separately
# labeled sensitivity uses proposed historical links.
unallocated <- round((d$femalemajcandper - rowSums(d[fields])) * d$ballots / 100)
after <- round((d$femalemajcandper - rowSums(corrected[fields])) * d$ballots / 100)
stopifnot(sum(unallocated) == 3, all(unallocated >= 0), all(after == 0))
ledger <- aggregate(
  list(
    major_tickets = d$f_major, assigned = d$f_major - unallocated,
    unresolved = unallocated, unresolved_if_linked = after
  ),
  list(year = d$Year), sum
)
stopifnot(all(ledger$major_tickets == ledger$assigned + ledger$unresolved))
write.csv(ledger, "findings/f010_subgroups/results/A16_coverage.csv", row.names = FALSE)
decomp <- do.call(rbind, lapply(fields, function(k) {
  rbind(estimate(k, d[[k]]), estimate(paste0(k, "_relinked"), corrected[[k]]))
}))
print(decomp)
pairs <- do.call(rbind, lapply(setdiff(fields, "caste_obcmajper"), function(k) {
  rbind(
    estimate(paste0("obc_minus_", k), d$caste_obcmajper - d[[k]]),
    estimate(paste0("obc_minus_", k, "_relinked"), corrected$caste_obcmajper - corrected[[k]])
  )
}))
print(pairs)
write.csv(rbind(decomp, pairs), "findings/f010_subgroups/results/prep_A16.csv", row.names = FALSE)
