#!/usr/bin/env python3
"""preview_all.png: every white icon, grouped and labeled, plus the color swatches."""
import os, sys
from PIL import Image, ImageDraw, ImageFont
ROOT = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ROOT)
import icons as I

def font(sz, bold=False):
    if bold:
        candidates = (
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
            r"C:\Windows\Fonts\segoeuib.ttf",
            r"C:\Windows\Fonts\arialbd.ttf",
        )
    else:
        candidates = (
            "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
            r"C:\Windows\Fonts\segoeui.ttf",
            r"C:\Windows\Fonts\arial.ttf",
        )
    for p in candidates:
        if os.path.exists(p):
            return ImageFont.truetype(p, sz)
    return ImageFont.load_default()

def load(name, folder):
    if folder == "swatch":
        return Image.open(os.path.join(ROOT, "swatch", "png", name + ".png")).convert("RGBA")
    ext = ".png" if folder == "png" else ".tga"
    return Image.open(os.path.join(ROOT, folder, name + ext)).convert("RGBA")

BG, LAB, SEC = (20, 20, 26), (215, 215, 222), (245, 245, 250)
SWATCH_BAND = (92, 94, 102)
groups = [
    ("Set 1", I.SET1),
    ("Set 2 - plain", I.SET2),
    ("Set 2 - circled (_circle)", [n + "_circle" for n in I.SET2]),
    ("Set 3", I.SET3),
]
NWHITE = len(I.SET1) + len(I.SET2) * 2 + len(I.SET3)
COLS, CW, CH, PAD = 9, 128, 104, 20
W = PAD * 2 + COLS * CW
SW, SH = 128, 96

def rows(n, c): return (n + c - 1) // c

SCOLS, SCW, SCH = 14, (W - 2 * PAD) // 14, 66
H = 70
for _, names in groups:
    H += 40 + rows(len(names), COLS) * CH
H += 48 + rows(len(I.SWATCHES), COLS) * SH
for _ in (24, 16):
    H += 44
    for _, names in groups:
        H += 22 + rows(len(names), SCOLS) * SCH
H += PAD
img = Image.new("RGB", (W, H), BG)
d = ImageDraw.Draw(img)
d.text((PAD, 20), f"OneWoW icons - {NWHITE} white icons, plus {len(I.SWATCHES)} solid swatches (circle and square)", font=font(22, True), fill=SEC)
y = 70
fl = font(11)
for title, names in groups:
    d.text((PAD, y + 8), title, font=font(19, True), fill=SEC)
    y += 40
    for i, n in enumerate(names):
        x = PAD + (i % COLS) * CW
        yy = y + (i // COLS) * CH
        ic = load(n, "png")
        img.paste(ic, (x + (CW - 64) // 2, yy), ic)
        tw = d.textlength(n, font=fl)
        d.text((x + (CW - tw) / 2, yy + 72), n, font=fl, fill=LAB)
    y += rows(len(names), COLS) * CH

d.line((0, y + 4, W, y + 4), fill=(60, 60, 72))
d.text((PAD, y + 14), "Swatches - solid color, not for tinting (circle + square)", font=font(19, True), fill=SEC)
y += 48
band_top = y
band_h = rows(len(I.SWATCHES), COLS) * SH
d.rectangle((0, band_top, W, band_top + band_h), fill=SWATCH_BAND)
for i, (name, _color) in enumerate(I.SWATCHES):
    x = PAD + (i % COLS) * SW
    yy = y + (i // COLS) * SH
    circ = load("circle_" + name, "swatch").resize((40, 40), Image.LANCZOS)
    sq = load("square_" + name, "swatch").resize((40, 40), Image.LANCZOS)
    img.paste(circ, (x + 14, yy), circ)
    img.paste(sq, (x + 62, yy), sq)
    tw = d.textlength(name, font=fl)
    d.text((x + (SW - tw) / 2, yy + 48), name, font=fl, fill=(20, 20, 24))
y += band_h

for size, folder, label in ((24, "tga", "Actual 24 px (from the 64x64 TGA), magnified 2x"),
                            (16, "tga_32", "Actual 16 px (from the 32x32 TGA), magnified 2x")):
    d.line((0, y + 4, W, y + 4), fill=(60, 60, 72))
    d.text((PAD, y + 14), label, font=font(17, True), fill=SEC)
    y += 44
    for title, names in groups:
        d.text((PAD, y), title, font=font(12), fill=(160, 160, 175))
        y += 22
        for i, n in enumerate(names):
            x = PAD + (i % SCOLS) * SCW
            yy = y + (i // SCOLS) * SCH
            ic = load(n, folder).resize((size, size), Image.LANCZOS)
            tile = Image.new("RGBA", (size, size), BG + (255,))
            tile.alpha_composite(ic)
            big = tile.resize((size * 2, size * 2), Image.NEAREST)
            img.paste(big, (x + (SCW - size * 2) // 2, yy + (48 - size * 2) // 2))
        y += rows(len(names), SCOLS) * SCH
img.save(os.path.join(ROOT, "preview_all.png"))
print(img.size)
