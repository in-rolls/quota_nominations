# Distinguish past participation from subsequent returns in Table 2 and A7

### Published evidence

[AJPS · Table 2, col. 3](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Incumbents

The table reports **−.310**. A field for prior candidacy runs in the opposite direction. This check follows winners forward instead.

## Implications

Table 2 reports a 31.01-point disadvantage for women winners. On cohorts with follow-up it is 13.04 points looking backward and 9.34 points looking forward with the original IDs (SE 18.16). The last comparison is imprecise.

The TCPD codebook item 40 defines Recontest against the preceding election. Rakhi Birla won in 2013 and returned in 2015. The flag is false in 2013 and true in 2015. Of 3,029 records, 3,024 agree with a previous-election ID lookup. Restricting the years and changing the direction are separate steps. Item 40 is in codebook_TPCD_GE_Delhi_2020-2-23.pdf in the deposit.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f001_forward_returns/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/17)

[check.R](check.R) · [exhibits_A7.csv](results/exhibits_A7.csv) · [exhibits_baseline.csv](results/exhibits_baseline.csv) · [exhibits_cohorts.csv](results/exhibits_cohorts.csv) · [exhibits_survival.csv](results/exhibits_survival.csv) · [exhibits_timing.csv](results/exhibits_timing.csv) · [exhibits_winners.csv](results/exhibits_winners.csv) · [run.sh](run.sh)
