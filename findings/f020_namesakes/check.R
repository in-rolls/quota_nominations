invisible(capture.output(source("R/careers.R")))
write.csv(l[c("i", "yr", "local", "y", "ac", "pos", "Candidate", "sex", "Sex")],
  "data/linked_names.csv",
  row.names = FALSE
)
