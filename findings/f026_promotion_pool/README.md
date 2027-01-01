# Separate constituency events from candidate promotion rates

### Published evidence

[AJPS](https://doi.org/10.1111/ajps.12840) · Table 4 · [deposit](https://doi.org/10.7910/DVN/9XPV4I)

> Receives major party nomination

## Implications

Table 4.3 counts whether any qualifying woman gets a ticket in a constituency. Recent municipal candidacies yield ticket rates of 1/908, 5/1,457 and 7/1,172 at one, two and three reserved seats.

More eligible women can raise the probability of at least one nomination even if individual chances stay fixed. The alternative rates also rise but have few events. They count candidacies, including repeated exposure to the 2012 cohort. Two of the original 15 events involve an older cohort. Four involve previous state contestants. The estimate restricted to first state contests is 3.66 points (SE 1.98) in the panel check.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f026_promotion_pool/run.sh`. See the [study instructions](../../README.md) for external inputs.

[check.R](check.R) · [career_boundary.csv](results/career_boundary.csv) · [career_events.csv](results/career_events.csv) · [career_pool.csv](results/career_pool.csv) · [career_pool_models.csv](results/career_pool_models.csv) · [career_screen.csv](results/career_screen.csv) · [run.sh](run.sh)

[Published passage and table](../../evidence/ajps.md#promotion)
