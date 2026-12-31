#!/bin/sh
set -eu
mkdir -p data/work
rev=4d04fe996fcf1553db9b5df4a525264d18824f34
jq -r '.[] | [.path, .label, .sha256, .url] | @tsv' upstream/dataverse_v1/deposit.json > data/work/data-index.tmp
trap 'rm -f data/work/data-index.tmp' EXIT
test "$(wc -l < data/work/data-index.tmp)" -eq 53
while read -r path label hash url; do
    case "$path" in
        */goyal_candidates.xlsx) name=1_RawData/$label ;;
        */sources/goyal_*) name=$label ;;
        *) name=${path#data/reference/goyal_9xpv4i/} ;;
    esac
    file=data/deposit/$name
    mkdir -p "$(dirname "$file")"
    if [ ! -f "$file" ]; then
        git -C "${ARCHIVE:-../local_elections}" show "$rev:$path" > "$file.part" ||
            curl -fsSL "$url" -o "$file.part"
        echo "$hash  $file.part" | shasum -a 256 -c -s
        mv "$file.part" "$file"
    fi
    echo "$hash  $file" | shasum -a 256 -c -
done < data/work/data-index.tmp
