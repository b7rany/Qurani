#!/usr/bin/env python3
import json
import sys
from pathlib import Path

source_dir = Path(sys.argv[1])
output_path = Path(sys.argv[2])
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

        # The canonical Tanzil surah lengths are checked by build_quran_assets.py.
        # Here we advance using the known canonical verse counts.
        if expected_ayah > (7 if expected_surah == 1 else
                            286 if expected_surah == 2 else
                            200 if expected_surah == 3 else
                            176 if expected_surah == 4 else
                            120 if expected_surah == 5 else
                            165 if expected_surah == 6 else
                            206 if expected_surah == 7 else
                            75 if expected_surah == 8 else
                            129 if expected_surah == 9 else
                            109 if expected_surah == 10 else
                            123 if expected_surah == 11 else
                            111 if expected_surah == 12 else
                            43 if expected_surah == 13 else
                            52 if expected_surah == 14 else
                            99 if expected_surah == 15 else
                            128 if expected_surah == 16 else
                            111 if expected_surah == 17 else
                            110 if expected_surah == 18 else
                            98 if expected_surah == 19 else
                            135 if expected_surah == 20 else
                            112 if expected_surah == 21 else
                            78 if expected_surah == 22 else
                            118 if expected_surah == 23 else
                            64 if expected_surah == 24 else
                            77 if expected_surah == 25 else
                            227 if expected_surah == 26 else
                            93 if expected_surah == 27 else
                            88 if expected_surah == 28 else
                            69 if expected_surah == 29 else
                            60 if expected_surah == 30 else
                            34 if expected_surah == 31 else
                            30 if expected_surah == 32 else
                            73 if expected_surah == 33 else
                            54 if expected_surah == 34 else
                            45 if expected_surah == 35 else
                            83 if expected_surah == 36 else
                            182 if expected_surah == 37 else
                            88 if expected_surah == 38 else
                            75 if expected_surah == 39 else
                            85 if expected_surah == 40 else
                            54 if expected_surah == 41 else
                            53 if expected_surah == 42 else
                            89 if expected_surah == 43 else
                            59 if expected_surah == 44 else
                            37 if expected_surah == 45 else
                            35 if expected_surah == 46 else
                            38 if expected_surah == 47 else
                            29 if expected_surah == 48 else
                            18 if expected_surah == 49 else
                            45 if expected_surah == 50 else
                            60 if expected_surah == 51 else
                            49 if expected_surah == 52 else
                            62 if expected_surah == 53 else
                            55 if expected_surah == 54 else
                            78 if expected_surah == 55 else
                            96 if expected_surah == 56 else
                            29 if expected_surah == 57 else
                            22 if expected_surah == 58 else
                            24 if expected_surah == 59 else
                            13 if expected_surah == 60 else
                            14 if expected_surah == 61 else
                            11 if expected_surah == 62 else
                            11 if expected_surah == 63 else
                            18 if expected_surah == 64 else
                            12 if expected_surah == 65 else
                            12 if expected_surah == 66 else
                            30 if expected_surah == 67 else
                            52 if expected_surah == 68 else
                            52 if expected_surah == 69 else
                            44 if expected_surah == 70 else
                            28 if expected_surah == 71 else
                            28 if expected_surah == 72 else
                            20 if expected_surah == 73 else
                            56 if expected_surah == 74 else
                            40 if expected_surah == 75 else
                            31 if expected_surah == 76 else
                            50 if expected_surah == 77 else
                            40 if expected_surah == 78 else
                            46 if expected_surah == 79 else
                            42 if expected_surah == 80 else
                            29 if expected_surah == 81 else
                            19 if expected_surah == 82 else
                            36 if expected_surah == 83 else
                            25 if expected_surah == 84 else
                            22 if expected_surah == 85 else
                            17 if expected_surah == 86 else
                            19 if expected_surah == 87 else
                            26 if expected_surah == 88 else
                            30 if expected_surah == 89 else
                            20 if expected_surah == 90 else
                            15 if expected_surah == 91 else
                            21 if expected_surah == 92 else
                            11 if expected_surah == 93 else
                            8 if expected_surah == 94 else
                            8 if expected_surah == 95 else
                            19 if expected_surah == 96 else
                            5 if expected_surah == 97 else
                            8 if expected_surah == 98 else
                            8 if expected_surah == 99 else
                            11 if expected_surah == 100 else
                            11 if expected_surah == 101 else
                            8 if expected_surah == 102 else
                            3 if expected_surah == 103 else
                            9 if expected_surah == 104 else
                            5 if expected_surah == 105 else
                            4 if expected_surah == 106 else
                            7 if expected_surah == 107 else
                            3 if expected_surah == 108 else
                            6 if expected_surah == 109 else
                            3 if expected_surah == 110 else
                            5 if expected_surah == 111 else
                            4 if expected_surah == 112 else
                            5 if expected_surah == 113 else
                            6):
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
