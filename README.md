# Local political representation as a pathway to power

[AJPS article](https://doi.org/10.1111/ajps.12840) · [Dataverse V1](https://doi.org/10.7910/DVN/9XPV4I) · [Source manifest](upstream/dataverse_v1/README.md)

## Computational reproduction

All [nine processed datasets](reproduction/results/prep_files.csv) matched on dimensions, names, missingness and values to tolerance 1e−12 after normalizing factors. The [20 R text tables](reproduction/results/exhibits_tables.csv) matched the archive byte for byte. The table run uses the deposited datasets. Separately rebuilding them from raw files makes missing preparation outputs visible. The [A2 reconstruction](reproduction/results/exhibits_A2.csv) matches all nine Stata regressions at printed precision.

The supplied R scripts assume the authors’ Dropbox path. The review redirects file paths and removes logging and workspace clearing where necessary. Preparation runs in a child process with an empty output directory. The scripts regenerated Figures 1 and A2. Native Stata, manual maps and a complete comparison against the typeset appendix remain outstanding. Agreement with archived output does not validate the underlying candidate links.

## Reproduce

Use R with the [locked packages](renv.lock), jq, Git, curl and shasum. From the project root run `make restore` and `make reproduce`. Restoration prefers a sibling [local_elections archive](https://github.com/in-rolls/local_elections/tree/4d04fe996fcf1553db9b5df4a525264d18824f34) and falls back to Dataverse. Files are checked against SHA-256 digests. Original data and working copies stay in ignored storage. The lock records the review environment. A fresh download of every package has not been tested.
