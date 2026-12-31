# Later election records allow a descriptive check on the final cohort.
a <- read.csv("data/tcpd.csv")
w <- subset(a, Year == 2020 & Position == 1 & Sex == "F",
  select = c(Constituency_No, Candidate, Recontest)
)
v <- as.data.frame(readxl::read_excel("data/2025.xlsx", skip = 3, col_types = "text"))
v <- v[v$GENDER %in% "FEMALE", ]
v$name <- sub("^[0-9]+ +", "", v[["CANDIDATE NAME"]])
names20 <- toupper(w$Candidate)
names20[names20 == "PREETI TOMAR"] <- "PREETI JITENDER TOMAR"
stopifnot(nrow(w) == 8, all(sapply(names20, function(n) sum(v$name == n)) <= 1))
i <- match(names20, v$name)
w$listed2025 <- v$name[i]
w$ac2025 <- v[["AC NO."]][i]
w$party2025 <- v$PARTY[i]
stopifnot(sum(!is.na(i)) == 7)
write.csv(w, "findings/f029_followup/results/followup2025.csv", row.names = FALSE)
print(w)
