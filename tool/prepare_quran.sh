#!/usr/bin/env bash
set -euo pipefail

readonly OUT="assets/quran"
readonly TEXT_URL="https://tanzil.net/pub/download/index.php?quranType=uthmani&outType=txt-2&marks=true&sajdah=true&tatweel=true&agree=true"
readonly TEXT_SHA256="6933e133dd56db778c801bf738848454e43648105a151e8d84d86a7cae39ec5f"
readonly META_URL="https://tanzil.net/res/text/metadata/quran-data.xml"

mkdir -p "$OUT"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl --fail --location --retry 3 --connect-timeout 30 --max-time 180 \
  "$TEXT_URL" -o "$tmp/quran-uthmani.txt"
echo "$TEXT_SHA256  $tmp/quran-uthmani.txt" | sha256sum --check

curl --fail --location --retry 3 --connect-timeout 30 --max-time 90 \
  "$META_URL" -o "$tmp/quran-data.xml"

python3 tool/build_quran_assets.py "$tmp/quran-uthmani.txt" "$tmp/quran-data.xml" "$OUT/quran.json"

cp "$tmp/quran-uthmani.txt" "$OUT/tanzil-uthmani-source.txt"
cp "$tmp/quran-data.xml" "$OUT/tanzil-metadata-source.xml"
echo "Bundled verified Tanzil Uthmani text and metadata."
