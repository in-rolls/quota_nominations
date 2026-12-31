# Use both Aam Aadmi Party codes in Appendix A6

### Published evidence

[AJPS · Figure 1, party list · related Appendix A6 analysis](https://onlinelibrary.wiley.com/doi/10.1111/ajps.12840)

> the AAP, the BJP, the INC

[Deposited output](https://doi.org/10.7910/DVN/9XPV4I) · `4_Output/AppendixTable_A6.txt`

> Contest state elections on major party nomination

The second column is sensitive to how party codes are interpreted. The A6 script tests a particular spelling of the AAP code. This check asks whether the administrative aliases recover the same party.

## Implications

Recognizing both AAP and AAAP raises the Appendix A6 event count from ten to twelve among 972 women. The major-party coefficient changes from −0.55 to −1.09 points.

Farhana Anjum and A Dhanwati Chandela A are the two additional cases. The comparison uses the original election window, covariates and clustering.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f007_party_codes/run.sh`. See the [study instructions](../../README.md) for external inputs. [Earlier review](https://github.com/in-rolls/delhi_careers/pull/22)

[check.R](check.R) · [appendix_A6_tickets.csv](results/appendix_A6_tickets.csv) · [career_A6.csv](results/career_A6.csv) · [run.sh](run.sh)
