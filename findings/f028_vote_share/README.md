# Separate the nomination and vote-share comparisons

### Deposited table wording

[AJPS](https://doi.org/10.1111/ajps.12840) · Table 6 · [deposit](https://doi.org/10.7910/DVN/9XPV4I)

> More women control local politics, more votes for women in state elections

## Implications

The 5.353-point increase in women’s vote share consists of 5.354 points on major tickets and −0.001 elsewhere. The pattern is consistent with a nomination channel.

Assigning each major-party woman her party’s male average that year gives 5.634 points. Seat selection makes this a descriptive benchmark. It cannot establish how voters would have responded to a different nominee in the same seat.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f028_vote_share/run.sh`. See the [study instructions](../../README.md) for external inputs.

[check.R](check.R) · [prep_outcomes.csv](results/prep_outcomes.csv) · [run.sh](run.sh)
