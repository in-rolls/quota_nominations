root <- file.path(Sys.getenv("ARCHIVE", "../local_elections"), "data/delhi/interim/qualification_audit")
sha <- function(file) digest::digest(file = file, algo = "sha256")
manifest <- file.path(root, "fetch_manifest.csv")
stopifnot(sha(manifest) == "fe9b4513981e1e2a02d3af58883d77790350355aa3b69d75d19d4089438accfc")
f <- subset(read.csv(manifest), year %in% c(2012, 2017))
key <- function(y, w) paste(y, w)
load("data/deposit/2_ProcessedData/mcdall_03022021.RData")
m <- subset(as.data.frame(mcdall), election %in% c(2012, 2017) & eci_pos == 1)
h <- subset(as.data.frame(readxl::read_excel("data/match.xls")), WardPosition == 1)
ids <- key(m$election, m$commonname)
hk <- key(h$ElectionYear, h$CommonName)
fk <- key(f$year, f$ward_number)
stopifnot(
  !anyDuplicated(ids), !anyDuplicated(hk), !anyDuplicated(fk), all(fk %in% ids),
  all(ids %in% hk), nrow(f) == 504, nrow(m) == 544
)
h <- h[match(ids, hk), ]
labels <- c("Delhi 2008", "Delhi 2013", "Delhi Election 2015", "Delhi 2020")
years <- c(2008, 2013, 2015, 2020)
read_profile <- function(i) {
  path <- file.path(root, f$path[i])
  con <- gzfile(path)
  z <- jsonlite::fromJSON(con)
  stopifnot(z$status == 200)
  stopifnot(digest::digest(z$body, algo = "sha256", serialize = FALSE) == f$sha256[i])
  doc <- xml2::read_html(z$body)
  nodes <- xml2::xml_find_all(doc, "//table[.//th[contains(.,'Other Elections')]]//tr/td[1]/b")
  items <- trimws(xml2::xml_text(nodes))
  values <- xml2::xml_text(xml2::xml_find_first(nodes, "../../td[2]/b"))
  amounts <- as.numeric(gsub("[^0-9]", "", values[match(labels, items)]))
  counts <- vapply(labels, function(label) sum(items == label), integer(1))
  amounts[counts != 1] <- NA_real_
  age <- trimws(sub("Age:", "", xml2::xml_text(xml2::xml_find_first(doc, "//div[b[text()='Age:']]"))))
  age[age %in% "Unknown"] <- NA_character_
  data.frame(
    url = z$url, name = sub("\\(.*", "", xml2::xml_text(xml2::xml_find_first(doc, "//title"))),
    age = as.numeric(age), other = length(items),
    as.list(setNames(amounts, paste0("amount", years))),
    as.list(setNames(labels %in% items, paste0("y", years)))
  )
}
p <- do.call(rbind, lapply(seq_len(nrow(f)), read_profile))
p <- p[match(ids, fk), ]
print(table(m$election, is.na(p$url)))
print(table(m$election, p$age == m$age, useNA = "ifany"))
print(table(m$election, sub(".*=", "", p$url) == m$mynetaID, useNA = "ifany"))
long <- do.call(rbind, lapply(years, function(y) {
  data.frame(
    year = m$election, ward = m$commonname, ac = m$acno, winner = m$eci_candname,
    profile = p$name, url = p$url, state = y, adr = p[[paste0("y", y)]],
    workbook = h[[paste0("Match", y)]] == "Yes", ever = h$IsContestedEver
  )
}))
print(table(long$adr, long$workbook, useNA = "ifany"))

