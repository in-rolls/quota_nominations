deposit <- normalizePath("data/deposit")
elections <- read.csv(file.path(deposit, "1_RawData/TCPD_GE_Delhi_2020-2-23.csv"))
elections <- subset(elections, Poll_No == 0 & Sex %in% c("M", "F"))
elections$major <- elections$Party %in% c("AAAP", "AAP", "INC", "BJP")
elections$woman <- as.integer(elections$Sex == "F")
elections$winner <- elections$Position == 1
elections$all <- TRUE
elections$previous <- c("2008" = 2003, "2013" = 2008, "2015" = 2013, "2020" = 2015)[as.character(elections$Year)]
elections$following <- c("2008" = 2013, "2013" = 2015, "2015" = 2020)[as.character(elections$Year)]
elections$past <- as.integer(elections$Recontest)
