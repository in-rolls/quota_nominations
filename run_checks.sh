#!/bin/sh
set -eu
cd "$(dirname "$0")"
# Party comparisons read the event ledger. Tilak Nagar uses the Tokas helper.
sh findings/f026_promotion_pool/run.sh
for script in findings/f*/run.sh; do
    case "$script" in
      findings/f026_promotion_pool/run.sh) continue ;;
    esac
    echo "$script"
    sh "$script"
done
