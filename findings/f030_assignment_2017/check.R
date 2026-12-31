# Conditional on the SC classification, predict reservation without using its gender label.
w <- subset(read.csv("data/Municipal_TurnoutMappingResData.csv"), election == 2017)
stopifnot(nrow(w) == 272, !anyDuplicated(w[c("mcdcorp", "wardno_noalpha")]))
w <- w[order(w$mcdcorp, w$wardno_noalpha), ]
w$position <- ave(seq_len(nrow(w)), w$mcdcorp, w$resSC, FUN = seq_along)
w$prediction <- w$position %% 2
stopifnot(all(w$prediction == w$reswomen))
w$joint <- w$resSC * w$prediction
w$n <- 1L
a <- aggregate(cbind(n, resSC, prediction, joint) ~ acno, w, sum)
load("data/wardac2023.RData")
d <- subset(wardac2, Year == 2020 & w.nwards == 4)
p <- subset(a, n == 4)
stopifnot(
  nrow(p) == 31, !anyDuplicated(d$w.acno), setequal(d$w.acno, p$acno),
  all(d$w.reswomen == p$prediction[match(d$w.acno, p$acno)])
)
off <- p$prediction != 2
odd <- p$resSC %% 2 == 1
stopifnot(
  sum(off) == 8, all(odd[off]), sum(odd & !off) == 3,
  sum(p$resSC == 0) == 17, all(p$prediction[p$resSC == 0] == 2)
)
write.csv(p, "findings/f030_assignment_2017/results/constituencies.csv", row.names = FALSE)
write.csv(w[c("mcdcorp", "acno", "wardno", "resSC", "position", "prediction", "reswomen")],
  "findings/f030_assignment_2017/results/wards.csv",
  row.names = FALSE
)
