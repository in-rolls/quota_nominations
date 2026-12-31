.PHONY: restore reproduce

restore:
	Rscript -e 'renv::restore(prompt = FALSE)'

reproduce:
	sh reproduction/restore.sh
	sh reproduction/fetch.sh
	Rscript reproduction/prepare.R
	Rscript reproduction/tables.R
