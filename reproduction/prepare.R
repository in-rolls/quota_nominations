# The original script clears the global workspace and uses save.image().
# Use a child process and a fresh output directory so a missing build
# product cannot be silently replaced by a deposited intermediate.
library(clubSandwich)
dir.create("data/prep", recursive = TRUE, showWarnings = FALSE)
dir.create("reproduction/results", showWarnings = FALSE)
rebuild <- function() {
  origin <- normalizePath("data/deposit")
  run <- tempfile("run-", tmpdir = normalizePath("data/prep"))
  dir.create(run)
  stopifnot(file.copy(file.path(origin, "1_RawData"), run, recursive = TRUE))
  dir.create(file.path(run, "2_ProcessedData"))
  Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))
  prior <- setwd(run)
  on.exit(setwd(prior))
  code <- readLines(file.path(origin, "3_Scripts", "DataPrep.R"), warn = FALSE)
  skip <- grepl("^(library\\(logr\\)|log_open\\(|log_close\\(|setwd\\()", code)
  stopifnot(sum(skip) == 6)
  writeLines(code[!skip], "build.R")
  status <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", "build.R"),
    stdout = "build.log", stderr = "build.err"
  )
  if (status != 0) stop("Inspect ", file.path(run, "build.log"))
  run
}
run <- rebuild()
original <- "data/deposit/2_ProcessedData"
rebuilt <- file.path(run, "2_ProcessedData")
files <- list.files(original, pattern = "[.]RData$")
stopifnot(length(files) == 9, identical(files, list.files(rebuilt)))
read_one <- function(dir, name) {
  e <- new.env()
  vars <- setdiff(load(file.path(dir, name), envir = e), ".Random.seed")
  stopifnot(length(vars) == 1)
  as.data.frame(e[[vars]])
}
checks <- do.call(rbind, lapply(files, function(name) {
  a <- read_one(original, name)
  b <- read_one(rebuilt, name)
  stopifnot(identical(dim(a), dim(b)), identical(names(a), names(b)))
  ok <- vapply(seq_along(a), function(j) {
    x <- a[[j]]
    y <- b[[j]]
    if (is.factor(x)) x <- as.character(x)
    if (is.factor(y)) y <- as.character(y)
    identical(is.na(x), is.na(y)) && isTRUE(all.equal(x, y, check.attributes = FALSE, tolerance = 1e-12))
  }, logical(1))
  if (!all(ok)) stop(name, " changed columns: ", paste(names(a)[!ok], collapse = ", "))
  data.frame(file = name, rows = nrow(a), columns = ncol(a), matching = sum(ok))
}))
write.csv(checks, "reproduction/results/prep_files.csv", row.names = FALSE)
print(checks)
unlink(run, recursive = TRUE)
