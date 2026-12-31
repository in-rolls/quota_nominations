# Test how much Table 4 depends on one record or constituency

### Published evidence

[AJPS · Table 4, col. 3](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Receives major party nomination

The table reports **.059**. The published baseline is .011. This is an influence analysis of the small event count, not a claim that an observation should be dropped.

## Implications

Omitting one constituency at a time leaves Table 4.3 positive, between 4.33 and 6.60 points. A changed candidate link is a different exercise.

The analysis enumerates 68 constituency omissions, 15 existing events and 36 possible additions among nomination rows. This measures dependence on individual records. It supplies no reason to exclude any particular observation.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f013_influence/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/29)

[check.R](check.R) · [influence.csv](results/influence.csv) · [influence_tokas.csv](results/influence_tokas.csv) · [run.sh](run.sh)
