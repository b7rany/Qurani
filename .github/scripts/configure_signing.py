"""يضبط توقيع release لمشروع Android المولَّد بـ `flutter create`.

يعمل فقط إذا وُجدت أسرار التوقيع الأربعة في المتغيرات البيئية.
وإلا يترك البناء كما هو (توقيع debug) دون أن يفشل.
"""
import base64
import os
import pathlib
import sys

REQUIRED = ["KEYSTORE_BASE64", "KEYSTORE_PASSWORD", "KEY_ALIAS", "KEY_PASSWORD"]

missing = [name for name in REQUIRED if not os.environ.get(name)]
if missing:
    print("::notice::أسرار التوقيع غير مكتملة (" + ", ".join(missing) + ") - سيُوقَّع الـ APK بمفتاح debug.")
    sys.exit(0)

android = pathlib.Path("android")
app = android / "app"
kts = app / "build.gradle.kts"
groovy = app / "build.gradle"

if kts.exists():
    gradle, is_kts = kts, True
elif groovy.exists():
    gradle, is_kts = groovy, False
else:
    print("::warning::لم أجد ملف build.gradle - تم تخطي ضبط التوقيع.")
    sys.exit(0)

text = gradle.read_text(encoding="utf-8")

if is_kts:
    loader = (
        "import java.util.Properties\n"
        "val keystoreProperties = Properties()\n"
        'val keystorePropertiesFile = rootProject.file("key.properties")\n'
        "if (keystorePropertiesFile.exists()) {\n"
        "    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }\n"
        "}\n\n"
    )
    signing_block = (
        "    signingConfigs {\n"
        '        create("release") {\n'
        '            keyAlias = keystoreProperties["keyAlias"] as String\n'
        '            keyPassword = keystoreProperties["keyPassword"] as String\n'
        '            storeFile = file(keystoreProperties["storeFile"] as String)\n'
        '            storePassword = keystoreProperties["storePassword"] as String\n'
        "        }\n"
        "    }\n\n"
    )
    old_use = 'signingConfig = signingConfigs.getByName("debug")'
    new_use = 'signingConfig = signingConfigs.getByName("release")'
else:
    loader = (
        "def keystoreProperties = new Properties()\n"
        'def keystorePropertiesFile = rootProject.file("key.properties")\n'
        "if (keystorePropertiesFile.exists()) {\n"
        "    keystorePropertiesFile.withReader('UTF-8') { reader -> keystoreProperties.load(reader) }\n"
        "}\n\n"
    )
    signing_block = (
        "    signingConfigs {\n"
        "        release {\n"
        "            keyAlias keystoreProperties['keyAlias']\n"
        "            keyPassword keystoreProperties['keyPassword']\n"
        "            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null\n"
        "            storePassword keystoreProperties['storePassword']\n"
        "        }\n"
        "    }\n\n"
    )
    old_use = "signingConfig signingConfigs.debug"
    new_use = "signingConfig signingConfigs.release"

android_marker = "android {\n"
if old_use not in text or android_marker not in text:
    print("::warning::تغيّر قالب Gradle ولم أجد المواضع المتوقعة - تم تخطي ضبط التوقيع (سيُوقَّع بمفتاح debug).")
    sys.exit(0)

text = text.replace(android_marker, loader + android_marker + signing_block, 1)
text = text.replace(old_use, new_use, 1)

(app / "upload-keystore.jks").write_bytes(base64.b64decode(os.environ["KEYSTORE_BASE64"]))
(android / "key.properties").write_text(
    "storePassword={}\nkeyPassword={}\nkeyAlias={}\nstoreFile=upload-keystore.jks\n".format(
        os.environ["KEYSTORE_PASSWORD"], os.environ["KEY_PASSWORD"], os.environ["KEY_ALIAS"]
    ),
    encoding="utf-8",
)
gradle.write_text(text, encoding="utf-8")
print("تم ضبط توقيع release في " + str(gradle))
