# Reconstruct 2012 from demographics and the serial order alone. Use the
# corrected crosswalk and leave reservation labels out until validation.
w <- subset(read.csv("data/Municipal_TurnoutMappingResData.csv"), election == 2012)
w$acno[w$wardno == "212"] <- 55
w <- w[order(w$mcdcorp, w$wardno_noalpha), ]
g <- aggregate(cbind(wardscpop, wardpop) ~ acno + mcdcorp, w, sum)
g$share <- g$wardscpop / g$wardpop
quota <- c(EDMC = 11, NDMC = 20, SDMC = 15)
g$selected <- ave(-g$share, g$mcdcorp, FUN = rank) <= quota[g$mcdcorp]
stopifnot(nrow(g) == 68, !anyDuplicated(g$acno), all(table(w$acno) == 4))
w$share <- w$wardscpop / w$wardpop
w$sc <- g$selected[match(w$acno, g$acno)] & w$share == ave(w$share, w$acno, FUN = max)
w$f <- ave(seq_len(nrow(w)), w$sc, w$mcdcorp, FUN = function(x) seq_along(x) %% 2)
stopifnot(sum(w$sc & w$wardscpop == ave(w$wardscpop, w$acno, FUN = max)) == 44, all(w$sc == w$resSC), all(w$f == w$reswomen))
g$seats <- as.numeric(tapply(w$f, w$acno, sum)[as.character(g$acno)])
load("data/wardac2023.RData")
for (year in c(2008, 2013, 2015)) {
  panel <- subset(wardac2, Year == year)
  g[[paste0("nom", year)]] <- panel$femalemajcand_mod[match(g$acno, panel$w.acno)]
}
g$change <- (g$nom2013 + g$nom2015) / 2 - g$nom2008
g$n <- 1
totals <- aggregate(cbind(n, nom2008, nom2013, nom2015) ~ seats, g, sum)
totals$mean_sc_share <- as.numeric(tapply(g$share, g$seats, mean))
print(totals)
write.csv(totals, "findings/f024_assignment/results/assignment_counts.csv", row.names = FALSE)
write.csv(g, "findings/f024_assignment/results/assignment_2012.csv", row.names = FALSE)

# One row per selected constituency. The two later elections share a policy.
s <- subset(g, selected)
s$three <- as.integer(s$seats == 3)
s$post <- (s$nom2013 + s$nom2015) / 2
compare <- function(y) {
  m <- lm(reformulate(c("three", "factor(mcdcorp)"), y), s)
  data.frame(y,
    n = nobs(m), difference = coef(m)[["three"]],
    se = sqrt(sandwich::vcovHC(m, type = "HC2")["three", "three"])
  )
}
out <- do.call(rbind, lapply(c("share", "nom2008", "post", "change"), compare))
print(out)
write.csv(out, "findings/f024_assignment/results/assignment_extremes.csv", row.names = FALSE)
