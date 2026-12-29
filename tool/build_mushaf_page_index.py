#!/usr/bin/env python3
import json
import sys
from pathlib import Path

source_dir = Path(sys.argv[1])
output_path = Path(sys.argv[2])
surah_counts = [
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52,
    99, 128, 111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88,
    69, 60, 34, 30, 73, 54, 45, 83, 182, 88, 75, 85, 54, 53, 89,
    59, 37, 35, 38, 29, 18, 45, 60, 49, 62, 55, 78, 96, 29, 22,
    24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52, 44, 28, 28, 20,
    56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19, 26,
    30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5,
    4, 7, 3, 6, 3, 5, 4, 5, 6,
]
if len(surah_counts) != 114 or sum(surah_counts) != 6236:
    raise SystemExit("Internal canonical surah-count table is invalid")

pages = []
seen = set()
expected_surah = 1
expected_ayah = 1
total = 0

for page_number in range(1, 605):
    source = source_dir / f"{page_number:03d}.json"
    if not source.is_file():
        raise SystemExit(f"Missing ayah map for page {page_number}: {source}")

    records = json.loads(source.read_text(encoding="utf-8"))
    if not isinstance(records, list) or not records:
        raise SystemExit(f"Page {page_number} has no ayah mapping")

    references = []
    for record in records:
        surah = int(record["surahNumber"])
        ayah = int(record["ayahNumber"])
        reference = (surah, ayah)
        if reference in seen:
            raise SystemExit(f"Duplicate ayah mapping: {surah}:{ayah}")
        if reference != (expected_surah, expected_ayah):
            raise SystemExit(
                f"Unexpected ayah order on page {page_number}: "
                f"expected {expected_surah}:{expected_ayah}, found {surah}:{ayah}"
            )

        seen.add(reference)
        references.append([surah, ayah])
        total += 1
        expected_ayah += 1
        if expected_ayah > surah_counts[expected_surah - 1]:
            expected_surah += 1
            expected_ayah = 1

    pages.append({"page": page_number, "ayahs": references})

if total != 6236 or expected_surah != 115 or expected_ayah != 1:
    raise SystemExit(
        f"Expected the complete 6,236-ayah sequence; found {total} references "
        f"(next expected {expected_surah}:{expected_ayah})"
    )

output_path.parent.mkdir(parents=True, exist_ok=True)
output_path.write_text(
    json.dumps(pages, ensure_ascii=False, separators=(",", ":")),
    encoding="utf-8",
)
print(f"Validated 604 pages and {total} sequential ayah references.")
