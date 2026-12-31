source("R/votes.R")
z <- with(d, list(
  t32 = femalemajcandper, t32_no_nota = 100 * f_major / candidates,
  t32_major_denominator = 100 * f_major / major_count,
  t42 = everpriorfper, t42_no_nota = 100 * everpriorf / candidates,
  t44 = everpriorfmajper, t44_no_nota = 100 * everpriorfmaj / candidates,
  t62 = femalevoteshare, t62_major = votes_major, t62_other = votes_women - votes_major,
  t62_male_party_year = votes_bench, t62_major_residual = votes_major - votes_bench,
  t65 = femaletop3cand, t65_no_nota = as.numeric(top3_person > 0),
  t65_gap_from_nomination = femaletop3cand - femalemajcand_mod,
  t66 = femaletop5cand, t66_any = as.numeric(top5_raw > 0), t66_any_no_nota = as.numeric(top5_person > 0)
))
print(with(d, table(femaletop3cand, femalemajcand_mod)))
print(with(d, table(femaletop5cand, top5_person)))
print(with(d, table(Year, ballots - candidates)))
print(with(d, table(Year, major_count)))
est <- do.call(rbind, lapply(names(z), function(k) estimate(k, z[[k]])))
# Male averages are estimated from this sample. Omit conditional SEs
# for the benchmark and residual, which are descriptive decompositions.
est$se[est$outcome %in% c("t62_male_party_year", "t62_major_residual")] <- NA_real_
print(est)
write.csv(est, "findings/f028_vote_share/results/prep_outcomes.csv", row.names = FALSE)
stopifnot(
  sum(d$femaletop5cand == 2) == 11,
  sum(d$femaletop3cand == d$femalemajcand_mod) == 222,
  sum(d$ballots - d$candidates) == 163
)
