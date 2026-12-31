# Test the 2017 assignment rule in all 272 wards

### Published evidence

[AJPS](https://doi.org/10.1111/ajps.12840) · Table 3 · [deposit](https://doi.org/10.7910/DVN/9XPV4I)

> Any female candidate

## Implications

All eight four-ward constituencies with one or three women-reserved wards have an odd SC count. Three other odd-count constituencies have two women-reserved wards. All 17 with no SC ward have two.

Order wards by serial number separately for each corporation and SC category. Assign odd positions to women. This predicts all 272 deposited labels and agrees with the 31 four-ward observations in 2020. The check takes SC status as given. It establishes a constraint on comparisons. Bias would require that assignment also tracked other changes affecting nominations.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f030_assignment_2017/run.sh`. See the [study instructions](../../README.md) for external inputs.

[check.R](check.R) · [constituencies.csv](results/constituencies.csv) · [wards.csv](results/wards.csv) · [run.sh](run.sh)
