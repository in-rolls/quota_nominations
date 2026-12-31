# Distinguish Anita Babbar from the independent namesake and rebuild Table 4

### Published evidence

[AJPS · Table 4, col. 3](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Receives major party nomination

The table reports **.059**. This checks two proposed link changes jointly. The printed estimate is the comparison point. The paper does not name the individual cases here.

## Implications

The proposed Babbar link alone gives 5.42 points instead of 5.94 in Table 4.3. Combined with Tokas the estimate is 4.15 points (SE 3.08). All estimates use the same 229 rows.

The 2007 Congress winner of ward 114 is linked to the eighth-place independent in 2008. The proposed alternative is the second-place Congress candidate. Both workbook reads are changed in isolated builds. The script uses the Tokas rebuild helper and reports each link separately.

[Reporting from the 2008 count](https://www.rediff.com/news/report/delhi-bjp-veteran-beats-daughter-in-law/20081208.htm) identifies the councilor as the Congress candidate. The [2012](https://myneta.info/mcd2012/candidate.php?candidate_id=526) and [2017](https://myneta.info/delhi2017/candidate.php?candidate_id=2330) municipal records agree with the Congress candidate on the named relative and age progression. The independent names another relative. Only the 2007 record predates this state contest. This depends on the [missing-link check](../f012_missing_links/README.md).

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f021_tilak_nagar/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/45)

[check.R](check.R) · [babbar_models.csv](results/babbar_models.csv) · [run.sh](run.sh)
