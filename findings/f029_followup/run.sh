#!/bin/sh
set -eu
sh findings/f029_followup/fetch.sh
Rscript findings/f029_followup/check.R
