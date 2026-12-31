#!/bin/sh
set -eu
python3 findings/f023_age_screen/age_screen.py ../eci_results/data/reference/tcpd/TCPD_AE_All_States_2026-7-26.csv.gz
Rscript findings/f023_age_screen/check.R
