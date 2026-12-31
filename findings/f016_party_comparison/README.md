# Separate party contributions to the pooled nomination estimates

### Published evidence

[AJPS · Table 3, col. 1](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Major party nomination

The table reports **.102**. The printed result pools parties. The decomposition is exploratory and allows parties to nominate women in the same race.

## Implications

The pooled estimate is 10.20 points. The BJP estimate is 12.65 points and the estimate for any other major party is 0.12 points. Four overlapping races explain why these do not sum.

The check estimates direct party contrasts, including adjustments for three comparisons. It also restricts the analysis to races in which all three parties fielded candidates. These exploratory comparisons do not establish a party mechanism. Run the promotion-pool check first. Input is the [event ledger](../f026_promotion_pool/results/career_events.csv).

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f016_party_comparison/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/35)

[check.R](check.R) · [party_effects.csv](results/party_effects.csv) · [party_tickets.csv](results/party_tickets.csv) · [run.sh](run.sh)
