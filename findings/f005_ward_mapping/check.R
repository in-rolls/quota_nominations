source("R/panel.R")
# SEC 2012 district election officer notification, p. 7. Extending this
# mapping to 2007 is a separate sensitivity exercise.
remap <- function(cycles, label) {
  wards <- w
  move <- wards$wardno == "212" & wards$election %in% cycles
  stopifnot(sum(move) == length(cycles), all(wards$acno[move] == 57 & wards$resstatus[move] == "W"))
  wards$acno[move] <- 55
  totals <- aggregate(cbind(n, reswomen, resSC, both) ~ acno + election, wards, sum)
  changed <- subset(totals, election %in% cycles & acno %in% c(55, 57))
  stopifnot(
    nrow(changed) == 2 * length(cycles), all(changed$n == 4),
    all(changed$reswomen[changed$election == 2012] == 3)
  )
  panel <- merge(
    transform(wardac2, election = c(
      "2008" = 2007, "2013" = 2012,
      "2015" = 2012, "2020" = 2017
    )[as.character(Year)]),
    totals,
    by.x = c("w.acno", "election"), by.y = c("acno", "election")
  )
  stopifnot(nrow(panel) == 272, !anyDuplicated(panel[c("Year", "w.acno")]))
  added <- subset(panel, n != w.nwards, select = c(Year, w.acno, w.nwards, n, w.reswomen, reswomen, femalemajcand_mod))
  selected <- subset(panel, n == 4)
  selected$w.acno <- factor(selected$w.acno)
  selected$Year <- factor(selected$Year)
  selected$w.reswomen <- selected$reswomen
  list(panel = selected, totals = totals, added = cbind(scenario = label, added))
}
official <- remap(2012, "2012 only")
extension <- remap(c(2007, 2012), "2007 and 2012")
only12 <- official$panel
full <- extension$panel
alt <- extension$totals
stopifnot(
  nrow(full) == 235, nrow(only12) == 233,
  nrow(official$added) == 4, all(official$added$Year %in% c(2013, 2015)),
  abs(estimate(only12, ys[1], NULL)$b - .1033933156) < 1e-9
)
write.csv(rbind(official$added, extension$added), "findings/f005_ward_mapping/results/ward212.csv", row.names = FALSE)
for (y in ys) {
  models <- rbind(
    models,
    cbind(spec = "move2012", estimate(only12, y, NULL)),
    cbind(spec = "moveBoth", estimate(full, y, NULL))
  )
}
support <- function(tab) {
  s <- subset(tab, n == 4)
  aggregate(list(constituencies = s$n), s[c("election", "resSC", "both", "reswomen")], length)
}
s <- subset(a, n == 4 & election == 2012)
stopifnot(all(s$reswomen == 2 - s$resSC + 2 * s$both), all(table(s$reswomen) == 22))
cells <- rbind(cbind(mapping = "archive", support(a)), cbind(mapping = "moveBoth", support(alt)))
counts <- aggregate(cbind(rows = 1 + 0 * d$reswomen, d[ys]), d[c("Year", "reswomen")], sum)

outputs <- list(models = models, cells = cells, counts = counts)
for (name in names(outputs)) write.csv(outputs[[name]], paste0("findings/f005_ward_mapping/results/", name, ".csv"), row.names = FALSE)
