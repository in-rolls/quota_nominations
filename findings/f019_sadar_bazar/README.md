# Distinguish the two Sadar Bazar ballot entries and trace both IDs

### Published evidence

[AJPS · Table 1, sample row](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Dependent variable is whether local politician contests state election.

Table 1 note. The number below is the municipal candidacy count in columns 1–2.

The table reports **7,530**. The Sadar Bazar records test the identity links behind the career indicator. The paper does not discuss these two people individually.

## Implications

A proposed switch from the independent to the BJP runner-up preserves the any-year indicator. The next-major-ticket gap changes by about 0.03 points.

Track both Jai Parkash entries in 2013 through their state IDs, parties and subsequent contests. Keep the proposed choice separate from the workbook.

The [2017 municipal profile](https://www.myneta.info/delhi2017/candidate.php?candidate_id=1697) lists three earlier or later Assembly declarations. The amounts match the BJP candidate in [2008](https://www.myneta.info/dl2008/candidate.php?candidate_id=2), [2013](https://myneta.info/delhi2013/candidate.php?candidate_id=19) and [2020](https://www.myneta.info/delhi2020/candidate.php?candidate_id=9180). Those records also agree on the named relative. The [2013 independent](https://www.myneta.info/delhi2013/candidate.php?candidate_id=376) lists a different relative. Reported ages on the BJP records do not advance exactly with elapsed time. We rely on the combined evidence and retain both IDs.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f019_sadar_bazar/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/41)

[check.R](check.R) · [sadar_choices.csv](results/sadar_choices.csv) · [sadar_effect.csv](results/sadar_effect.csv) · [run.sh](run.sh)
