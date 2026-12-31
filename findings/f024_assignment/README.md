# Reconstruct the 2012 reservation rule and test the joint comparison

### Published evidence

[AJPS](https://doi.org/10.1111/ajps.12840) · Table 3 · [deposit](https://doi.org/10.7910/DVN/9XPV4I)

> Any female candidate

## Implications

All 272 assignments reproduce from population shares and ward order after the ward 212 repair. Comparing three seats with one also changes whether the SC seat is reserved for a woman.

The [official order, pp. 3–4](https://sec.delhi.gov.in/sites/default/files/SEC/circulars-orders/notification-regarding-reservation-seats-2012_1.pdf) ranks constituencies by Scheduled Caste population share within corporations. Among the 46 with an SC ward, the three-versus-one difference changes by +28.31 points (SE 11.99) from 2008 to the average of 2013 and 2015. The initial difference is −14.07 points. This joint comparison remains positive. With one prior period it is hard to assess parallel trends.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f024_assignment/run.sh`. See the [study instructions](../../README.md) for external inputs.

[check.R](check.R) · [assignment_2012.csv](results/assignment_2012.csv) · [assignment_counts.csv](results/assignment_counts.csv) · [assignment_extremes.csv](results/assignment_extremes.csv) · [run.sh](run.sh)
