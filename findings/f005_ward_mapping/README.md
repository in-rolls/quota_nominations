# Rebuild the 2012 ward correction independently of the 2007 scenario

### Published evidence

[AJPS · Table 3, sample row](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Any female candidate

The number below is the observation count for the nomination model.

The table reports **229**. One ward mapping changes the analysis sample. This check isolates the 2012 mapping from a separate earlier-year scenario.

## Implications

Moving ward 212 from constituency 57 to 55 in 2012 adds four observations and changes the nomination estimate from 10.20 to 10.34 points. The result survives.

The [2012 crosswalk, p. 7](https://sec.delhi.gov.in/sites/default/files/SEC/universal-tab/district_election_officers-2012.pdf#page=7) supports the 2012 change. Extending it to 2007 gives 235 observations. Keep that scenario separate. Both comparisons preserve the outcome coding.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f005_ward_mapping/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/20)

[check.R](check.R) · [cells.csv](results/cells.csv) · [counts.csv](results/counts.csv) · [models.csv](results/models.csv) · [ward212.csv](results/ward212.csv) · [run.sh](run.sh)
