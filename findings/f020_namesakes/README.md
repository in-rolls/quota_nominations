# Screen all recorded links for same-ballot namesakes

### Published evidence

[AJPS · Table 1, sample row](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Dependent variable is whether local politician contests state election.

Table 1 note. The number below is the municipal candidacy count in columns 1–2.

The table reports **7,530**. The same name can point to multiple entries on a single ballot. The proposed screen flags ambiguous links for review, without rejecting them automatically.

## Implications

Sixteen of 505 links select a state candidate with an exact namesake after normalization. Across eleven distinct ballot selections the workbook always picks the lowest-ranked namesake. These are review flags.

The sibling candidate_namesakes package supplies the parser and matching rules. A second check compares the pairs with its released TCPD data. The same person can appear in multiple municipal years. The denominator for distinct selections removes those repetitions.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f020_namesakes/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/44)

[check.R](check.R) · [namesakes.py](namesakes.py) · [reproduce_pairs.py](reproduce_pairs.py) · [namesakes.csv](results/namesakes.csv) · [prior_pairs.csv](results/prior_pairs.csv) · [run.sh](run.sh)
