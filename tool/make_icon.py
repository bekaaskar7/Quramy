"""Рисует иконку Quramy и раскладывает её по папкам Android, iOS и web.
Запуск из корня проекта: python tool/make_icon.py"""
import json
from pathlib import Path

from PIL import Image, ImageDraw

INK, PAPER, RED = (36, 18, 77), (245, 242, 251), (255, 59, 78)
N = 1024


def draw(scale=1.0, bg=INK):
    """Штрихкод, который складывается в букву Q; красный луч сканера."""
    im = Image.new("RGBA", (N, N), bg)
    d = ImageDraw.Draw(im)
    r, hole, c = 330 * scale, 165 * scale, N / 2
    widths = [38, 20, 56, 24, 44, 20, 60, 26, 40, 20, 52]
    gap = (2 * r - sum(widths) * scale) / (len(widths) - 1)
    x = c - r
    for w in widths:
        w *= scale
        mid = x + w / 2 - c
        out = (r * r - mid * mid) ** 0.5 * 1.08
        inner = max(hole * hole - mid * mid, 0) ** 0.5
        parts = [(-out, -inner), (inner, out)] if inner else [(-out, out)]
        for a, b in parts:
            d.rounded_rectangle([x, c + a, x + w, c + b], 5, PAPER)
        x += w + gap
    # Хвостик буквы Q.
    d.line([c + 120 * scale, c + 130 * scale, c + 345 * scale, c + 355 * scale],
           bg if bg[-1:] != (0,) else INK, int(120 * scale))
    d.line([c + 130 * scale, c + 140 * scale, c + 335 * scale, c + 345 * scale],
           PAPER, int(70 * scale))
    d.rounded_rectangle([c - 400 * scale, c - 14 * scale, c + 400 * scale, c + 14 * scale], 14, RED)
    return im


def save(im, path, size):
    path.parent.mkdir(parents=True, exist_ok=True)
    im.resize((size, size), Image.LANCZOS).save(path)


full, safe = draw().convert("RGB"), draw(0.78)
res = Path("android/app/src/main/res")
for name, k in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
    save(full, res / f"mipmap-{name}/ic_launcher.png", int(48 * k))
    # Адаптивная иконка: система сама режет края по форме телефона.
    save(draw(0.72), res / f"mipmap-{name}/ic_launcher_foreground.png", int(108 * k))
(res / "mipmap-anydpi-v26").mkdir(exist_ok=True)
(res / "mipmap-anydpi-v26/ic_launcher.xml").write_text(
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
    '    <background android:drawable="@color/ic_launcher_background"/>\n'
    '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
    "</adaptive-icon>\n", encoding="utf-8")
(res / "values/ic_launcher_background.xml").write_text(
    '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
    '    <color name="ic_launcher_background">#24124D</color>\n</resources>\n', encoding="utf-8")

ios = Path("ios/Runner/Assets.xcassets/AppIcon.appiconset")
for i in json.loads((ios / "Contents.json").read_text())["images"]:
    if "filename" in i:
        side = float(i["size"].split("x")[0]) * float(i.get("scale", "1x")[:-1])
        save(full, ios / i["filename"], round(side))

for f, size, im in [("Icon-192", 192, full), ("Icon-512", 512, full),
                    ("Icon-maskable-192", 192, safe), ("Icon-maskable-512", 512, safe)]:
    save(im, Path(f"web/icons/{f}.png"), size)
save(full, Path("web/favicon.png"), 32)
save(full, Path("assets_src/icon_1024.png"), N)
