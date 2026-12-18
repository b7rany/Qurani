from pathlib import Path
import re
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets" / "images" / "qurani_icon.jpg"
OUTPUT = ROOT / "assets" / "images" / "qurani_icon.png"
RES = ROOT / "android" / "app" / "src" / "main" / "res"

def make_fallback_logo():
    size = 1024
    image = Image.new("RGB", (size, size), "#073B32")
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((54, 54, 970, 970), radius=190, outline="#D9B96E", width=24)
    draw.rounded_rectangle((88, 88, 936, 936), radius=160, outline="#A98945", width=5)
    # Crescent and a small star.
    draw.ellipse((710, 155, 830, 275), fill="#E8CF91")
    draw.ellipse((750, 135, 855, 250), fill="#073B32")
    draw.regular_polygon((875, 185, 28), 5, rotation=-90, fill="#E8CF91")
    # Open Qur'an: two warm pages, dark green center seam, and page rules.
    gold = "#E8CF91"
    paper = "#FFF8E8"
    draw.polygon([(190, 410), (475, 465), (475, 790), (190, 720)], fill=paper, outline=gold)
    draw.polygon([(475, 465), (830, 400), (830, 710), (475, 790)], fill=paper, outline=gold)
    draw.line((475, 465, 475, 790), fill=gold, width=18)
    for y in (515, 570, 625, 680):
        draw.line((245, y, 430, y + 42), fill="#B79B63", width=9)
        draw.line((525, y + 38, 775, y - 10), fill="#B79B63", width=9)
    draw.arc((160, 365, 860, 835), 8, 172, fill=gold, width=18)
    image.save(OUTPUT, format="PNG", optimize=True)

try:
    image = Image.open(SOURCE).convert("RGB")
    image.verify()
    image = Image.open(SOURCE).convert("RGB")
except Exception:
    make_fallback_logo()
    image = Image.open(OUTPUT).convert("RGB")

if image.width != image.height:
    side = min(image.size)
    left = (image.width - side) // 2
    top = (image.height - side) // 2
    image = image.crop((left, top, left + side, top + side))
image.save(OUTPUT, format="PNG", optimize=True)

for density, size in {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}.items():
    folder = RES / density
    folder.mkdir(parents=True, exist_ok=True)
    icon = image.resize((size, size), Image.Resampling.LANCZOS)
    icon.save(folder / "ic_launcher.png", format="PNG", optimize=True)
    rounded = icon.convert("RGBA")
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, size - 1, size - 1), fill=255)
    rounded.putalpha(mask)
    rounded.save(folder / "ic_launcher_round.png", format="PNG", optimize=True)

adaptive = RES / "mipmap-anydpi-v26"
for name in ("ic_launcher.xml", "ic_launcher_round.xml"):
    target = adaptive / name
    if target.exists():
        target.unlink()

manifest = ROOT / "android" / "app" / "src" / "main" / "AndroidManifest.xml"
text = manifest.read_text(encoding="utf-8")
text = re.sub(r'android:label="[^"]*"', 'android:label="قرآني"', text)
if 'android:roundIcon=' not in text:
    text = text.replace('android:icon="@mipmap/ic_launcher"', 'android:icon="@mipmap/ic_launcher" android:roundIcon="@mipmap/ic_launcher_round"')
manifest.write_text(text, encoding="utf-8")
