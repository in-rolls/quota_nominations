# Archive the 2013 nomination papers and reproduce all 1,748 rows

### Published evidence

[AJPS · Table 1, sample row · source archive](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Dependent variable is whether local politician contests state election.

Table 1 note. The number below is the municipal candidacy count in columns 1–2.

The table reports **7,530**. This is supporting evidence for identity checks, not a claim about the number of nomination papers. Filing records and actual candidacies have different denominators.

## Implications

There are 1,748 filings and 1,124 distinct combinations of constituency, name, party, sex and age. Serials 659 and 660 have the same five fields in constituency 20. They do not demonstrate candidacy in two seats.

The [official summary](../../evidence/filings.png) is a filing snapshot. The record key is the statewide serial. Page 21 skips a local serial while statewide numbering continues. The check preserves this gap and verifies all 157 pages. Distinct field combinations do not identify distinct people. [Archived availability response](sources/2013/availability.json).

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f022_nomination_papers/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/46)

[nominations.py](nominations.py) · [nomination_papers_2013.csv](results/nomination_papers_2013.csv) · [run.sh](run.sh)

[Source excerpts and implications](../../evidence/README.md)
