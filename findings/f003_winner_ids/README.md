# Check split and reused candidate IDs against distinct return outcomes

### Published evidence

[AJPS · Table 2, col. 3](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> Incumbents

The table reports **−.310**. A forward return requires following the same person. Split and shared identifiers are tested separately from the timing issue.

## Implications

Reviewing nine transitions raises observed returns from 9 to 12 of 12 female winning candidacies and from 158 to 164 of 198 male winning candidacies. Eleven of the women returned on major tickets and ten with the same party.

The reviewed links are in [the transition ledger](winner_links.csv). Two women won more than once, leaving ten distinct women. Reused IDs can also create false returns. Six records share an ID with another entry on the same ballot. Multiple seats in one year alone do not establish a collision.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f003_winner_ids/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/18)

[check.R](check.R) · [career_collisions.csv](results/career_collisions.csv) · [career_links.csv](results/career_links.csv) · [career_ticket_types.csv](results/career_ticket_types.csv) · [career_winners.csv](results/career_winners.csv) · [run.sh](run.sh) · [winner_links.csv](winner_links.csv)
