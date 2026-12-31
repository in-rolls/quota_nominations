# Compare clustered inference on the same 229 observations

### Published evidence

[AJPS](https://doi.org/10.1111/ajps.12840) · Table 3 · [deposit](https://doi.org/10.7910/DVN/9XPV4I)

> Any female candidate

## Implications

The 10.20-point estimate on 229 rows gives p = .038 with an unadjusted clustered variance and normal reference, .052 with a leverage adjustment and .093 with the supplied reconstruction’s degrees-of-freedom adjustment.

The comparison holds the sample fixed at each step. The 235-row version extends the mapping repair to 2007. The larger standard error mostly comes from counting fixed effects in the adjustment. This can be conservative when fixed effects are nested in clusters. The CR2 interval on 229 rows runs from −0.09 to +20.48 points. The optional ZIP check compares the supplied data against all 235 rows. Run `Rscript findings/f025_uncertainty/check.R data/external/goyal_evidence_audit.zip` with the separately supplied archive.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f025_uncertainty/run.sh`. See the [study instructions](../../README.md) for external inputs.

[check.R](check.R) · [table3_inference.csv](results/table3_inference.csv) · [run.sh](run.sh)
