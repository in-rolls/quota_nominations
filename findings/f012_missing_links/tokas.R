Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))
library(clubSandwich)
# Apply one proposed 2015 link at both workbook reads. Preserve the deposit.
patch <- function(x) {
  i <- with(x, which(ElectionYear == 2012 & CommonName == 166 & WardPosition == 1))
  stopifnot(
    length(i) == 1, x$MCDCandidateName[i] == "parmila tokas", x$ACNumber[i] == 44,
    x$IsContestedEver[i] == "No", x$Match2015[i] == "No"
  )
  x$IsContestedEver[i] <- x$Match2015[i] <- "Yes"
  x$ACCandidateName2015[i] <- "Parmila Tokas"
  x$Postion2015[i] <- "1"
  x$Party2015[i] <- "AAAP"
  x
}
rebuild_tokas <- function(patch = identity) {
  origin <- normalizePath("data/deposit")
  run <- tempfile("tokas-", tmpdir = normalizePath("data"))
  dir.create(run)
  stopifnot(file.copy(file.path(origin, "1_RawData"), run, recursive = TRUE))
  dir.create(file.path(run, "2_ProcessedData"))
  prior <- setwd(run)
  on.exit(setwd(prior))
  code <- readLines(file.path(origin, "3_Scripts", "DataPrep.R"), warn = FALSE)
  skip <- grepl("^(library\\(logr\\)|log_open\\(|log_close\\(|setwd\\()", code)
  reads <- grep("AE_WomenManualMatch.xls", code, fixed = TRUE)
  stopifnot(sum(skip) == 6, identical(reads, c(139L, 1240L)))
  dump("patch", file = "patch.R", envir = environment())
  code[reads] <- paste(code[reads], 'source("patch.R")', c("cand <- patch(cand)", "mcd <- patch(mcd)"), sep = "\n")
  writeLines(code[!skip], "build.R")
  status <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", "build.R"),
    stdout = "build.log", stderr = "build.err"
  )
  if (status != 0) stop("Inspect ", run)
  run
}
run <- rebuild_tokas(patch)
panel <- function(path) {
  load(path)
  subset(as.data.frame(wardac2), w.nwards == 4)
}
a <- panel("data/wardac2023.RData")
b <- panel(file.path(run, "2_ProcessedData/wardac2023.RData"))
stopifnot(nrow(a) == 229, identical(a[c("Year", "w.acno")], b[c("Year", "w.acno")]))
changed <- do.call(rbind, lapply(names(a), function(k) {
  stopifnot(identical(is.na(a[[k]]), is.na(b[[k]])))
  j <- which(a[[k]] != b[[k]])
  if (length(j)) {
    data.frame(
      ac = a$w.acno[j], year = a$Year[j], field = k,
      original = a[[k]][j], linked = b[[k]][j]
    )
  }
}))
print(changed)
stopifnot(all(changed$ac == 44 & changed$year == 2015), sum(b$everpriorfmaj) == 16)
write.csv(changed, "findings/f012_missing_links/results/tokas_cells.csv", row.names = FALSE)
ys <- c("everpriorfmod", "everpriorfper", "everpriorfmaj", "everpriorfmajper", "ftotnewcandmajmod")
fit <- function(x, version) {
  do.call(rbind, lapply(ys, function(y) {
    m <- lm(reformulate(c("w.reswomen", "factor(w.acno)", "factor(Year)"), y), x)
    stopifnot(nobs(m) == 229)
    t <- coef_test(m, vcov = "CR2", cluster = x$w.acno, coefs = 2)
    se <- sqrt(vcovCR(m, cluster = x$w.acno, type = "CR0")[2, 2])
    scale <- if (grepl("per$", y)) 1 else 100
    data.frame(version, y,
      points = scale * t$beta, se0 = scale * se,
      p_normal = 2 * pnorm(-abs(t$beta / se)), se2 = scale * t$SE, p_satt = t$p_Satt
    )
  }))
}
out <- rbind(fit(a, "original"), fit(b, "linked"))
print(out, digits = 6)
write.csv(out, "findings/f012_missing_links/results/tokas_models.csv", row.names = FALSE)
unlink(run, recursive = TRUE)