stopifnot(
  sum(p$age == m$age, na.rm = TRUE) == 487,
  sum(sub(".*=", "", p$url) == m$mynetaID, na.rm = TRUE) == 493
)
a <- subset(read.csv("data/tcpd.csv"), Poll_No == 0)
# Reviewed search leads keyed by municipal year, ward and state year.
# State constituency and rank locate a candidate, without asserting identity.
leads <- read.table(text = "
2012 165 2008 44 2
2012 35 2008 10 3
2017 38-S 2008 34 2
2017 80-N 2008 19 2
2012 128 2013 32 3
2012 136 2013 34 1
2012 168 2013 44 1
2012 205 2013 54 5
2012 214 2013 58 1
2012 55 2013 4 1
2017 27-S 2013 31 2
2017 86-S 2013 42 2
2012 136 2015 34 2
2012 168 2015 44 2
2012 177 2015 45 2
2012 214 2015 57 2
2012 243 2015 68 4
2012 39 2015 10 2
2012 55 2015 4 2
2017 1-E 2015 55 2
2017 32-E 2015 68 4
2012 111 2020 28 1
2012 136 2020 34 2
2012 141 2020 36 3
2012 168 2020 44 2
2012 91 2020 21 2
2017 52-N 2020 11 3
2017 59-S 2020 42 3
2017 77-S 2020 49 3
2017 80-N 2020 19 2
2017 9-S 2020 28 3", col.names = c("year", "ward", "state", "target", "rank"))
long$pos <- unlist(lapply(years, function(y) h[[paste0(if (y == 2015) "Postion" else "Position", y)]]))
ledger <- merge(subset(long, adr | workbook), leads, all.x = TRUE)
stopifnot(nrow(ledger) == 129, all(with(ledger, is.na(target) | (adr & !workbook))))
ledger$target[ledger$workbook] <- ledger$ac[ledger$workbook]
ledger$rank[ledger$workbook] <- as.integer(ledger$pos[ledger$workbook])
ledger$pos <- NULL
j <- match(with(ledger, paste(state, target, rank)), with(a, paste(Year, Constituency_No, Position)))
stopifnot(sum(is.na(j)) == 2)
ledger <- cbind(ledger, a[j, c("Candidate", "Party", "pid")])
ledger$status <- with(ledger, ifelse(is.na(adr), "no profile",
  ifelse(workbook, ifelse(adr, "both list year", "workbook only"),
    ifelse(is.na(target), "unresolved", ifelse(target == ac, "same AC lead", "other AC lead"))
  )
))
print(table(ledger$status))
print(subset(ledger, status == "same AC lead", select = c(year, ward, winner, state, Candidate, Party)), row.names = FALSE)
write.csv(ledger, "findings/f017_profiles/results/profile_years.csv", row.names = FALSE)
write.csv(subset(long, is.na(adr) & state == 2008, select = c(year, ward, ac, winner)),
  "findings/f017_profiles/results/no_profile.csv",
  row.names = FALSE
)

# Compare declaration totals at the candidate-year level without exporting
# financial details. A missing match does not establish distinct identities.
aff <- as.data.frame(readxl::read_excel("data/deposit/1_RawData/AE_WomenAffidavits.xls"))
ak <- with(aff, paste(Year, Constituency_No, Position))
stopifnot(!anyDuplicated(ak))
check <- subset(ledger, adr & !is.na(target) & a$Sex[j] == "F")
check$asset_check <- vapply(seq_len(nrow(check)), function(i) {
  r <- check[i, ]
  value <- p[[paste0("amount", r$state)]][match(key(r$year, r$ward), ids)]
  recorded <- aff$Total_Assets[match(paste(r$state, r$target, r$rank), ak)]
  if (is.na(value) || is.na(recorded)) {
    return("unavailable")
  }
  if (value > 0 && value == recorded) "exact positive total" else "review"
}, character(1))
print(check[c("winner", "state", "Candidate", "asset_check")], row.names = FALSE)
write.csv(check, "findings/f017_profiles/results/profile_women.csv", row.names = FALSE)
stopifnot(
  sum(long$adr, na.rm = TRUE) == 98, sum(is.na(p$url)) == 40,
  sum(check$asset_check == "exact positive total") == 13,
  sum(check$asset_check == "review") == 1
)
