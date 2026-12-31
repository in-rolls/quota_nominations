#!/bin/sh
set -eu
mkdir -p data
rev=4d04fe996fcf1553db9b5df4a525264d18824f34
while read -r id path name hash; do
    file=data/$name
    if [ ! -f "$file" ]; then
        git -C "${ARCHIVE:-../local_elections}" show "$rev:data/reference/goyal_9xpv4i/$path" > "$file.part" ||
            curl -fsSL "https://dataverse.harvard.edu/api/access/datafile/$id?format=original" -o "$file.part"
        echo "$hash  $file.part" | shasum -a 256 -c -
        mv "$file.part" "$file"
    fi
    echo "$hash  $file" | shasum -a 256 -c -
done < reproduction/inputs.txt
