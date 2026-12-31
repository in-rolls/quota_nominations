library(ggplot2)
load("data/wardac2023.RData")
source("R/state.R")
save_result <- function(x, name) {
  write.csv(x, paste0("findings/f004_figure_one/results/exhibits_", name, ".csv"), row.names = FALSE)
}
original <- elections
source_counts <- read.csv("reproduction/results/figure1_source.csv")
# Rebuild the original figure's categories independently of the saved panel.
histories <- as.data.frame(readxl::read_excel(file.path(deposit, "1_RawData/AE_WomenManualMatch.xls")))
pool <- subset(original, Year >= 2008 & !Constituency_No %in% c(38, 40))
pool$local <- FALSE
for (yr in unique(pool$Year)) {
  h <- subset(histories, IsContestedEver == "Yes" & ElectionYear < yr &
    histories[[paste0("Match", yr)]] == "Yes")
  pos <- paste0(if (yr == 2015) "Postion" else "Position", yr)
  pool$local[pool$Year == yr] <- with(subset(pool, Year == yr), paste(Constituency_No, Position)) %in%
    paste(h$ACNumber, h[[pos]])
}
pool$party <- ifelse(pool$major, "Major parties", "Small parties or Independents")
pool$gender <- ifelse(pool$woman == 1, "Women", "Men")
pool$background <- c("New", "Local", "State", "Local+State")[1 + pool$local + 2 * (pool$Contested > 1)]
fig <- merge(source_counts, aggregate(list(recount = pool$Year), pool[c("gender", "party", "background")], length),
  by = c("gender", "party", "background"), all = TRUE
)
fig$denominator <- ave(fig$recount, fig$gender, FUN = sum)
fig$all_percent <- 100 * fig$recount / fig$denominator
fig$party_percent <- 100 * fig$recount / ave(fig$recount, fig$gender, fig$party, FUN = sum)
stopifnot(
  nrow(fig) == 16, all(fig$recount - fig$number ==
    244 * (fig$gender == "Men" & fig$party == "Major parties" & fig$background == "New")),
  is.null(wardac2$mtotnewcandmaj)
)
save_result(fig, "figure1")
save_result(subset(original, Year >= 2008 & winner & !major,
  select = c(Year, Constituency_No, Candidate, Party)
), "other_winners")

# Recount from candidacies so a missing intermediate cannot become a zero.
stopifnot(
  !anyNA(fig[c("recount", "all_percent", "party_percent")]),
  !anyDuplicated(fig[c("gender", "party", "background")]),
  all(tapply(fig$recount, fig$gender, sum) == c(Men = 2619, Women = 278)),
  all(abs(tapply(fig$party_percent, list(fig$gender, fig$party), sum) - 100) < 1e-8)
)
fig$party <- ifelse(fig$party == "Major parties", "Major parties", "Small parties and independents")
fig$background <- factor(fig$background,
  levels = c("New", "State", "Local", "Local+State"),
  labels = c("Neither", "State only", "Local only", "Both")
)
chart <- ggplot(fig, aes(party_percent, background)) +
  geom_col(fill = "#176960", width = .68) +
  geom_text(aes(label = sprintf("%.1f%%  (%d)", party_percent, recount)),
    hjust = 0, nudge_x = 1.5, size = 3.4
  ) +
  facet_grid(party ~ gender) +
  scale_x_continuous(limits = c(0, 110), breaks = c(0, 25, 50, 75, 100)) +
  labs(
    title = "Prior electoral experience among Delhi assembly candidates",
    subtitle = "Each panel shows the share of candidacies in that party group and gender. Counts appear in parentheses.",
    x = "Share of candidacies (%)", y = NULL,
    caption = "2008–2020  |  68 constituencies  |  Municipal matches and state histories as recorded in the AJPS deposit"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    strip.text.y = element_text(angle = 0), panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank(), plot.title = element_text(face = "bold"),
    plot.caption = element_text(hjust = 0), plot.margin = margin(15, 18, 15, 15)
  )
ggsave("findings/f004_figure_one/results/figure1_recount.png", chart, width = 11, height = 5.8, dpi = 150, bg = "white")
