# AJPS mechanism evidence, V1. Only aggregate outputs leave the survey files.
raw <- "data/deposit/1_RawData"
stopifnot(identical(load(file.path(raw, "ActivistSurveyData.RData")), "alldata"))
a <- alldata
x <- as.data.frame(haven::read_dta(file.path(raw, "MunicipalCouncilSurvey.dta")))
stopifnot(
  setequal(names(a), c("interviewparty", "woman", "KEY")),
  setequal(names(x), c(
    "resSC", "winnerhighedu", "eciparty1", "gender1",
    "respond", "identifier", "z2winnervoteshare", "z2mov", "pcname2"
  )),
  !anyNA(a), !anyDuplicated(a$KEY), !anyNA(x), !anyDuplicated(x$identifier),
  all(a$woman %in% 0:1), all(x$respond %in% 0:1),
  all(attr(x$gender1, "labels")[c("F", "M")] == c(1, 2))
)
out <- function(tab, file) {
  write.csv(tab, paste0("findings/f011_survey_contrast/results/survey_", file, ".csv"), row.names = FALSE)
}
counts <- with(a, table(interviewparty, woman))
stopifnot(nrow(a) == 1215L, identical(as.integer(counts), c(367L, 190L, 130L, 300L, 192L, 36L)))
out(data.frame(party = rownames(counts), men = counts[, 1], women = counts[, 2]), "activists")

# Check the gender labels against the separate ward totals, without matching people.
w <- subset(read.csv(file.path(raw, "Municipal_TurnoutMappingResData.csv")), election == 2017)
x$sex <- haven::as_factor(x$gender1)
x$party <- droplevels(haven::as_factor(x$eciparty1))
x$region <- droplevels(haven::as_factor(x$pcname2))
stopifnot(
  nrow(x) == 272L, sum(x$respond) == 92,
  all(table(x$sex, x$party) == table(w$gender1, w$eci_party1)),
  all(table(x$sex, x$region) == table(w$gender1, w$pcname)),
  all(table(x$sex, x$resSC) == table(w$gender1, w$resSC))
)
response <- do.call(rbind, lapply(c("sex", "party", "region"), function(group) {
  n <- table(x[[group]], x$respond)
  data.frame(group,
    category = rownames(n), invited = rowSums(n), interviewed = n[, 2],
    rate = n[, 2] / rowSums(n)
  )
}))
out(response, "response")

