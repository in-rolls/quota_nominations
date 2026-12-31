# Check 2020 winners against the 2025 ballot

### Published evidence

[AJPS](https://doi.org/10.1111/ajps.12840) · Table 2 · [deposit](https://doi.org/10.7910/DVN/9XPV4I)

> Incumbents

## Implications

Seven of the eight women elected in 2020 have name matches in the 2025 results, including one explicitly expanded name. The original data end in 2020.

The [Election Commission file](https://www.eci.gov.in/eci-backend/public//all_files/election_report/NCT_of_Delhi_Legislative_Assembly_Election_2025_2025/10-Detailed_Results_1744913508.xlsx) allows a separate follow-up. Name matches remain provisional. This screen alone cannot estimate the gender difference for the added cohort.

## Reproduce

Run `make reproduce` from the repository root, then `sh findings/f029_followup/run.sh`. See the [study instructions](../../README.md) for external inputs.

[check.R](check.R) · [fetch.sh](fetch.sh) · [followup2025.csv](results/followup2025.csv) · [run.sh](run.sh)
