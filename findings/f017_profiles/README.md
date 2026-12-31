# Compare 504 municipal winner profiles with the state match workbook

### Published evidence

[AJPS · Table 1, sample row](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Dependent variable is whether local politician contests state election.

Table 1 note. The number below is the municipal candidacy count in columns 1–2.

The table reports **7,530**. Only municipal winners with available profiles enter this check. The linked profiles cannot establish coverage of all candidacies in the printed sample.

## Implications

Of 544 municipal winners, 504 have archived profiles. Among 20 comparisons for women, 13 asset totals agree exactly, six are unavailable and one merits review.

Checksums cover the manifest and each profile body in the [archived pages](https://github.com/in-rolls/local_elections/tree/3ce4c6df28320dd66687054af7c4495801c02f83/data/delhi/interim/qualification_audit). The profile archive excludes losers. A common affidavit source limits independence.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f017_profiles/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/38)

[check.R](check.R) · [no_profile.csv](results/no_profile.csv) · [profile_women.csv](results/profile_women.csv) · [profile_years.csv](results/profile_years.csv) · [run.sh](run.sh)
