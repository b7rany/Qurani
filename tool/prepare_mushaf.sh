#!/usr/bin/env bash
set -euo pipefail

readonly VERSION="v1.1.2"
readonly BASE_URL="https://github.com/quran-ws/quran-svg/releases/download/${VERSION}"
readonly SVG_URL="${BASE_URL}/hafs-kfqc-svg-br.zip"
readonly SVG_SHA256="995a54cc55bb74767e1eb204338bea16f8c6853fec9b1fa17afab9b9f0429282"
readonly JSON_URL="${BASE_URL}/hafs-kfqc-json.zip"
readonly JSON_SHA256="27dd192cec6b5f919ffd6e7df5216464aa57a671e326fc1a37a9d82dee3f6c13"
readonly OUTPUT_DIR="assets/mushaf/hafs"
readonly JSON_DIR="${OUTPUT_DIR}/json"

if ! command -v brotli >/dev/null 2>&1; then
  echo "brotli is required. Install it with: sudo apt-get install brotli"
  exit 1
fi

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

mkdir -p "$OUTPUT_DIR" "$JSON_DIR"

echo "Downloading official Hafs/KFQC SVG bundle ${VERSION}..."
curl --fail --location --retry 3 --retry-delay 2 \
  --connect-timeout 30 --max-time 900 \
  "$SVG_URL" --output "$tmp_dir/hafs-kfqc-svg-br.zip"
echo "${SVG_SHA256}  $tmp_dir/hafs-kfqc-svg-br.zip" | sha256sum --check

echo "Downloading the matching page-to-ayah metadata..."
curl --fail --location --retry 3 --retry-delay 2 \
  --connect-timeout 30 --max-time 180 \
  "$JSON_URL" --output "$tmp_dir/hafs-kfqc-json.zip"
echo "${JSON_SHA256}  $tmp_dir/hafs-kfqc-json.zip" | sha256sum --check

unzip -q "$tmp_dir/hafs-kfqc-svg-br.zip" -d "$tmp_dir/svg-extracted"
unzip -q "$tmp_dir/hafs-kfqc-json.zip" -d "$tmp_dir/json-extracted"

echo "Extracting the 604 Hafs pages and their ayah metadata..."
for number in $(seq -w 1 604); do
  source_svg="$(find "$tmp_dir/svg-extracted" -type f -name "${number}.svg.br" -print -quit)"
  source_json="$(find "$tmp_dir/json-extracted" -type f -name "${number}.json" -print -quit)"

  if [[ -z "$source_svg" ]]; then
    echo "Missing source page: ${number}.svg.br" >&2
    exit 1
  fi
  if [[ -z "$source_json" ]]; then
    echo "Missing ayah metadata: ${number}.json" >&2
    exit 1
  fi

  brotli --decompress --stdout "$source_svg" > "$OUTPUT_DIR/${number}.svg"
  cp "$source_json" "$JSON_DIR/${number}.json"
done

python3 - "$OUTPUT_DIR" <<'PY'
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

directory = Path(sys.argv[1])
pages = sorted(directory.glob("*.svg"))

if len(pages) != 604:
    raise SystemExit(f"Expected 604 SVG pages, found {len(pages)}")

for expected, page in enumerate(pages, start=1):
    if page.stem != f"{expected:03d}":
        raise SystemExit(f"Unexpected page sequence at {page.name}")
    if page.stat().st_size == 0:
        raise SystemExit(f"Empty page: {page.name}")
    try:
        root = ET.parse(page).getroot()
    except ET.ParseError as error:
        raise SystemExit(f"Invalid SVG XML in {page.name}: {error}")
    if not root.tag.endswith("svg"):
        raise SystemExit(f"Unexpected root element in {page.name}: {root.tag}")

print("Verified all 604 Hafs/KFQC SVG pages.")
PY

python3 tool/build_mushaf_page_index.py \
  "$JSON_DIR" "$OUTPUT_DIR/page_index.json"

echo "Bundled verified Mushaf artwork and exact page-to-ayah mapping."
