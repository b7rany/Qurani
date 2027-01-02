#!/usr/bin/env python3
"""Raise Android compileSdk for current AndroidX plugin metadata requirements.

This changes compileSdk only. targetSdk and minSdk remain untouched.
"""
from pathlib import Path
import re

candidates = [
    Path("android/app/build.gradle.kts"),
    Path("android/app/build.gradle"),
]
gradle = next((path for path in candidates if path.exists()), None)
if gradle is None:
    raise SystemExit("Android app Gradle file not found")

content = gradle.read_text()
if gradle.suffix == ".kts":
    replacement = "    compileSdk = 36"
    pattern = r"(?m)^([ \t]*)compileSdk\s*=\s*\d+\s*$"
else:
    replacement = "    compileSdk 36"
    pattern = r"(?m)^([ \t]*)compileSdk\s+\d+\s*$"

match = re.search(pattern, content)
if match:
    indent = match.group(1)
    content = content[:match.start()] + indent + replacement.strip() + content[match.end():]
else:
    android = re.search(r"(?m)^([ \t]*)android\s*\{", content)
    if not android:
        raise SystemExit("Could not find android { } block")
    indent = android.group(1) + "    "
    content = content[:android.end()] + "\n" + indent + replacement.strip() + content[android.end():]

gradle.write_text(content)
print(f"Set compileSdk to 36 in {gradle}; targetSdk and minSdk were not changed.")
