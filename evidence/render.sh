#!/bin/sh
set -eu
shasum -a 256 -c "$(dirname "$0")/sources.sha256"
pdftoppm -f 61 -singlefile -r 144 -x 74 -y 466 -W 1236 -H 118 -png delhi.pdf filings
pdftoppm -f 1 -singlefile -r 144 -x 2 -y 44 -W 646 -H 856 -png figure.pdf men
pdftoppm -f 1 -singlefile -r 144 -x 240 -y 914 -W 900 -H 86 -png figure.pdf legend
pdftoppm -f 11 -singlefile -r 144 -x 606 -y 1002 -W 504 -H 152 -png ajps.pdf promotion_claim
pdftoppm -f 12 -singlefile -r 144 -x 82 -y 86 -W 1028 -H 328 -png ajps.pdf promotion_table
pdftoppm -f 11 -singlefile -r 144 -x 606 -y 1230 -W 504 -H 228 -png ajps.pdf retention_claim
pdftoppm -f 12 -singlefile -r 144 -x 82 -y 438 -W 1028 -H 306 -png ajps.pdf retention_table
pdftoppm -f 12 -singlefile -r 144 -x 82 -y 1130 -W 502 -H 178 -png ajps.pdf organizing
pdftoppm -f 12 -singlefile -r 144 -x 82 -y 770 -W 502 -H 76 -png ajps.pdf retention_continued
