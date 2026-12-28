#!/usr/bin/env python3
import json
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

text_path, metadata_path, output_dir = map(Path, sys.argv[1:])
metadata_root = ET.parse(metadata_path).getroot()
suras_node = metadata_root.find("suras")
if suras_node is None:
    raise SystemExit("Tanzil metadata is missing <suras>")

metadata = {}
for node in suras_node.findall("sura"):
    number = int(node.attrib["index"])
    metadata[number] = {
        "number": number,
        "name": node.attrib["name"],
        "ayahCount": int(node.attrib["ayas"]),
        "revelationType": node.attrib.get("type", ""),
        "revelationOrder": int(node.attrib.get("order", "0")),
        "rukus": int(node.attrib.get("rukus", "0")),
    }

if len(metadata) != 114:
    raise SystemExit(f"Expected 114 surahs in metadata, found {len(metadata)}")

verses = {number: [] for number in range(1, 115)}
for raw_line in text_path.read_text(encoding="utf-8").splitlines():
    line = raw_line.strip()
    if not line or line.startswith("#"):
        continue
    parts = line.split("|", 2)
    if len(parts) != 3:
        raise SystemExit(f"Unexpected Tanzil line format: {line[:80]!r}")
    surah_number, ayah_number = int(parts[0]), int(parts[1])
    if surah_number not in verses:
        raise SystemExit(f"Unexpected surah number: {surah_number}")
    if ayah_number != len(verses[surah_number]) + 1:
        raise SystemExit(f"Non-sequential ayah numbering at {surah_number}:{ayah_number}")
    # Preserve the publisher's verse string verbatim; no normalization or edits.
    verses[surah_number].append(parts[2])

result = []
total = 0
for number in range(1, 115):
    info = metadata[number]
    actual = len(verses[number])
    if actual != info["ayahCount"]:
        raise SystemExit(
            f"Surah {number} ({info['name']}): metadata says {info['ayahCount']}, text has {actual}"
        )
    total += actual
    info["ayahs"] = verses[number]
    result.append(info)

if total != 6236:
    raise SystemExit(f"Expected 6236 verses, found {total}")

output_dir.mkdir(parents=True, exist_ok=True)
(output_dir / "quran.json").write_text(
    json.dumps(result, ensure_ascii=False, separators=(",", ":")),
    encoding="utf-8",
)
print(f"Validated {len(result)} surahs and {total} verses; wrote quran.json")
