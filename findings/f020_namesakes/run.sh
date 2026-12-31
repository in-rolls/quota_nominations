#!/bin/sh
set -eu
Rscript findings/f020_namesakes/check.R
"$(cd ../candidate_namesakes && pwd)/.venv/bin/python" findings/f020_namesakes/namesakes.py
"$(cd ../candidate_namesakes && pwd)/.venv/bin/python" findings/f020_namesakes/reproduce_pairs.py
