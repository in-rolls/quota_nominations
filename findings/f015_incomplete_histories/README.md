# Check for missing years within affirmative candidate histories

### Published evidence

[AJPS · Table 1, col. 1](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Dependent variable is whether local politician contests state election.

Table 1 note. The number below is the coefficient on gender in column 1.

The table reports **−.059**. A positive career flag can coexist with missing contest dates. The timing check distinguishes those two conditions.

## Implications

Six missing contest links appear across five men already marked as having state experience. Adding Nagpal’s earlier candidacies changes the next-major-ticket gap by about 0.03 points.

A repeated identifier is a lead. The [vacancy report](https://timesofindia.indiatimes.com/city/delhi/municipal-by-polls-stakes-high-for-bjp/articleshow/52258841.cms) supports the 2013 link. Four other links remain unresolved.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f015_incomplete_histories/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/33)

[check.R](check.R) · [missing_contests.csv](results/missing_contests.csv) · [nagpal_effect.csv](results/nagpal_effect.csv) · [run.sh](run.sh)
