#!/usr/bin/env bash
set -euo pipefail

readonly OUT="assets/quran"
readonly DATA_URL="https://raw.githubusercontent.com/rn0x/Quran-Data/1341b85d7c5650bf12a0cb4e2da24a8342f1399f/data/mainDataQuran.json"

mkdir -p "$OUT"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Downloading the approved Quran Arabic dataset (pinned source revision)..."
curl --fail --location --retry 3 --retry-delay 2 \
  --connect-timeout 30 --max-time 180 \
  "$DATA_URL" -o "$tmp/mainDataQuran.json"

python3 tool/build_quran_assets.py "$tmp/mainDataQuran.json" "$OUT"

echo "Bundled verified Arabic Quran text from rn0x/Quran-Data."
