#!/bin/sh
set -eu
file=data/2025.xlsx
rev=9f9d7c6bca33f86a8b9534dad62c2fc8ad1eb014
url=https://www.eci.gov.in/eci-backend/public//all_files/election_report/NCT_of_Delhi_Legislative_Assembly_Election_2025_2025/10-Detailed_Results_1744913508.xlsx
hash=4a296a2d1079ea4d221b99c07f7a78f7556a914b39065e65847913d30386a547
if [ ! -f "$file" ]; then
    git -C "${ECI_ARCHIVE:-../eci_results}" show "$rev:data/raw/eci_reports/delhi_2025/Detailed_Results.xlsx" > "$file.part" ||
        curl -fsSL "$url" -o "$file.part"
    echo "$hash  $file.part" | shasum -a 256 -c -s
    mv "$file.part" "$file"
fi
echo "$hash  $file" | shasum -a 256 -c -
