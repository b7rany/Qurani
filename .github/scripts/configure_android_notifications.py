#!/usr/bin/env python3
"""Add the Android manifest entries required for scheduled local notifications."""
from pathlib import Path
import xml.etree.ElementTree as ET

manifest_path = Path("android/app/src/main/AndroidManifest.xml")
if not manifest_path.exists():
    raise SystemExit(f"Android manifest not found: {manifest_path}")

ET.register_namespace("android", "http://schemas.android.com/apk/res/android")
ANDROID = "{http://schemas.android.com/apk/res/android}"
tree = ET.parse(manifest_path)
root = tree.getroot()

permissions = {
    "android.permission.INTERNET",
    "android.permission.POST_NOTIFICATIONS",
    "android.permission.RECEIVE_BOOT_COMPLETED",
}
existing_permissions = {
    item.get(ANDROID + "name")
    for item in root.findall("uses-permission")
}
for permission in sorted(permissions - existing_permissions):
    ET.SubElement(root, "uses-permission", {ANDROID + "name": permission})

application = root.find("application")
if application is None:
    raise SystemExit("Android manifest has no application element")

receivers = {
    item.get(ANDROID + "name"): item
    for item in application.findall("receiver")
}
scheduled = "com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"
if scheduled not in receivers:
    ET.SubElement(application, "receiver", {
        ANDROID + "name": scheduled,
        ANDROID + "exported": "false",
    })

boot = "com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver"
if boot not in receivers:
    receiver = ET.SubElement(application, "receiver", {
        ANDROID + "name": boot,
        ANDROID + "exported": "false",
    })
    intent_filter = ET.SubElement(receiver, "intent-filter")
    for action in (
        "android.intent.action.BOOT_COMPLETED",
        "android.intent.action.MY_PACKAGE_REPLACED",
        "android.intent.action.QUICKBOOT_POWERON",
        "com.htc.intent.action.QUICKBOOT_POWERON",
    ):
        ET.SubElement(intent_filter, "action", {ANDROID + "name": action})

tree.write(manifest_path, encoding="utf-8", xml_declaration=True)
print("Configured Android scheduled-notification manifest entries.")
