# Account for unclassified nominations in Appendix A16

### Published evidence

[AJPS · Table 3, major-party block · related Appendix A16 analysis](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Major party nomination

[Deposited output](https://doi.org/10.7910/DVN/9XPV4I) · `4_Output/AppendixTable_A16.txt`

> Forward caste OBC SC Muslim

These four column labels identify the subgroup totals being reconciled. This checks whether the A16 subgroup totals cover that pool before applying any additional classifications.

## Implications

Three major-party nominations are absent from the four Appendix A16 components. Two occur in 2013 and one in 2015. The overall nomination outcome is unaffected.

The ledger keeps the unmatched cases visible. The separate proposed-link scenario uses earlier Congress winners and the current ticket for a party switch. It does not establish the missing classifications independently.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f010_subgroups/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/25)

[check.R](check.R) · [A16_coverage.csv](results/A16_coverage.csv) · [prep_A16.csv](results/prep_A16.csv) · [run.sh](run.sh)
