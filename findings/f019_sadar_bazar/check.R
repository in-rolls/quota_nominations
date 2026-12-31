invisible(capture.output(source("R/careers.R")))
j <- which(m$commonname == "80-N" & m$eci_pos == 1 & m$election == 2017)
z <- subset(a, Constituency_No == 19 & Year %in% c(2008, 2013, 2020) &
  pid %in% c("AEDL101811", "AEDL100996"),
select = c(Year, Candidate, Party, Position, Votes, pid)
)
z$recorded <- with(z, paste(Year, Position)) %in% with(subset(l, i == j), paste(y, pos))
z$proposed <- z$pid == "AEDL101811"
stopifnot(
  length(j) == 1, m$mynetaID[j] == 1697, m$eci_party[j] == "BJP",
  sum(z$recorded) == 1, z$Position[z$recorded] == 5, z$Year[z$recorded] == 2013,
  all(z$Party[z$proposed] == "BJP"), sum(z$proposed) == 3,
  p$earlier[j] == 1, p$later[j] == 0, p$contestmla[j] == 1
)
print(z)
write.csv(z, "findings/f019_sadar_bazar/results/sadar_choices.csv", row.names = FALSE)
x <- p
x$later[j] <- x$immediate[j] <- x$next_major[j] <- 1
out <- do.call(rbind, lapply(c("contestmla", "later", "immediate", "next_major"), function(y) {
  rbind(cbind(version = "original", fit(p, y, NULL)), cbind(version = "linked", fit(x, y, NULL)))
}))
print(out)
write.csv(out, "findings/f019_sadar_bazar/results/sadar_effect.csv", row.names = FALSE)
