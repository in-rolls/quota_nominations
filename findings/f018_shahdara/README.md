# Trace the Shahdara workbook link to the fourth-place candidate

### Published evidence

[AJPS · Table 1, col. 1](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Dependent variable is whether local politician contests state election.

Table 1 note. The number below is the coefficient on gender in column 1.

The table reports **−.059**. The Shahdara link tests whether the municipal and state records identify the same person. The individual match is in the workbook, not a named claim in the article.

## Implications

A 53-year-old municipal winner is linked three years later to a 27-year-old. The fourth-place candidate is 55 and matches the asset declaration. Both are independents, so this does not change Table 4.3.

The [municipal profile](https://www.myneta.info/mcd2012/candidate.php?candidate_id=2062) and the three state ballot entries distinguish ranks 4, 9 and 10. Ranks 9 and 10 also share a state ID. The discrepancy affects the inferred history even though the contest year is correct.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f018_shahdara/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/40)

[check.R](check.R) · [shahdara.csv](results/shahdara.csv) · [run.sh](run.sh)
