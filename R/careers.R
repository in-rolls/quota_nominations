library(clubSandwich)
load("data/deposit/2_ProcessedData/mcdall_03022021.RData")
load("data/deposit/2_ProcessedData/mcdallselect.RData")
m <- as.data.frame(mcdall)
p <- as.data.frame(mcdallselect)
a <- read.csv("data/tcpd.csv")
h <- as.data.frame(readxl::read_excel("data/match.xls"))
h <- subset(h, IsContestedEver == "Yes")
id <- paste(m$election, m$commonname, m$eci_pos)
idx <- match(paste(h$ElectionYear, h$CommonName, h$WardPosition), id)
stopifnot(
  !anyDuplicated(id), !anyDuplicated(idx), !anyNA(idx),
  all(as.character(p$election) == m$election), all(p$commonname == m$commonname),
  all(p$women == (m$gender == "F")), all(p$contestmla == (seq_len(nrow(p)) %in% idx))
)
years <- c(2008, 2009, 2013, 2015, 2017, 2020)
links <- do.call(rbind, lapply(years, function(y) {
  i <- which(h[[paste0("Match", y)]] == "Yes")
  pos <- paste0(if (y %in% c(2015, 2017)) "Postion" else "Position", y)
  data.frame(
    i = idx[i], y = rep(y, length(i)), ac = h$ACNumber[i], pos = h[[pos]][i],
    local = m$eci_candname[idx[i]], sex = m$gender[idx[i]], yr = m$election[idx[i]]
  )
}))
l <- merge(links, a, by.x = c("y", "ac", "pos"), by.y = c("Year", "Constituency_No", "Position"), all.x = TRUE)
stopifnot(nrow(l) == nrow(links), !anyNA(l$Candidate), setequal(l$i, idx))
flag <- function(test) as.integer(seq_len(nrow(p)) %in% l$i[test])
later <- l$y > l$yr
earlier <- l$y < l$yr
soon <- l$y == c("2007" = 2008, "2012" = 2013, "2017" = 2020)[as.character(l$yr)]
p$later <- flag(later)
p$earlier <- flag(earlier)
p$immediate <- flag(soon)
p$next_major <- flag(soon & l$Party %in% c("AAAP", "AAP", "INC", "BJP"))
p$open <- m$resstatus %in% c("G", "SC")
p$next_compatible <- flag(soon & l$sex == l$Sex)
stopifnot(
  sum(p$contestmla) == 390, sum(p$later) == 281, sum(p$immediate) == 180,
  sum(p$earlier * (1 - p$later)) == 109
)
fit <- function(x, y, spec) {
  model <- lm(reformulate(c("women", "z2wardvotesper", "major", "election", spec), y), x)
  stopifnot(nobs(model) == nrow(x))
  se <- sqrt(vcovCR(model, cluster = x$acno, type = "CR0")[2, 2])
  data.frame(y,
    n = nrow(x), female = sum(x$women), male = sum(!x$women),
    women_events = sum(x$women * x[[y]]), men_events = sum((1 - x$women) * x[[y]]),
    b = unname(coef(model)[2]), se
  )
}
