# Check elapsed ages across the recorded municipal and state links

### Published evidence

[AJPS · Table 4, col. 3](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Receives major party nomination

The table reports **.059**. The age check tests the underlying links. All 14 comparable links for this column agree within one year. Wider screening flags are not an error count for this estimate.

## Implications

At a five-year cutoff, 52 of 289 comparable links are flagged. All 14 comparable links behind Table 4.3 agree within one year. The wider flag rate cannot be assigned to this estimate.

The [later TCPD file](https://github.com/Ayush12358/electoral-reservation/blob/8e9a5c6dadcc6bf84abcf74d83e0bb24b90981af/data/TCPD_AE_All_States_2026-7-26.csv.gz) supplies state ages. Check the file digest and all 3,030 vote totals. Two tied ranks switch positions and a changed name is excluded. Age agreement alone cannot validate an identity.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f023_age_screen/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/48)

[age_screen.py](age_screen.py) · [check.R](check.R) · [age_sensitivity.csv](results/age_sensitivity.csv) · [ages.csv](results/ages.csv) · [run.sh](run.sh)
