#!/usr/bin/env python3
"""Check every output: TGA header/format/orientation, pure-white RGB, no clipping, arrow directions."""
import os, struct, sys
import numpy as np
from PIL import Image, ImageChops
ROOT = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ROOT)
import icons as I
names = I.SET1 + I.SET2 + [n + "_circle" for n in I.SET2] + I.SET3
assert len(names) == len(I.SET1) + len(I.SET2) * 2 + len(I.SET3)
assert len(I.SWATCHES) == 25
bad = 0
for n in names:
    for folder, size in (("tga", 64), ("tga_32", 32)):
        p = os.path.join(ROOT, folder, n + ".tga")
        data = open(p, "rb").read()
        h = struct.unpack("<BBBHHBHHHHBB", data[:18])
        ok = h[2] == 2 and h[10] == 32 and h[11] == 0x08 and h[8] == size and h[9] == size and len(data) == 18 + size * size * 4
        im = Image.open(p); im.load(); im = im.convert("RGBA")
        a = np.array(im)
        ok = ok and (a[..., :3] == 255).all() and a[..., 3].max() == 255
        edge = max(a[0, :, 3].max(), a[-1, :, 3].max(), a[:, 0, 3].max(), a[:, -1, 3].max())
        if edge > 0: print("EDGE", folder, n, edge); ok = False
        if size == 64:
            ref = Image.open(os.path.join(ROOT, "png", n + ".png")).convert("RGBA")
            ok = ok and ImageChops.difference(im, ref).getbbox() is None
            # raw first row in file must be the bottom row of the image (bottom-left origin)
            bottom = ref.crop((0, 63, 64, 64)).tobytes()
            bgra = b"".join(bytes((bottom[i + 2], bottom[i + 1], bottom[i], bottom[i + 3])) for i in range(0, 256, 4))
            ok = ok and data[18:18 + 256] == bgra
        if not ok:
            bad += 1; print("BAD", folder, n)

def head_side(im, circled):
    a = np.array(im.convert("RGBA"))[..., 3]; S = a.shape[0]
    m = a > 96
    if circled:
        yy, xx = np.mgrid[0:S, 0:S]; c = (S - 1) / 2
        m = m & (((xx - c) ** 2 + (yy - c) ** 2) <= (0.36 * S) ** 2)
    rows, cols = m.sum(1), m.sum(0)
    ys, xs = np.nonzero(rows)[0], np.nonzero(cols)[0]
    hh, ww = ys[-1] - ys[0] + 1, xs[-1] - xs[0] + 1
    if hh >= ww:
        k = max(1, hh // 3)
        return "up" if rows[ys[0]:ys[0] + k].max() > rows[ys[-1] - k + 1:ys[-1] + 1].max() else "down"
    k = max(1, ww // 3)
    return "left" if cols[xs[0]:xs[0] + k].max() > cols[xs[-1] - k + 1:xs[-1] + 1].max() else "right"

for n in ("arrow_left", "arrow_right", "arrow_up", "arrow_down"):
    for nm in (n, n + "_circle"):
        res = []
        for folder, ext in (("tga", ".tga"), ("png", ".png"), ("tga_32", ".tga")):
            im = Image.open(os.path.join(ROOT, folder, nm + ext)); im.load()
            res.append(head_side(im, nm.endswith("_circle")))
        exp = n.split("_")[1]
        flag = "ok" if all(r == exp for r in res) else "WRONG"
        if flag != "ok": bad += 1
        print(f"{nm:20s} head points {res} -> {flag}")

def hex_rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))

for name, color in I.SWATCHES:
    rgb = hex_rgb(color)
    for kind in ("circle", "square"):
        fn = f"{kind}_{name}"
        for folder, size in (("tga", 64), ("tga_32", 32)):
            p = os.path.join(ROOT, "swatch", folder, fn + ".tga")
            data = open(p, "rb").read()
            h = struct.unpack("<BBBHHBHHHHBB", data[:18])
            ok = h[2] == 2 and h[10] == 32 and h[11] == 0x08 and h[8] == size and h[9] == size and len(data) == 18 + size * size * 4
            im = Image.open(p); im.load(); im = im.convert("RGBA")
            a = np.array(im)
            cx = cy = size // 2
            pix = tuple(int(v) for v in a[cy, cx])
            ok = ok and pix[3] == 255 and all(abs(int(pix[i]) - rgb[i]) <= 2 for i in range(3))
            if a[0, 0, 3] or a[0, -1, 3] or a[-1, 0, 3] or a[-1, -1, 3]:
                ok = False
            # A square fills its inset; a circle leaves that same inset corner clear.
            inset = max(1, int(size * 2 / 24) + 1)
            if kind == "circle":
                ok = ok and a[inset, inset, 3] == 0
            else:
                ok = ok and a[inset + 2, inset + 2, 3] == 255
            if size == 64:
                ref = Image.open(os.path.join(ROOT, "swatch", "png", fn + ".png")).convert("RGBA")
                ok = ok and ImageChops.difference(im, ref).getbbox() is None
            if not ok:
                bad += 1
                print("BAD swatch", folder, fn, "center", pix, "expected", rgb)
print("problems:", bad)
