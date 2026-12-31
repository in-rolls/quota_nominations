raw <- as.data.frame(readxl::read_excel(
  "data/deposit/1_RawData/CandidateElectionData_original.xlsx",
  col_types = "text"
))
r <- subset(raw, election == 2012)
h <- subset(as.data.frame(readxl::read_excel("data/match.xls")), ElectionYear == 2012)
source_rows <- read.csv("data/mirror.csv")
key <- function(ward, pos) paste(ward, pos)
k <- key(r$commonname, r$eci_pos)
hk <- key(h$CommonName, h$WardPosition)
stopifnot(!anyDuplicated(k), !anyDuplicated(hk), all(hk %in% k))
r$flag <- h$IsContestedEver[match(k, hk)]
# Use original ranks for the workbook. Ward 101 jumps from third to fifth.
pos <- as.integer(r$eci_pos)
shift <- r$commonname == 101 & pos %in% 5:6
pos[shift] <- pos[shift] - 1L
j <- match(key(r$commonname, pos), key(source_rows$ward, source_rows$rank))
stopifnot(length(j) == 2423, nrow(source_rows) == length(j), !anyNA(j), !anyDuplicated(j))
s <- source_rows[j, ]
normalize <- function(x) gsub("[^a-z]", "", tolower(x))
same_name <- normalize(r$eci_candname) == normalize(s$name)
same_votes <- as.integer(r$votes) == s$votes
linked <- r$flag %in% "Yes"
stopifnot(
  sum(shift) == 2, all(same_name[shift]), all(same_votes[shift]),
  sum(linked) == 142, all(same_votes[linked]), sum(same_name[linked]) == 141,
  sum(!same_votes) == 3, all(r$flag[!same_votes] == "No")
)
print(table(r$flag, same_votes, useNA = "ifany"))
out <- data.frame(r[c("commonname", "eci_pos", "eci_candname", "votes", "flag")],
  s[c("rank", "name")],
  source_votes = s$votes, page = s$page
)
write.csv(out[shift | !same_votes | (linked & !same_name), ],
  "findings/f012_missing_links/results/municipal_returns.csv",
  row.names = FALSE
)
