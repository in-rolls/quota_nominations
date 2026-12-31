# Enforce one observation per candidate and election in the A7 sensitivity analysis

### Published evidence

[AJPS · Table 2, col. 2 · related Appendix A7 analysis](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Major party candidates

[Deposited output](https://doi.org/10.7910/DVN/9XPV4I) · `4_Output/AppendixTable_A7.txt`

> Dependent variable: Woman recontests state elections..

The appendix output reports 184 observations. The check concerns the join behind this specific model. Table 2 supplies the broader survival context. The printed 184 observations correspond to 173 distinct complete candidacies.

## Implications

Appendix A7 contains 184 complete rows for 173 distinct candidacies. The coefficient on criminal allegations moves from 21.98 to 19.00 points when excess copies are removed.

DataPrep.R lines 117–129 join two files. Twelve missing keys are offset by twelve extra copies before complete-case selection. Nine keys have multiple matches. The check verifies that the repeated background values agree and that deduplication by candidate yields the same records as deduplication by model fields. Missing cases remain missing.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f006_a7_keys/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/21)

[check.R](check.R) · [exhibits_A7_duplicates.csv](results/exhibits_A7_duplicates.csv) · [exhibits_A7_keys.csv](results/exhibits_A7_keys.csv) · [run.sh](run.sh)
