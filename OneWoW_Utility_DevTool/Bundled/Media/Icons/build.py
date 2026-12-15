#!/usr/bin/env python3
"""Build the OneWoW v2 icon set: svg/, png/ (64), tga/ (64), tga_32/ (32).
Needs resvg-py and Pillow, e.g.  ../onewow-icons/.venv/bin/python build.py"""
import io, os, shutil, struct, sys
ROOT = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ROOT)
import resvg_py
from PIL import Image
import icons as I

def render(svg_text, size):
    png = resvg_py.svg_to_bytes(svg_string=svg_text, width=size, height=size)
    im = Image.open(io.BytesIO(bytes(png))).convert("RGBA")
    a = im.getchannel("A")
    white = Image.new("L", im.size, 255)
    return Image.merge("RGBA", (white, white, white, a))  # pure white RGB, alpha-only edges

def render_rgba(svg_text, size):
    """Keep the SVG colours. Used for the solid swatches, which are not tinted."""
    png = resvg_py.svg_to_bytes(svg_string=svg_text, width=size, height=size)
    return Image.open(io.BytesIO(bytes(png))).convert("RGBA")

def write_tga(im, path):
    """32-bit uncompressed true-colour TGA, BGRA, bottom-left origin (descriptor 0x08)."""
    w, h = im.size
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, w, h, 32, 0x08)
    raw = im.tobytes()
    out = bytearray(header)
    for y in range(h - 1, -1, -1):
        row = raw[y * w * 4:(y + 1) * w * 4]
        for x in range(0, len(row), 4):
            r, g, b, a = row[x:x + 4]
            out += bytes((b, g, r, a))
    with open(path, "wb") as fh:
        fh.write(out)

def all_svgs(small):
    s1 = I.set1()
    s2 = I.set2(small=small)
    s3 = I.set3()
    out = {}
    for n in I.SET1:
        out[n] = I.plain_svg(n, s1[n])
    for n in I.SET2:
        out[n] = I.plain_svg(n, s2[n])
        out[n + "_circle"] = I.circle_svg(n, s2[n])
    for n in I.SET3:
        out[n] = I.plain_svg(n, s3[n])
    return out

def empty_dir(path):
    if os.path.isdir(path):
        shutil.rmtree(path)
    os.makedirs(path)

def build_swatches():
    root = os.path.join(ROOT, "swatch")
    for d in ("svg", "png", "tga", "tga_32"):
        empty_dir(os.path.join(root, d))
    n = 0
    for name, color in I.SWATCHES:
        for kind in ("circle", "square"):
            svg = I.swatch_svg(kind, name, color)
            fn = f"{kind}_{name}"
            with open(os.path.join(root, "svg", fn + ".svg"), "w", encoding="utf8", newline="\n") as fh:
                fh.write(svg)
            im64 = render_rgba(svg, 64)
            im64.save(os.path.join(root, "png", fn + ".png"))
            write_tga(im64, os.path.join(root, "tga", fn + ".tga"))
            write_tga(render_rgba(svg, 32), os.path.join(root, "tga_32", fn + ".tga"))
            n += 1
    return n

def main():
    for d in ("svg", "png", "tga", "tga_32"):
        empty_dir(os.path.join(ROOT, d))
    big = all_svgs(small=False)
    small = all_svgs(small=True)  # 32x32: cursor drawn solid so it stays legible
    for name, svg in big.items():
        with open(os.path.join(ROOT, "svg", name + ".svg"), "w", encoding="utf8", newline="\n") as fh:
            fh.write(svg)
        im64 = render(svg, 64)
        im64.save(os.path.join(ROOT, "png", name + ".png"))
        write_tga(im64, os.path.join(ROOT, "tga", name + ".tga"))
        write_tga(render(small[name], 32), os.path.join(ROOT, "tga_32", name + ".tga"))
    sw = build_swatches()
    print(len(big), "icons built,", sw, "swatches")

if __name__ == "__main__":
    main()
