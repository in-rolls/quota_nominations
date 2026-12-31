# Label the interview response contrast as women minus men

### Source evidence

[AJPS · Figure A1, deposited regression output](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Female

The deposited output reports **+.025**. The displayed term is checked against the deposited Stata output and numeric coding. The sign reverses when expressed as women minus men.

## Implications

Expressing the Appendix A1 comparison as women minus men gives −2.47 points (SE 5.93). Reversing the reference category leaves p = .678.

The survey scripts compare respondent totals independently across files. Response is observable. Missing recruitment and mentorship responses prevent independent verification of those mechanisms. Hypothetical response bounds are labeled separately.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f011_survey_contrast/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/26)

[check.R](check.R) · [figure_A1_gender.png](results/figure_A1_gender.png) · [survey_a1.csv](results/survey_a1.csv) · [survey_a1_stata.csv](results/survey_a1_stata.csv) · [survey_activists.csv](results/survey_activists.csv) · [survey_hypothetical_gap.csv](results/survey_hypothetical_gap.csv) · [survey_possible_counts.csv](results/survey_possible_counts.csv) · [survey_response.csv](results/survey_response.csv) · [run.sh](run.sh)
