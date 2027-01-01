# Table 4 reverses the column descriptions in its note

[AJPS, p. 527](https://doi.org/10.1111/ajps.12840). The note says “Outcomes in even columns are measured as 1” for qualifying cases and assigns percentages to odd columns.

![Table 4, including the outcome labels and the note](../../evidence/promotion_table.png)

## Implications

The headings match the data. The note should say **odd columns are indicators and even columns are percentages**. This correction leaves the estimates unchanged.

| Column | Outcome in the 229 elections | Distinct values | Estimate |
|---|---|---:|---:|
| 1 | Any qualifying municipal woman runs | 2 | 0.105 |
| 2 | Percentage of ballot rows | 16 | 1.035 |
| 3 | Any qualifying woman gets a major-party ticket | 2 | 0.059 |
| 4 | Percentage of ballot rows | 11 | 0.730 |

The deposited `3_Scripts/DataAnalysis.R` lines 75–84 and 162–176 identify the models and their order. The [check](check.R) reconstructs the denominators from state returns. Both percentage columns reach 20. The two indicator columns contain only zero and one. All four slopes and baseline means match the printed numbers to three decimals. See [the separate question about individual promotion rates](../f026_promotion_pool/README.md).

## Reproduce

After `make reproduce`, run `sh findings/f031_table_four_note/run.sh` from the repository root. [Full precision results](results/columns.csv)
