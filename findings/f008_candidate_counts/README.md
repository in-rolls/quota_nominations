# Verify the denominator of candidate shares against actual candidacies

### Published evidence

[AJPS · Table 3, col. 2](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Female candidate (%)

The table reports **1.297**. The share requires a count of candidates. A ballot option that names no person changes the denominator without changing who received a nomination.

## Implications

The 229 races include 163 none-of-the-above rows. Removing them changes percentage denominators while leaving the presence of a woman nominee unchanged.

Recount people from the TCPD general-election returns, including candidates outside the two sex categories. Compare with the original panel by election and constituency. The vote-share check separately reports the coefficient changes.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f008_candidate_counts/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/23)

[check.R](check.R) · [candidate_denominators.csv](results/candidate_denominators.csv) · [run.sh](run.sh)
