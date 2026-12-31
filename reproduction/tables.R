# Re-run deposited estimates in a separate output directory.
deposit <- normalizePath("data/deposit")
dir.create("data/exhibits", showWarnings = FALSE)
work <- tempfile("run-", tmpdir = normalizePath("data/exhibits"))
dir.create(file.path(work, "4_Output"), recursive = TRUE, showWarnings = FALSE)
run_tables <- function() {
  code <- readLines(file.path(deposit, "3_Scripts/DataAnalysis.R"), warn = FALSE)
  # The hard-coded author directory and optional logging are not model inputs.
  code <- code[!grepl("^(setwd|log_open|log_close|library\\(logr|rm\\()", code)]
  code <- gsub('"([12]_)', paste0('"', deposit, "/\\1"), code)
  wd <- setwd(work)
  on.exit(setwd(wd))
  env <- new.env(parent = globalenv())
  capture.output(eval(parse(text = code), envir = env), file = "analysis.log")
  env
}
analysis <- run_tables()

save_result <- function(x, name) {
  write.csv(x, paste0("reproduction/results/exhibits_", name, ".csv"), row.names = FALSE)
}
archived <- file.path(deposit, "4_Output")
generated <- file.path(work, "4_Output")
tables <- setdiff(list.files(archived, pattern = "[.]txt$"), "AppendixTable_A2.txt")
equal <- unname(tools::md5sum(file.path(archived, tables)) ==
  tools::md5sum(file.path(generated, tables)))
stopifnot(length(tables) == 20, all(equal))
save_result(data.frame(table = tables, identical_bytes = equal), "tables")

save_result(analysis$x, "figureA2")

# Stata reg, robust uses the HC1 correction. Compare the full A2 output.
w <- read.csv(file.path(deposit, "1_RawData/Municipal_TurnoutMappingResData.csv"))
keys <- c("acname", "acno", "commonname", "pcno", "pcname", "mcdcorp")
lagged <- subset(w, election == 2007)
now <- subset(w, election == 2012, select = c(keys, "reswomen"))
names(now)[ncol(now)] <- "reserved"
pair <- merge(lagged, now, by = keys)
stopifnot(nrow(pair) == 272, !anyDuplicated(pair[keys]))
predictors <- with(pair, data.frame(
  bjp = as.integer(trimws(eci_party1) == "BJP"),
  inc = as.integer(trimws(eci_party1) == "INC"),
  mov, ncand, candidate_share = female_cand / ncand,
  voter_share = 100 * female_voter / tot_voter, femaleturnoutper, winner_voteshare, reswomen
))
a2 <- do.call(rbind, lapply(names(predictors), function(name) {
  m <- lm(pair$reserved ~ predictors[[name]])
  data.frame(
    variable = name, b = unname(coef(m)[2]),
    se = sqrt(sandwich::vcovHC(m, type = "HC1")[2, 2]), n = nobs(m), adj = summary(m)$adj.r.squared
  )
}))
lines <- readLines(file.path(archived, "AppendixTable_A2.txt"))
ref <- as.numeric(regmatches(lines[6:23], regexpr("-?[0-9]+[.][0-9]+", lines[6:23])))
stopifnot(
  all(round(a2$b, 3) == ref[seq(1, 18, 2)]), all(round(a2$se, 3) == ref[seq(2, 18, 2)]),
  all(a2$n == scan(text = substring(lines[25], 2), quiet = TRUE)),
  all(round(a2$adj, 3) == scan(text = substring(lines[26], 5), quiet = TRUE))
)
save_result(a2, "A2")

# The figure check needs cell counts from the unmodified analysis.
write.csv(analysis$final, "reproduction/results/figure1_source.csv", row.names = FALSE)
