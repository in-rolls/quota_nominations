#!/bin/sh
set -eu
shasum -a 256 -c "$(dirname "$0")/sources.sha256"
pdftoppm -f 61 -singlefile -r 144 -x 74 -y 466 -W 1236 -H 118 -png delhi.pdf filings
pdftoppm -f 1 -singlefile -r 144 -x 2 -y 44 -W 646 -H 856 -png figure.pdf men
pdftoppm -f 1 -singlefile -r 144 -x 240 -y 914 -W 900 -H 86 -png figure.pdf legend
