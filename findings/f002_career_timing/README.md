# Separate earlier and later state contests in all four Table 1 models

### Published evidence

[AJPS · Table 1, col. 1](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Dependent variable is whether local politician contests state election.

Table 1 note. The number below is the coefficient on gender in column 1.

The table reports **−.059**. The indicator captures any state contest. The note does not impose a time order. This checks the stronger interpretation of progression from local to state office.

## Implications

109 of 390 municipal candidacies matched to a state contest have only earlier matches. Requiring a later contest reduces the Table 1 gap from 5.85 to 4.06 points. Requiring the next contest gives 2.54 points.

The workbook is cross-checked two ways, by the last affirmative year column and by a long list of state contests. Table 1 column 1 keeps 7,530 local candidacies. All four specifications preserve the direction. The original measure is appropriate for overlap across offices.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f002_career_timing/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/16)

[check.R](check.R) · [career_counts.csv](results/career_counts.csv) · [career_windows.csv](results/career_windows.csv) · [table1_timing.csv](results/table1_timing.csv) · [run.sh](run.sh)
