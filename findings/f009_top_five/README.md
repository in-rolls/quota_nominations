# Report top-five counts and probabilities separately in Table 6

### Published evidence

[AJPS · Table 6, col. 6](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Women in top five

The table reports **.124**. The plural heading permits a count. This check distinguishes the number of women from an indicator for at least one, and traces the attempted cap in the code.

## Implications

Eleven observations contain two women in the top five. A count and an indicator for any woman therefore differ in those races.

The script separately removes none-of-the-above before ranking candidates. These are two distinct decisions. See the vote-share check for the model estimates.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f009_top_five/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/24)

[check.R](check.R) · [top_five_changes.csv](results/top_five_changes.csv) · [run.sh](run.sh)
