#!/usr/bin/env bash
# Download the raw data into raw/: CubeCobra's public JSON export (public bucket, no AWS CLI needed) and
# Scryfall's bulk card files. curl -R keeps the server's Last-Modified as the file's date (the README
# status shows it).
set -euo pipefail

BASE="https://cubecobra-public.s3.amazonaws.com"
mkdir -p raw

# <remote path> <local name>; 4 at a time. A failing curl fails the whole script (xargs -> exit 123).
xargs -P 4 -L 1 sh -c 'curl -fsSLR -o "raw/$2" "$0/$1"' "$BASE" <<'EOF'
export/cubes.json              cubes.json
export/indexToOracleMap.json   export_indexToOracle.json
cards/indexToOracle.json       cards_indexToOracle.json
cards/carddict.json            carddict.json
cards/metadatadict.json        metadatadict.json
cards/oracleToId.json          oracleToId.json
cards/manifest.json            manifest.json
cards/oracleTagDict.json       oracleTagDict.json
cards/oracleTagNames.json      oracleTagNames.json
EOF

# Scryfall: the bulk-data API names today's file (gzipped JSON Lines). Its API wants a User-Agent and an
# Accept header. oracle_cards = one object per card, default_cards = every printing.
UA="mtg-data-pipeline/1.0"
for type in oracle_cards default_cards; do
  curl -fsS -A "$UA" -H "Accept: application/json" -o "raw/scryfall_$type.json" \
    "https://api.scryfall.com/bulk-data/${type//_/-}"
  curl -fsSL -A "$UA" -o "raw/scryfall_$type.jsonl.gz" "$(jq -r .jsonl_download_uri "raw/scryfall_$type.json")"
done

echo "---- raw file sizes ----"
ls -lh raw/
