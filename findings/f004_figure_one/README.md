# Rebuild Figure 1 from the candidate records with explicit denominators

### Published evidence

[AJPS · Figure 1, panel description](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> the AAP, the BJP, the INC

Check that the major-party group and its complement cover every eligible candidacy. This is a panel coverage and denominator check.

## Implications

Figure 1 assigns zero new male major-party nominees where a direct recount gives 244. The denominator for men rises from 2,375 to 2,619. The women’s counts survive.

The script sums an absent field, mtotnewcandmaj. R returns zero for a sum over NULL. Each independently counted category is compared with the generated figure data. Our recount chart uses percentages within party and gender, while the CSV also gives shares within gender.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f004_figure_one/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/19)

[check.R](check.R) · [exhibits_figure1.csv](results/exhibits_figure1.csv) · [exhibits_other_winners.csv](results/exhibits_other_winners.csv) · [figure1_recount.png](results/figure1_recount.png) · [run.sh](run.sh)

[Source excerpts and implications](../../evidence/README.md)
