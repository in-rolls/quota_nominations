source("findings/f012_missing_links/tokas.R")
# Both variants run the same preparation script at both workbook reads.
babbar <- function(x) {
  i <- which(x$ACNumber == 29 & x$MCDCandidateName == "anita babbar")
  stopifnot(
    length(i) == 3, setequal(x$ElectionYear[i], c(2007, 2012, 2017)),
    all(x$Position2008[i] == "8"), all(x$Party2008[i] == "IND"),
    all(x$Match2008[i] == "Yes")
  )
  x$Position2008[i] <- "2"
  x$Party2008[i] <- "INC"
  x$ACCandidateName2008[i] <- "Dr. Anita Babbar"
  x
}
rebuild <- function(both) {
  patch_fn <- if (both) {
    # Inline both transformations for the isolated child process.
    body_pair <- substitute(function(x) B(T(x)), list(B = babbar, T = patch))
    eval(body_pair)
  } else {
    babbar
  }
  path <- rebuild_tokas(patch_fn)
  result <- panel(file.path(path, "2_ProcessedData/wardac2023.RData"))
  unlink(path, recursive = TRUE)
  result
}
only <- rebuild(FALSE)
joint <- rebuild(TRUE)
stopifnot(
  identical(a[c("Year", "w.acno")], only[c("Year", "w.acno")]),
  identical(a[c("Year", "w.acno")], joint[c("Year", "w.acno")])
)
i <- with(a, w.acno == 29 & Year == 2008)
stopifnot(
  sum(i) == 1, all(only$everpriorfmaj == a$everpriorfmaj + i),
  all(joint$everpriorfmaj == b$everpriorfmaj + i),
  all(only$everpriorfmod == a$everpriorfmod),
  all(only$ftotnewcandmajmod == a$ftotnewcandmajmod - i)
)
z <- rbind(out, fit(only, "Babbar"), fit(joint, "both"))
z$version[z$version == "linked"] <- "Tokas"
z$lower <- z$points - qnorm(.975) * z$se0
z$upper <- z$points + qnorm(.975) * z$se0
print(subset(z, y == "everpriorfmaj"))
write.csv(z, "findings/f021_tilak_nagar/results/babbar_models.csv", row.names = FALSE)
