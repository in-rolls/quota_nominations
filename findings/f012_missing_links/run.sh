#!/bin/sh
set -eu
git -C "${DELHI_ARCHIVE:-../local_elections_delhi}" show 872818b2bf89f6b75d4579d5ddbdb5129d63cb64:data/extracted/2012/results_mirror.csv > data/mirror.csv.part
echo "5f14c812bae6f07bedf13cf1b8abbd1fef4509b798cc2ebff8300e289bc19124  data/mirror.csv.part" | shasum -a 256 -c -
mv data/mirror.csv.part data/mirror.csv
Rscript findings/f012_missing_links/municipal_returns.R
Rscript findings/f012_missing_links/tokas.R
Rscript findings/f012_missing_links/check.R
