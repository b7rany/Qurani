#!/usr/bin/env python3
"""Enable core library desugaring required by flutter_local_notifications."""
from pathlib import Path
import re

candidates = [
    Path("android/app/build.gradle.kts"),
    Path("android/app/build.gradle"),
]
gradle = next((p for p in candidates if p.exists()), None)
if gradle is None:
    raise SystemExit("Android app Gradle file not found")

text = gradle.read_text()
is_kotlin = gradle.suffix == ".kts"

if is_kotlin:
    enabled = "isCoreLibraryDesugaringEnabled = true"
    dependency = 'coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")'
    block_open = "dependencies {"
else:
    enabled = "coreLibraryDesugaringEnabled true"
    dependency = "coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'"
    block_open = "dependencies {"

if enabled not in text:
    match = re.search(r"(?m)^([ \t]*)compileOptions\s*\{", text)
    if match:
        indent = match.group(1) + "    "
        insert_at = match.end()
        text = text[:insert_at] + "\n" + indent + enabled + text[insert_at:]
    else:
        match = re.search(r"(?m)^([ \t]*)android\s*\{", text)
        if not match:
            raise SystemExit("Could not find android { } block")
        indent = match.group(1) + "    "
        block = "\n" + indent + "compileOptions {\n" + indent + "    " + enabled + "\n" + indent + "}\n"
        text = text[:match.end()] + block + text[match.end():]

if dependency not in text:
    match = re.search(r"(?m)^([ \t]*)dependencies\s*\{", text)
    if match:
        indent = match.group(1) + "    "
        text = text[:match.end()] + "\n" + indent + dependency + text[match.end():]
    else:
        # Flutter's generated Kotlin DSL template may omit dependencies entirely.
        text = text.rstrip() + "\n\n" + block_open + "\n    " + dependency + "\n}\n"

gradle.write_text(text)
print(f"Enabled core library desugaring in {gradle}.")
