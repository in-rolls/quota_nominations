library(clubSandwich)
load("data/wardac2023.RData")
d <- subset(wardac2, w.nwards == 4)
a <- subset(read.csv("data/tcpd.csv"), Year >= 2008 & Poll_No == 0 &
  Party %in% c("BJP", "INC", "AAAP", "AAP"))
a$Party[a$Party == "AAAP"] <- "AAP"
key <- paste(d$Year, d$w.acno)
a$row <- match(paste(a$Year, a$Constituency_No), key)
a <- subset(a, !is.na(row))
stopifnot(nrow(d) == 229, !anyDuplicated(key), !anyDuplicated(a[c("row", "Party")]))
local <- unique(read.csv("findings/f026_promotion_pool/results/career_events.csv")[c("Year", "AC", "Party", "Candidate")])
local$Party[local$Party == "AAAP"] <- "AAP"
names(local)[2] <- "Constituency_No"
local$prior <- TRUE
a <- merge(a, local, all.x = TRUE)
a$prior <- !is.na(a$prior)
a$tokas <- with(a, Year == 2015 & Constituency_No == 44 & Candidate == "Parmila Tokas")
stopifnot(sum(a$prior) == 15, sum(a$tokas) == 1, !a$prior[a$tokas])
tickets <- a[a$Sex == "F", c("Year", "Constituency_No", "Candidate", "Party", "Position", "prior", "tokas")]
write.csv(tickets, "findings/f016_party_comparison/results/party_tickets.csv", row.names = FALSE)
analyze <- function(label, select, expected, keep = rep(TRUE, nrow(d))) {
  flag <- function(parties) as.integer(seq_len(nrow(d)) %in% a$row[select & a$Party %in% parties])
  b <- flag("BJP")
  cng <- flag("INC")
  ap <- flag("AAP")
  other <- pmax(cng, ap)
  both <- b * other
  any <- b + other - both
  stopifnot(all(any == expected))
  outcomes <- list(
    all = any, BJP = b, INC = cng, AAP = ap, non_BJP = other,
    overlap = both, BJP_minus_other = b - other,
    INC_minus_other = cng - pmax(b, ap), AAP_minus_other = ap - pmax(b, cng)
  )
  x <- d[keep, ]
  out <- do.call(rbind, lapply(names(outcomes), function(group) {
    y <- outcomes[[group]][keep]
    m <- lm(y ~ w.reswomen + factor(w.acno) + factor(Year), x)
    t <- coef_test(m, vcov = "CR2", cluster = x$w.acno, coefs = 2)
    width <- qt(.975, t$df_Satt) * t$SE
    data.frame(label, group,
      n = nobs(m), total = sum(y), b = t$beta,
      se0 = sqrt(vcovCR(m, cluster = x$w.acno, type = "CR0")[2, 2]),
      se2 = t$SE, df = t$df_Satt, lower = t$beta - width, upper = t$beta + width,
      p = t$p_Satt
    )
  }))
  stopifnot(abs(sum(out$b[c(2, 5)]) - out$b[6] - out$b[1]) < 1e-11)
  out$p_three <- NA_real_
  tests <- grep("_minus_other", out$group)
  out$p_three[tests] <- p.adjust(out$p[tests], method = "holm")
  out$p[!is.finite(out$p)] <- NA_real_
  out
}
female <- a$Sex == "F"
all_three <- which(table(factor(a$row, levels = seq_len(nrow(d)))) == 3)
out <- rbind(
  analyze("nomination", female, d$femalemajcand_mod),
  analyze("all_three_fielded", female, d$femalemajcand_mod, seq_len(nrow(d)) %in% all_three),
  analyze("prior", a$prior, d$everpriorfmaj),
  analyze("prior_with_tokas", a$prior | a$tokas, d$everpriorfmaj + (key == "2015 44"))
)
print(out[, c("label", "group", "n", "total", "b", "se0", "lower", "upper", "p")], digits = 3, row.names = FALSE)
write.csv(out, "findings/f016_party_comparison/results/party_effects.csv", row.names = FALSE)
