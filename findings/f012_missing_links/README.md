# Check negative matches against later Assembly results

### Published evidence

[AJPS · Table 4, col. 3](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Receives major party nomination

The table reports **.059**. The model counts constituency elections with a qualifying nomination. An omitted link can change a zero to a one. The audit isolates that effect.

## Implications

The proposed Tokas link changes one of 229 constituency-election outcomes in Table 4.3. The estimate falls from 5.94 (SE 2.73) to 4.66 points (3.03). The one-ward baseline doubles from 1/91 to 2/91.

The [municipal vacancy report](https://timesofindia.indiatimes.com/city/delhi/municipal-by-polls-stakes-high-for-bjp/articleshow/52258841.cms) connects ward 166 to the 2015 Assembly winner. The script updates both reads of the workbook in a disposable copy. It compares all 2,423 municipal entries in 2012 against a mirrored results sheet. Requires the pinned local_elections_delhi commit in run.sh.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f012_missing_links/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/28)

[check.R](check.R) · [municipal_returns.R](municipal_returns.R) · [missing_link_effect.csv](results/missing_link_effect.csv) · [municipal_returns.csv](results/municipal_returns.csv) · [tokas_cells.csv](results/tokas_cells.csv) · [tokas_models.csv](results/tokas_models.csv) · [unlisted.csv](results/unlisted.csv) · [winner_screen.csv](results/winner_screen.csv) · [run.sh](run.sh) · [tokas.R](tokas.R)
