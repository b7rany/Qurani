#!/usr/bin/env python3
import json
import sys
from pathlib import Path

source_path, output_dir = map(Path, sys.argv[1:])
source = json.loads(source_path.read_text(encoding="utf-8"))

if not isinstance(source, list) or len(source) != 114:
    raise SystemExit("Expected exactly 114 surahs in the approved Quran dataset")

expected_counts = [
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52,
    99, 128, 111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88,
    69, 60, 34, 30, 73, 54, 45, 83, 182, 88, 75, 85, 54, 53, 89,
    59, 37, 35, 38, 29, 18, 45, 60, 49, 62, 55, 78, 96, 29, 22,
    24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52, 44, 28, 28, 20,
    56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19, 26,
    30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5,
    4, 7, 3, 6, 3, 5, 4, 5, 6,
]

result = []
total = 0
seen_pages = set()
for expected_number, item in enumerate(source, start=1):
    number = int(item.get("number", 0))
    name = item.get("name", {}).get("ar")
    verses = item.get("verses")
    if number != expected_number or not name or not isinstance(verses, list):
        raise SystemExit(f"Invalid surah metadata at position {expected_number}")
    if len(verses) != expected_counts[expected_number - 1]:
        raise SystemExit(f"Unexpected ayah count in surah {expected_number}: {len(verses)}")

    ayahs = []
    for expected_ayah, verse in enumerate(verses, start=1):
        if int(verse.get("number", 0)) != expected_ayah:
            raise SystemExit(f"Non-sequential ayah numbering at {number}:{expected_ayah}")
        arabic = verse.get("text", {}).get("ar")
        page = int(verse.get("page", 0))
        juz = int(verse.get("juz", 0))
        if not arabic or not 1 <= page <= 604 or not 1 <= juz <= 30:
            raise SystemExit(f"Invalid text/page/juz metadata at {number}:{expected_ayah}")
        ayahs.append(arabic)
        seen_pages.add(page)
        total += 1

    revelation = item.get("revelation_place", {}).get("en", "").lower()
    result.append({
        "number": number,
        "name": name,
        "ayahCount": len(ayahs),
        "revelationType": "Meccan" if revelation.startswith("meccan") else "Medinan",
        "revelationOrder": int(item.get("revelation_order", 0)),
        "rukus": int(item.get("rukus_count", item.get("rukus", 0)) or 0),
        "ayahs": ayahs,
    })

if total != 6236:
    raise SystemExit(f"Expected 6,236 ayahs, found {total}")
if seen_pages != set(range(1, 605)):
    raise SystemExit("The dataset does not cover all 604 Madinah Mushaf pages")

output_dir.mkdir(parents=True, exist_ok=True)
output = output_dir / "quran.json"
output.write_text(json.dumps(result, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
print(f"Validated 114 surahs, {total} ayahs, 604 pages and 30 juz; wrote {output}")
