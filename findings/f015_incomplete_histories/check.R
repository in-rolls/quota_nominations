# Reuse the audited workbook links, all election years and the Table 1 sample.
invisible(capture.output(source("R/careers.R")))
ids <- unique(l[c("i", "local", "yr", "pid", "ac", "sex")])
all_runs <- merge(ids, a[c("pid", "Constituency_No", "Year", "Candidate", "Party", "Position")], by = "pid")
miss <- subset(all_runs, Year %in% years & ac == Constituency_No &
  !paste(i, Year) %in% paste(l$i, l$y))
miss <- miss[order(miss$pid, miss$i, miss$Year), ]
miss$ward <- m$commonname[miss$i]
miss$proposed <- with(miss, pid == "AEDL100968" & yr == 2012 & ward == 67)
print(miss)
write.csv(miss, "findings/f015_incomplete_histories/results/missing_contests.csv", row.names = FALSE)
ng <- subset(miss, proposed)
j <- unique(ng$i)
stopifnot(
  nrow(miss) == 6, nrow(ng) == 2, length(j) == 1, setequal(ng$Year, c(2013, 2015)),
  all(ng$Party == "BJP"), all(ng$ac == 17), m$eci_pos[j] == 1,
  p$contestmla[j] == 1, p$next_major[j] == 0, p$majormla2[j] == 0
)
p$including_nagpal <- p$next_major
p$including_nagpal[j] <- 1
out <- rbind(fit(p, "next_major", NULL), fit(p, "including_nagpal", NULL))
print(out)
write.csv(out, "findings/f015_incomplete_histories/results/nagpal_effect.csv", row.names = FALSE)