# Stata includes gender1 as a numeric regressor. Compare with an explicit indicator.
contrast <- function(g, direction) {
  fit <- lm(respond ~ g + party + factor(winnerhighedu) + factor(resSC) +
    z2winnervoteshare + z2mov + region, data = x)
  b <- unname(coef(fit)["g"])
  # Two parties have one incumbent each. HC1 rescales scores by N/(N-k)
  # without dividing by the zero residual leverage of those singletons.
  stopifnot(sum(hatvalues(fit) > .999999) == 2)
  vc <- sandwich::sandwich(fit, meat. = sandwich::meat(fit, adjust = TRUE))
  se <- sqrt(vc["g", "g"])
  if (direction == "M minus F") {
    log <- readLines("data/deposit/5_LogFiles/DataAnalysis_stata_log.log", warn = FALSE)
    lines <- log[seq(grep("^ +gender1 +[|]", log)[1], grep("^ +_cons +[|]", log)[1])]
    lines <- grep("[|] +[-.0-9]", lines, value = TRUE)
    logged <- read.table(text = sub(".*[|]", "", lines))
    terms <- trimws(sub("[|].*", "", lines))
    estimates <- c(coef(fit)[-1], coef(fit)[1])
    s <- sqrt(diag(vc))[names(estimates)]
    all_terms <- data.frame(term = terms, stata = logged$V1, b = estimates, stata_se = logged$V2, se = s)
    stopifnot(
      nrow(all_terms) == 18, all(abs(estimates - logged$V1) < 5.1e-8),
      all(abs(s - logged$V2) < 5.1e-8)
    )
    out(all_terms, "a1_stata")
  }
  df <- df.residual(fit)
  width <- qt(.975, df) * se
  data.frame(direction,
    n = nobs(fit), df, b, se, lower = b - width, upper = b + width,
    p = 2 * pt(-abs(b / se), df)
  )
}
a1 <- rbind(
  contrast(as.numeric(x$gender1), "M minus F"),
  contrast(as.integer(x$sex == "F"), "F minus M")
)
stopifnot(
  all(a1$df == 254), round(a1$b[1], 7) == .0246526, round(a1$se[1], 7) == .0593192,
  abs(sum(a1$b)) < 1e-10, all(round(a1$p, 3) == .678)
)
out(a1, "a1")
stopifnot(
  abs(a1$lower[2] + a1$upper[1]) < 1e-10,
  abs(a1$upper[2] + a1$lower[1]) < 1e-10,
  abs(diff(a1$se)) < 1e-10
)
# Keep the original log comparison unchanged and draw the labeled contrast
# from the model that explicitly uses men as the reference group.
female <- a1[a1$direction == "F minus M", ]
stopifnot(nrow(female) == 1, female$b < 0)
point <- 100 * female$b
limits <- 100 * c(female$lower, female$upper)
png("findings/f011_survey_contrast/results/figure_A1_gender.png", width = 1200, height = 390, res = 150)
par(mar = c(3.8, 2, 3.1, 2), mgp = c(2.3, .6, 0))
plot(point, 1,
  xlim = c(-18, 18), ylim = c(.5, 1.5), axes = FALSE,
  xlab = "Women minus men in percentage points", ylab = "", type = "n",
  main = "Adjusted difference in councilor interview response"
)
axis(1, at = seq(-15, 15, 5))
abline(v = 0, lty = 2, col = "grey50")
segments(limits[1], 1, limits[2], 1, lwd = 3, col = "#176960")
points(point, 1, pch = 19, cex = 1.5, col = "#176960")
text(point, 1.27, sprintf("%.2f", point))
text(limits, .75, sprintf("%.2f", limits))
dev.off()

# Test whole-number rounding by enumerating integer numerator/denominator pairs.
n <- table(x$sex[x$respond == 1])
stopifnot(n["F"] == 48, n["M"] == 44)
items <- data.frame(
  item = rep(c("senior woman ally", "female worker in top five"), each = 2),
  sex = c("F", "M"), reported = c(26, 13, 37, 16)
)
pairs <- do.call(rbind, lapply(seq_len(nrow(items)), function(i) {
  total <- n[items$sex[i]]
  possible <- expand.grid(yes = 0:total, answered = 1:total)
  ok <- with(possible, floor(100 * yes / answered + .5) == items$reported[i])
  data.frame(
    item = items$item[i], sex = items$sex[i], reported = items$reported[i],
    interviewed = as.integer(total), possible[ok, ]
  )
}))
out(pairs, "possible_counts")
stopifnot(
  sum(pairs$answered == pairs$interviewed) == 1,
  all(pairs$reported[pairs$answered == pairs$interviewed] == 16)
)

# Hypothetical stress test only. Actual item denominators and answers are missing.
nf <- sum(a$woman == 1)
nm <- sum(a$woman == 0)
gap <- 1243 - nrow(a)
extra_f <- 0:gap
min_f <- ceiling(.525 * nf)
max_m <- ceiling(.10 * nm) - 1
bounds <- data.frame(extra_f,
  extra_m = gap - extra_f,
  minimum_f_rate = min_f / (nf + extra_f),
  maximum_m_rate = (max_m + gap - extra_f) / (nm + gap - extra_f)
)
bounds$minimum_gap <- bounds$minimum_f_rate - bounds$maximum_m_rate
stopifnot(gap == 28, min_f == 278, max_m == 68, min(bounds$minimum_gap) > .39)
out(bounds, "hypothetical_gap")
print(counts)
print(response)
print(a1)
print(bounds[which.min(bounds$minimum_gap), ])
