"""OneWoW icon set v2 - original artwork drawn for OneWoW.

Every glyph below is hand-written geometry (lines, arcs, circles, rounded rects) on a
24-unit grid. No third-party icon paths are used.

Set 3 is the navigation triangles plus the extra glyphs (units, places, placeholders).
Swatches are the only colored art: solid circles and squares, not for tinting.

Design language ("open corner"):
  * 2-unit stroke, round caps and joins, 2.5-unit corner radius on boxes.
  * Signature: enclosing shapes (rings and frames) are left open at the top-right
    corner (45 degrees), like a small notch. Pages carry a folded top-right corner,
    so the top-right is always the "special" corner of the set.
  * Solid shapes (arrows, filled star, small cursors) use the same soft round joins.
"""
import math

W = "#FFFFFF"

def f(v):
    s = f"{v:.3f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s

def P(d, extra=""):
    return f'<path d="{d}"{extra}/>'

def C(cx, cy, r, fill=False):
    return f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}"' + (f' fill="{W}" stroke="none"' if fill else "") + "/>"

def RR(x, y, w, h, r):
    return f'<rect x="{f(x)}" y="{f(y)}" width="{f(w)}" height="{f(h)}" rx="{f(r)}"/>'

def dot(x, y):  # a round dot the size of the stroke
    return P(f"M{f(x)} {f(y)}h.01")

def polar(cx, cy, r, deg):
    a = math.radians(deg)
    return cx + r * math.cos(a), cy + r * math.sin(a)

GAP_ANGLE = -45  # signature notch: top-right

def ring(cx=12, cy=12, r=10, gap=5.0):
    """Circle left open at the top-right (gap = arc length of the opening)."""
    half = math.degrees(gap / 2 / r)
    a1, a2 = GAP_ANGLE + half, GAP_ANGLE - half + 360
    x1, y1 = polar(cx, cy, r, a1)
    x2, y2 = polar(cx, cy, r, a2)
    return P(f"M{f(x1)} {f(y1)}A{f(r)} {f(r)} 0 1 1 {f(x2)} {f(y2)}")

def openbox(x, y, w, h, r=2.5, g=1.5):
    """Rounded rectangle whose top-right corner is left open."""
    return P(f"M{f(x+w-r-g)} {f(y)}H{f(x+r)}A{f(r)} {f(r)} 0 0 0 {f(x)} {f(y+r)}V{f(y+h-r)}"
             f"A{f(r)} {f(r)} 0 0 0 {f(x+r)} {f(y+h)}H{f(x+w-r)}A{f(r)} {f(r)} 0 0 0 {f(x+w)} {f(y+h-r)}V{f(y+r+g)}")

def person(cx, head_cy, head_r, body_w, base_y):
    """Head circle plus a half-round body."""
    br = body_w / 2
    return C(cx, head_cy, head_r) + P(f"M{f(cx-br)} {f(base_y)}A{f(br)} {f(br)} 0 0 1 {f(cx+br)} {f(base_y)}")

def star(fill=False, R=9.4, ratio=0.43):
    cx, cy = 12, 12 + 0.0955 * R
    pts = []
    for i in range(10):
        rad = R if i % 2 == 0 else R * ratio
        pts.append(polar(cx, cy, rad, -90 + 36 * i))
    d = "M" + "L".join(f"{f(x)} {f(y)}" for x, y in pts) + "Z"
    return P(d, f' fill="{W}"' if fill else "")

def chevron(direction, cx=12, cy=12, s=6):
    h = s / 2
    if direction == "down":  return P(f"M{f(cx-s)} {f(cy-h)}L{f(cx)} {f(cy+h)}L{f(cx+s)} {f(cy-h)}")
    if direction == "up":    return P(f"M{f(cx-s)} {f(cy+h)}L{f(cx)} {f(cy-h)}L{f(cx+s)} {f(cy+h)}")
    if direction == "left":  return P(f"M{f(cx+h)} {f(cy-s)}L{f(cx-h)} {f(cy)}L{f(cx+h)} {f(cy+s)}")
    if direction == "right": return P(f"M{f(cx-h)} {f(cy-s)}L{f(cx+h)} {f(cy)}L{f(cx-h)} {f(cy+s)}")

def arrowhead(tx, ty, deg, size=3.2, spread=45):
    """Open arrowhead whose tip is at (tx, ty), pointing toward angle deg."""
    x1, y1 = polar(tx, ty, size, deg + 180 - spread)
    x2, y2 = polar(tx, ty, size, deg + 180 + spread)
    return P(f"M{f(x1)} {f(y1)}L{f(tx)} {f(ty)}L{f(x2)} {f(y2)}")

# OneWoW cursor: a dart with a notched tail, tip at (0,0), about 14 x 15 units.
CURSOR_D = "M0 0L13.5 5.6L7.6 7.6L5.6 13.5Z"

def cursor(tx, ty, s=1.0, solid=False):
    extra = f' fill="{W}"' if solid else ""
    sw = f' stroke-width="{f(2 / s)}"' if s != 1 else ""
    return (f'<g transform="translate({f(tx)} {f(ty)}) scale({f(s)})"{sw}>'
            + P(CURSOR_D, extra) + "</g>")

PAGE = (P("M13.5 3H7A2.5 2.5 0 0 0 4.5 5.5V18.5A2.5 2.5 0 0 0 7 21H17A2.5 2.5 0 0 0 19.5 18.5V9Z")
        + P("M13.5 3V9H19.5"))

BELL = (P("M6 16.5V11A6 6 0 0 1 18 11V16.5L19.8 18.5H4.2Z") + P("M10 21H14") + P("M12 3.2V5"))

def refresh():
    cx, cy, r = 12, 12.9, 7.2
    a1, a2 = -30, 285  # clockwise from just above "3 o'clock" around to the top
    x1, y1 = polar(cx, cy, r, a1)
    x2, y2 = polar(cx, cy, r, a2)
    tangent = a2 + 90
    return P(f"M{f(x1)} {f(y1)}A{r} {r} 0 1 1 {f(x2)} {f(y2)}") + arrowhead(x2, y2, tangent, 3.0, 50)

def gear():
    parts = [C(12, 12, 6.2), C(12, 12, 2.2)]
    for k in range(8):
        x1, y1 = polar(12, 12, 7.4, k * 45 + 22.5)
        x2, y2 = polar(12, 12, 9.2, k * 45 + 22.5)
        parts.append(P(f"M{f(x1)} {f(y1)}L{f(x2)} {f(y2)}", ' stroke-width="3"'))
    return "".join(parts)

ARROW_LEFT = (f'<path d="M3.5 12L11 4.6V8.8H19.2A1.3 1.3 0 0 1 20.5 10.1V13.9A1.3 1.3 0 0 1 19.2 15.2H11V19.4Z" '
              f'fill="{W}" stroke-width="1.4"/>')
# SVG rotate() is clockwise on screen (y axis points down): left -> 90 = up.
ARROW_ROT = {"arrow_left": 0, "arrow_up": 90, "arrow_right": 180, "arrow_down": 270}

def set1():
    g = {}
    g["edit"] = (P("M4.5 19.5L5.6 15.2L15.4 5.4A2.1 2.1 0 0 1 18.4 5.4L18.6 5.6A2.1 2.1 0 0 1 18.6 8.6L8.8 18.4Z")
                 + P("M13.4 7.4L16.6 10.6") + P("M13.5 20H19.5"))
    g["settings"] = gear()
    g["pin"] = P("M8 3.5H16") + P("M9.6 3.8V8.6L6.5 13.5H17.5L14.4 8.6V3.8") + P("M12 13.5V20.5")
    g["unpin"] = g["pin"] + P("M3.5 3.5L20.5 20.5")
    g["favorite"] = star()
    g["favorite_filled"] = star(True)
    g["alert"] = P("M12 3.6L21.3 19.8H2.7Z") + P("M12 9.4V13.8") + dot(12, 16.9)
    g["popup"] = openbox(3, 5, 15, 15) + P("M10.5 13.5L20 4") + P("M14.5 4H20V9.5")
    g["window"] = openbox(2.5, 4, 19, 16) + P("M2.5 9H21.5") + dot(5.8, 6.5)
    g["close"] = P("M6 6L18 18") + P("M18 6L6 18")
    g["add"] = P("M12 5V19") + P("M5 12H19")
    g["remove"] = P("M5 12H19")
    g["search"] = C(10.5, 10.5, 6.5) + P("M15.4 15.4L20.5 20.5")
    g["refresh"] = refresh()
    g["undo"] = P("M4.5 10H14.5A5 5 0 0 1 14.5 20H10.5") + P("M9 5.5L4.5 10L9 14.5")
    g["lock"] = RR(4.5, 10.5, 15, 10.5, 2.5) + P("M8 10.5V7.5A4 4 0 0 1 16 7.5V10.5") + P("M12 14.5V17")
    g["unlock"] = RR(4.5, 10.5, 15, 10.5, 2.5) + P("M8 10.5V7.5A4 4 0 0 1 16 7.5") + P("M12 14.5V17")
    g["visible"] = P("M2.5 12C5.5 6.2 18.5 6.2 21.5 12C18.5 17.8 5.5 17.8 2.5 12Z") + C(12, 12, 2.8)
    g["hidden"] = (P("M3 9C6.5 14.2 17.5 14.2 21 9") + P("M6.6 12.4L5 14.8") + P("M12 14V16.8")
                   + P("M17.4 12.4L19 14.8"))
    g["info"] = ring() + P("M12 11V16.5") + dot(12, 7.8)
    g["help"] = ring() + P("M9.4 9.6A2.6 2.6 0 1 1 13.2 11.9C12.4 12.4 12 12.9 12 13.8") + dot(12, 17)
    g["check"] = P("M4.5 12.5L9.5 17.5L19.5 7")
    g["circle_check"] = ring() + P("M7.8 12.3L10.8 15.3L16.4 9.4")
    g["trash"] = (P("M3.5 6.5H20.5") + P("M9.5 6.5V4.5A1 1 0 0 1 10.5 3.5H13.5A1 1 0 0 1 14.5 4.5V6.5")
                  + P("M5.8 6.5L6.8 18.8A2 2 0 0 0 8.8 20.6H15.2A2 2 0 0 0 17.2 18.8L18.2 6.5")
                  + P("M10 10.5V16.5") + P("M14 10.5V16.5"))
    g["filter"] = P("M3.5 4.5H20.5L14 12.4V18.4L10 20.4V12.4Z")
    g["sort"] = P("M3.5 6H12.5") + P("M3.5 12H10") + P("M3.5 18H7.5") + P("M17.5 4.5V19.5") + P("M14.5 16.5L17.5 19.5L20.5 16.5")
    g["menu"] = P("M4 6.5H20") + P("M4 12H20") + P("M4 17.5H20")
    g["list"] = (dot(4.5, 6.5) + dot(4.5, 12) + dot(4.5, 17.5)
                 + P("M8.5 6.5H19.5") + P("M8.5 12H19.5") + P("M8.5 17.5H16"))
    g["more"] = C(5.5, 12, 1.7, True) + C(12, 12, 1.7, True) + C(18.5, 12, 1.7, True)
    g["more_vertical"] = C(12, 5.5, 1.7, True) + C(12, 12, 1.7, True) + C(12, 18.5, 1.7, True)
    g["drag"] = "".join(C(x, y, 1.5, True) for x in (9, 15) for y in (5.5, 12, 18.5))
    g["move"] = (P("M12 2.5V8") + P("M12 16V21.5") + P("M2.5 12H8") + P("M16 12H21.5")
                 + arrowhead(12, 2.5, -90, 3) + arrowhead(12, 21.5, 90, 3)
                 + arrowhead(2.5, 12, 180, 3) + arrowhead(21.5, 12, 0, 3) + C(12, 12, 1.4, True))
    g["copy"] = RR(8.5, 8.5, 12.5, 12.5, 2.5) + P("M15.5 4.5V4.8M15.5 4.5A1.5 1.5 0 0 0 14 3H5A2 2 0 0 0 3 5V14A1.5 1.5 0 0 0 4.5 15.5")
    g["clipboard"] = (P("M8.5 4.5H7A2.5 2.5 0 0 0 4.5 7V18.5A2.5 2.5 0 0 0 7 21H17A2.5 2.5 0 0 0 19.5 18.5V7A2.5 2.5 0 0 0 17 4.5H15.5")
                      + RR(8.5, 2.8, 7, 3.6, 1.2) + P("M8.5 12H15.5") + P("M8.5 16H13"))
    g["save"] = (P("M6.5 3.5H16L20.5 8V18.5A2 2 0 0 1 18.5 20.5H5.5A2 2 0 0 1 3.5 18.5V6.5A3 3 0 0 1 6.5 3.5Z")
                 + P("M8 3.5V7.5H14.5V3.5") + P("M7.5 20.5V15H16.5V20.5"))
    g["download"] = P("M12 3.5V14.5") + P("M7.5 10L12 14.5L16.5 10") + P("M4 15.5V18.5A2 2 0 0 0 6 20.5H18A2 2 0 0 0 20 18.5V15.5")
    g["upload"] = P("M12 14.5V3.5") + P("M7.5 8L12 3.5L16.5 8") + P("M4 15.5V18.5A2 2 0 0 0 6 20.5H18A2 2 0 0 0 20 18.5V15.5")
    g["link"] = ('<g transform="rotate(-45 12 12)">' + RR(2.2, 8.8, 11, 6.4, 3.2) + RR(10.8, 8.8, 11, 6.4, 3.2) + "</g>")
    g["bell"] = BELL
    g["expand"] = chevron("down")
    g["collapse"] = chevron("up")
    g["chevron_left"] = chevron("left")
    g["chevron_right"] = chevron("right")
    g["minimize"] = P("M3.5 20.5L10 14") + P("M5 14H10V19") + P("M20.5 3.5L14 10") + P("M14 5V10H19")
    g["maximize"] = P("M10 14L3.5 20.5") + P("M3.5 15V20.5H9") + P("M14 10L20.5 3.5") + P("M15 3.5H20.5V9")
    g["home"] = P("M2.8 11.4L12 3.6L21.2 11.4") + P("M5 9.6V19A1.5 1.5 0 0 0 6.5 20.5H17.5A1.5 1.5 0 0 0 19 19V9.6") + P("M10 20.5V15H14V20.5")
    g["user"] = person(12, 7.2, 3.6, 14.4, 20.5)
    return g

def set2(small=False):
    g = {}
    g["solo"] = person(12, 7.2, 3.6, 14.4, 20.5)
    g["duo"] = person(7.6, 8.4, 2.8, 9.6, 19.5) + person(16.4, 8.4, 2.8, 9.6, 19.5)
    g["party"] = (C(5.2, 9.4, 2.1) + P("M2.2 18.2A3.6 3.6 0 0 1 6.6 14.6")
                  + C(18.8, 9.4, 2.1) + P("M21.8 18.2A3.6 3.6 0 0 0 17.4 14.6")
                  + person(12, 8, 3, 10.4, 20))
    g["warband"] = P("M5.5 21V3") + P("M5.5 4.5H18.5L15.5 9L18.5 13.5H5.5")
    g["account"] = (openbox(2.5, 4.5, 19, 15) + C(8.6, 9.9, 1.9)
                    + P("M5.6 16.6A3 3 0 0 1 11.6 16.6") + P("M14.5 10.5H18") + P("M14.5 14.5H17"))
    g["note_character"] = PAGE + C(12, 11.6, 1.9) + P("M8.8 18.2A3.2 3.2 0 0 1 15.2 18.2")
    g["note_account"] = (PAGE + C(12, 14.6, 3.8) + P("M8.2 14.6H15.8")
                         + ("" if small else '<ellipse cx="12" cy="14.6" rx="1.6" ry="3.8"/>'))
    cs = small
    g["click_more"] = cursor(3.5, 6, 0.95, cs) + P("M19 4V9") + P("M16.5 6.5H21.5")
    g["mouse_click"] = (cursor(8.5, 8.5, 0.95, cs) + P("M8.5 4.2V2.8") + P("M4.2 8.5H2.8")
                        + P("M5.4 5.4L4.4 4.4") + P("M12.2 5.2L13.2 4.2") + P("M5.2 12.2L4.2 13.2"))
    g["double_click"] = (cursor(3.5, 6, 0.95, cs)
                         + P("M16 4.6A2.1 2.1 0 1 1 19.7 6.1L16 10H20.5"))
    g["drag_move"] = (P("M12 2.5V5.5") + P("M12 18.5V21.5") + P("M2.5 12H5.5") + P("M18.5 12H21.5")
                      + arrowhead(12, 2.5, -90, 2.6) + arrowhead(12, 21.5, 90, 2.6)
                      + arrowhead(2.5, 12, 180, 2.6) + arrowhead(21.5, 12, 0, 2.6)
                      + cursor(8.8, 8.6, 0.55, cs))
    g["drag_hand"] = ('<g transform="translate(0 -1.6)">'
                      + P("M4 14V9A2 2 0 0 1 8 9A2 2 0 0 1 12 9A2 2 0 0 1 16 9A2 2 0 0 1 20 9V14"
                          "A7 7 0 0 1 13 21H11A7 7 0 0 1 4 14Z")
                      + P("M8 9V11.5") + P("M12 9V11.5") + P("M16 9V11.5")
                      + P("M4 14.5H7.5A2 2 0 0 0 9.5 12.5") + "</g>")
    g["hold"] = cursor(3.2, 7.2, 0.92, cs) + C(17.8, 6.4, 3.7) + P("M17.8 4.7V6.6L19.1 7.5")
    g["filter_button"] = openbox(3, 3, 18, 18) + P("M7.5 8H16.5L13.2 11.8V15.6L10.8 16.8V11.8Z")
    for n, rot in ARROW_ROT.items():
        g[n] = ARROW_LEFT if rot == 0 else f'<g transform="rotate({rot} 12 12)">{ARROW_LEFT}</g>'
    return g

def nav_triangle(direction):
    """Solid navigation triangle. The wide base is opposite the point."""
    paths = {
        "left": "M17.2 4.8L6.2 12L17.2 19.2Z",
        "right": "M6.8 4.8L17.8 12L6.8 19.2Z",
        "up": "M4.8 17.2L12 6.2L19.2 17.2Z",
        "down": "M4.8 6.8L12 17.8L19.2 6.8Z",
    }
    return P(paths[direction], f' fill="{W}" stroke-width="1.4"')

def reset_icon():
    """Counterclockwise arc over a baseline: restore to the starting line."""
    cx, cy, r = 12, 10.4, 6.0
    a1, a2 = 285, -30
    x1, y1 = polar(cx, cy, r, a1)
    x2, y2 = polar(cx, cy, r, a2)
    tangent = a2 - 90
    return (P(f"M{f(x1)} {f(y1)}A{r} {r} 0 1 0 {f(x2)} {f(y2)}")
            + arrowhead(x2, y2, tangent, 2.8, 48)
            + P("M6.8 20.5H17.2"))

def set3():
    g = {}
    g["nav_left"] = nav_triangle("left")
    g["nav_right"] = nav_triangle("right")
    g["nav_up"] = nav_triangle("up")
    g["nav_down"] = nav_triangle("down")
    g["paste"] = (RR(4, 8.6, 12.2, 11.8, 2.2) + P("M10.1 3.2V11")
                  + P("M7 8L10.1 11.4L13.2 8") + P("M7 15H13") + P("M7 17.6H11.4"))
    g["cut"] = (C(8.4, 16.8, 2.45) + C(15.6, 16.8, 2.45)
                + P("M9.8 14.8L18.2 4.6") + P("M14.2 14.8L5.8 4.6")
                + C(12, 10.9, 0.85, True))
    def member(cx, cy):
        return C(cx, cy, 2.15) + P(f"M{f(cx - 2.2)} {f(cy + 3.5)}A2.2 2.2 0 0 1 {f(cx + 2.2)} {f(cy + 3.5)}")
    g["group"] = member(7.6, 6.2) + member(16.4, 6.2) + member(7.6, 14.8) + member(16.4, 14.8)
    g["duel"] = (P("M17.6 4.8L5.2 20.2") + P("M3.6 16.4L7.8 19.6")
                 + P("M6.4 4.8L18.8 20.2") + P("M16.2 19.6L20.4 16.4"))
    g["map"] = (RR(3.2, 4.2, 17.6, 15.6, 2) + P("M12 4.2V19.8")
                + P("M6.2 15.2C8.2 12.2 9.4 13.4 11.2 11.2")
                + P("M12.8 10.4C14.6 8.6 15.4 9.4 17.2 8")
                + C(17.2, 8, 1.45, True))
    g["minimap"] = (C(12, 12, 8.2)
                    + P("M12 8.6L14.5 15.2H12.55L12 13.6L11.45 15.2H9.5Z", f' fill="{W}" stroke-width="1.2"'))
    g["boss"] = (P("M6.6 12.8A5.6 5.6 0 1 1 17.4 12.8")
                 + P("M6.6 12.8V15C6.6 16.8 8 18 9.4 18H14.6C16 18 17.4 16.8 17.4 15V12.8")
                 + C(9.8, 11, 1.4) + C(14.2, 11, 1.4)
                 + P("M12 12.8V14.5")
                 + P("M9.6 18V20.4") + P("M12 18V20.4") + P("M14.4 18V20.4"))
    g["elite"] = (P("M14.8 8.6L17.8 3.6")
                  + P("M6.4 17C7.2 11.6 10.6 9.2 14.6 9.6")
                  + P("M14.6 9.6C17.2 9.2 19.6 10.2 21 11.8")
                  + P("M21 11.8L16.2 13.4")
                  + P("M20.2 14.6L16 13.6")
                  + P("M16 13.6C12.4 15 9 15.8 7.2 18.6")
                  + P("M9.4 14.8L14 18.8L10.2 20.8")
                  + C(15.2, 11.4, 0.75, True))
    g["player"] = person(12, 8.6, 3.2, 12.2, 20.4) + P("M8.6 8.8H15.4") + P("M12 3.8V5.8")
    g["npc"] = (person(8.2, 10.6, 2.6, 9, 20.4)
                + RR(13.2, 3.4, 7.2, 5.8, 1.6)
                + P("M15.2 9.2L13 12"))
    g["mob"] = (C(12, 13.8, 4.8) + P("M8.6 9.6L6.2 4.8") + P("M15.4 9.6L17.8 4.8")
                + dot(10.2, 13) + dot(13.8, 13) + P("M10 16.2H14"))
    g["dropdown"] = openbox(3.2, 4.6, 17.6, 14.8) + P("M8.2 10H15.8L12 14.8Z", f' fill="{W}" stroke-width="1.2"')
    g["manage"] = (P("M3.6 7H20.4") + C(8.2, 7, 2.2, True)
                   + P("M3.6 12H20.4") + C(15.4, 12, 2.2, True)
                   + P("M3.6 17H20.4") + C(11, 17, 2.2, True))
    g["categories"] = (RR(3.4, 3.4, 7.2, 7.2, 1.7) + RR(13.4, 3.4, 7.2, 7.2, 1.7)
                       + RR(3.4, 13.4, 7.2, 7.2, 1.7) + RR(13.4, 13.4, 7.2, 7.2, 1.7))
    g["system_menu"] = openbox(3, 3.5, 18, 17) + P("M7.2 9H16.6") + P("M7.2 12H16.6") + P("M7.2 15H13.6")
    g["quest"] = (P("M7 6.2C7 4.4 17 4.4 17 6.2") + P("M7 6.2V17.4") + P("M17 6.2V17.4")
                  + P("M7 17.4C7 19.6 17 19.6 17 17.4")
                  + P("M9.4 9.6H14.6") + P("M9.4 12.6H14.6") + P("M9.4 15.4H12.8"))
    g["collections"] = (RR(4.2, 11, 15.6, 8, 1.6)
                        + P("M4.8 11V8.4A1.8 1.8 0 0 1 6.6 6.6H17.4A1.8 1.8 0 0 1 19.2 8.4V11")
                        + P("M4.2 11H19.8") + C(12, 13.8, 1.25) + P("M12 15V16.6"))
    g["mount"] = (P("M5.4 12.6C4 10 4.6 7.4 6.4 8.2")
                  + P("M6.4 13.4C9.8 10.6 13.2 10.8 15.4 12.8C16.8 9.8 18.4 8.4 20.4 9.8")
                  + P("M18.6 8.6L17.2 6")
                  + P("M19.8 11.4H21.6")
                  + P("M7.6 15.4C11 16.6 14.6 16.2 17.4 14.4")
                  + P("M8.6 15.2L7.6 19.8") + P("M11.4 15.8L11.8 19.8")
                  + P("M14.8 15.4L14.2 19.8") + P("M17.2 14.6L18 19.8")
                  + C(18.8, 10.2, 0.55, True))
    g["pet"] = ('<ellipse cx="12" cy="16" rx="4" ry="3.15"/>'
                + C(7.4, 10.1, 1.55) + C(10.3, 7.3, 1.55)
                + C(13.7, 7.3, 1.55) + C(16.6, 10.1, 1.55))
    g["note_saved"] = PAGE + P("M8.4 14.6L11.2 17.4L16.2 12")
    g["reset"] = reset_icon()
    g["notify"] = BELL + C(17.4, 6.2, 2.15, True)
    g["question"] = P("M7.6 8.8A4.2 4.2 0 1 1 14.6 12.4C13.4 13.4 12 14.4 12 16.2") + dot(12, 19.4)
    g["waypoint"] = P("M12 3.5L20.4 12L12 20.5L3.6 12Z") + C(12, 12, 2.2)
    g["path"] = (P("M4.6 17.2V11.2H12V6.4H18.2") + arrowhead(18.2, 6.4, 0, 2.8)
                 + C(4.6, 17.2, 1.5, True))
    g["location"] = (P("M12 21C12 21 6 14.6 6 10.2A6 6 0 0 1 18 10.2C18 14.6 12 21 12 21Z")
                     + C(12, 10.2, 2))
    g["rally"] = (P("M5.8 20.6V3.6") + P("M5.8 4.6H16.8V11.2H5.8") + C(11.3, 7.9, 1.4, True))
    g["flag"] = P("M6.2 20.6V3.6") + P("M6.2 5.2L17.8 9.4L6.2 13.6")
    g["here"] = (C(12, 12, 5.2) + P("M12 2.8V5.2") + P("M12 18.8V21.2")
                 + P("M2.8 12H5.2") + P("M18.8 12H21.2") + C(12, 12, 1.4, True))
    g["there"] = P("M3.2 12H10.2") + arrowhead(11.4, 12, 0, 2.8) + C(18.8, 12, 2.9)
    g["soon"] = P("M7 4.4H17") + P("M7 19.6H17") + P("M7.4 4.8L16.6 19.2") + P("M16.6 4.8L7.4 19.2")
    def picture(slash):
        body = (openbox(3.2, 4.4, 17.6, 15.2)
                + P("M6.6 15.8L9.5 12.2L12 14.2L15.2 10.6L18 15.6")
                + C(8.2, 8.6, 1.3))
        if slash:
            body += P("M6.4 17.4L17.6 6.4")
        return body
    g["image_missing"] = picture(True)
    g["default"] = picture(False)
    g["bank"] = (RR(4.2, 3.6, 15.6, 16.8, 2) + P("M4.2 8H7.2") + P("M4.2 16H7.2")
                 + C(12.6, 11.8, 3.3) + dot(12.6, 10.4) + P("M12.6 12.2V14.6"))
    def satchel(x, y, w, h):
        return (P(f"M{f(x)} {f(y)}H{f(x + w)}V{f(y + h - 1.4)}A1.4 1.4 0 0 1 {f(x + w - 1.4)} {f(y + h)}"
                  f"H{f(x + 1.4)}A1.4 1.4 0 0 1 {f(x)} {f(y + h - 1.4)}Z")
                + P(f"M{f(x)} {f(y)}C{f(x)} {f(y - 2.4)} {f(x + w)} {f(y - 2.4)} {f(x + w)} {f(y)}"))
    g["bag"] = satchel(5.2, 10.2, 13.6, 9.6) + C(12, 14.2, 1.25)
    g["bags"] = satchel(3.2, 12.4, 4.8, 7) + satchel(8.7, 8.2, 6.6, 11.2) + satchel(16, 12.4, 4.8, 7)
    g["warband_camp"] = (P("M12 4.6C12 4.6 8.2 9.2 8.6 12.2C8.9 14.2 10.2 15.4 12 15.4C13.8 15.4 15.1 14.2 15.4 12.2C15.8 9.2 12 4.6 12 4.6Z")
                         + P("M4.6 16.2L19.4 18.6") + P("M4.6 18.6L19.4 16.2"))
    g["vendor"] = ('<ellipse cx="12" cy="17.2" rx="6.4" ry="2.3"/>'
                   '<ellipse cx="12" cy="13.4" rx="6.4" ry="2.3"/>'
                   '<ellipse cx="12" cy="9.6" rx="6.4" ry="2.3"/>'
                   '<ellipse cx="12" cy="9.6" rx="2.8" ry="0.9"/>')
    g["merchant"] = person(8, 8.6, 2.6, 8.2, 20.2) + C(17.2, 14.8, 3) + P("M15.4 14.8H19")
    g["poi_flight"] = (P("M4.2 13.6C7.2 11.6 10.8 11.8 14 13")
                       + P("M14 13C16.2 11.8 18.2 11.4 19.8 12")
                       + P("M17.8 11.8L19.8 9.8")
                       + P("M9.2 12.4C10.4 8.2 13.6 6.8 15.8 8.8")
                       + P("M4.4 14C3.6 16.2 4.8 17.8 6.6 16.8")
                       + C(15.4, 12.4, 0.55, True))
    g["poi_hearth"] = (C(12, 12.6, 7.8)
                       + P("M12 7.6C12 7.6 9.4 10.8 9.8 12.8C10.1 14.4 10.8 15 12 15C13.2 15 13.9 14.4 14.2 12.8C14.6 10.8 12 7.6 12 7.6Z"))
    g["poi_mail"] = RR(3.8, 6, 16.4, 12, 1.6) + P("M3.8 7.4L12 13.2L20.2 7.4")
    g["poi_auction"] = ('<g transform="rotate(-36 9.2 8)">' + RR(3.6, 5.8, 11.2, 4.2, 1)
                        + "</g>" + P("M11 11.8L16.4 18.6") + P("M13.4 17.4H20.4") + P("M14.8 19.8H19"))
    g["poi_portal"] = ('<ellipse cx="12" cy="12" rx="6.2" ry="8"/>'
                       + P("M15.6 7.8C11.2 7 8.2 10.2 9.6 13.4C10.8 16.2 14.6 16.2 15.8 13.4")
                       + P("M14.2 12.2C13.2 11.6 12.4 12.6 13.2 13.4"))
    g["poi_dungeon"] = (P("M5.8 20V12.2C5.8 6.2 18.2 6.2 18.2 12.2V20")
                        + P("M5.8 20H18.2") + P("M12 9.6V20"))
    g["poi_stable"] = P("M10.4 18.6H6.6V12.2C6.6 6.2 17.4 6.2 17.4 12.2V18.6H13.6")
    g["poi_repair"] = (P("M3.6 11H14.6L18.8 8.2") + P("M3.6 11V13.8H14.6V11")
                       + P("M7.2 13.8V16.4H12V13.8") + P("M5 16.4H15.4V19.4H5Z"))
    g["poi_treasure"] = (P("M12 3.6L18.4 9H5.6Z") + P("M5.6 9L12 20.2L18.4 9")
                         + P("M12 3.6V9") + P("M9 9L12 20.2") + P("M15 9L12 20.2"))
    g["poi_boat"] = (P("M3.8 14.2L6.8 19.4H17.2L20.2 14.2") + P("M12 14.2V4.4")
                     + P("M12 5.2L17.6 12.8H12"))
    g["tank"] = P("M6.2 4.2H17.8V12.2C17.8 16.4 12 20.4 12 20.4C12 20.4 6.2 16.4 6.2 12.2Z") + P("M12 4.2V16.2")
    g["healer"] = C(12, 12, 8.2) + P("M12 7.6V16.4") + P("M7.6 12H16.4")
    g["dps"] = (P("M12 3.2L14.2 6.8V13.6H9.8V6.8Z", f' fill="{W}" stroke-width="1.2"')
                + P("M7.2 15H16.8") + P("M12 15V19.2") + P("M10.2 19.6H13.8"))
    g["tracker"] = (C(7.2, 6.6, 1.15, True) + C(9.6, 5, 1.15, True) + C(12.2, 5.8, 1.05, True)
                    + P("M6.4 14.8C6.2 11.8 7.4 10 9.2 10C11 10 11.4 12 10.6 14.2C10 16.2 7.2 16.6 6.4 14.8Z")
                    + C(13.8, 12.4, 1.05, True) + C(16.4, 10.8, 1.05, True) + C(18.2, 12.8, 0.95, True)
                    + P("M13.4 19C13.2 16.4 14.4 14.8 15.8 14.8C17.2 14.8 17.4 16.6 16.6 18.4C16 19.8 13.8 20 13.4 19Z"))
    g["herb"] = (P("M12 20V9.2")
                 + P("M12 16.6C8 15 6 11.4 7.4 8.4C10 10.6 11.2 13.2 12 15.4")
                 + P("M12 12.6C16 10.2 18.4 7 16.8 4.4C14 6.8 12.8 9.6 12 12"))
    g["ore"] = (P("M3.6 10.2C7.2 6 12.2 6.6 14.2 9.4") + P("M4.6 13.2C7.8 9.4 12.2 9.8 13.8 12.2")
                + P("M14.2 9.4L17 6.2") + P("M12.2 11.6L18.8 20"))
    g["bnet"] = (P("M12 8.4L7.4 15") + P("M12 8.4L16.6 15") + P("M8.2 16.6H15.8")
                 + C(12, 6.2, 2.3, True) + C(6.2, 16.8, 2.3, True) + C(17.8, 16.8, 2.3, True))
    g["token"] = C(12, 12, 8) + C(12, 12, 5.2) + P("M12 9.2L13.8 12L12 14.8L10.2 12Z")
    g["reputation"] = (P("M8.6 13.2L6.6 20.4") + P("M15.4 13.2L17.4 20.4")
                       + C(12, 9.6, 5.2) + C(12, 9.6, 2.1))
    g["friendly"] = (C(12, 12, 8.2) + dot(9.2, 10.2) + dot(14.8, 10.2)
                     + P("M8.4 14C9.6 16.4 14.4 16.4 15.6 14"))
    g["enemy"] = (C(12, 12, 8.2) + dot(9.2, 11.4) + dot(14.8, 11.4)
                  + P("M7.4 8.2L10.6 9.6") + P("M16.6 8.2L13.4 9.6")
                  + P("M8.6 16.2C9.8 14.2 14.2 14.2 15.4 16.2"))
    g["max_level"] = (P("M4.6 15.2L7.4 6.2L12 11.4L16.6 6.2L19.4 15.2Z")
                      + RR(4.6, 15.2, 14.8, 4, 0.8))
    g["max"] = P("M4.2 4.4H19.8") + P("M12 19.6V8.6") + arrowhead(12, 7.2, -90, 3.2)
    g["finished"] = (P("M8.2 4.2H15.8V9.4A3.8 3.8 0 0 1 8.2 9.4Z")
                     + P("M8.2 6.2H6A2.2 2.2 0 0 0 6 10.4H8.2")
                     + P("M15.8 6.2H18A2.2 2.2 0 0 1 18 10.4H15.8")
                     + P("M12 13.2V16.4") + P("M8.6 16.4H15.4")
                     + P("M6.6 19.4H17.4") + P("M12 16.4V19.4"))
    g["completed"] = RR(3.6, 3.6, 16.8, 16.8, 3.2) + P("M7.6 12.4L10.8 15.6L16.6 9")
    g["active"] = C(12, 12, 8.2) + P("M10.4 8.4L16 12L10.4 15.6Z", f' fill="{W}" stroke-width="1.1"')
    g["in_works"] = RR(3.6, 4.2, 11.4, 5, 1.1) + P("M8.6 9.2L15.8 19.8")
    def mouse(side):
        if side == "left":
            cap = P("M12 5A4.9 4.9 0 0 0 7.1 9.9V11.3H12Z", f' fill="{W}" stroke="none"')
        else:
            cap = P("M12 5A4.9 4.9 0 0 1 16.9 9.9V11.3H12Z", f' fill="{W}" stroke="none"')
        body = (P("M7 10.4V15.2A5 5 0 0 0 17 15.2V10.4")
                + P("M17 10.4A5 5 0 0 0 7 10.4"))
        return (cap + body + P("M12 5.4V11.4") + P("M7.4 11.4H16.6")
                + RR(10.8, 12.4, 2.4, 3.6, 1.2))
    g["mouse_left"] = mouse("left")
    g["mouse_right"] = mouse("right")
    shield = P("M6.4 4.2H17.6V11.4C17.6 15.2 12 19.6 12 19.6C12 19.6 6.4 15.2 6.4 11.4Z")
    g["alliance"] = (shield + C(12, 11.2, 2.5) + C(12, 10.2, 4.3)
                     + dot(11, 10.8) + dot(13, 10.8) + P("M11.3 12.3L12 13.2L12.7 12.3")
                     + P("M8.6 8.4L9.6 6") + P("M12 7.6V5.2") + P("M15.4 8.4L14.4 6"))
    g["horde"] = (shield + P("M9.2 14.8C8.2 12 9 8.2 10.8 7.2")
                  + P("M14.8 14.8C15.8 12 15 8.2 13.2 7.2")
                  + P("M10.2 13.6C11.2 11.8 12.8 11.8 13.8 13.6")
                  + P("M12 8.6V12.2"))
    g["letter"] = (P("M6 4.4H14.6L18.4 8.2V19.6H6Z") + P("M14.6 4.4V8.2H18.4")
                   + P("M8.4 11.4H15.6") + P("M8.4 14.4H15.6") + P("M8.4 17.2H12.8"))
    g["letter_sealed"] = (RR(3.8, 6.4, 16.4, 11.4, 1.4) + P("M3.8 8L12 13.4L20.2 8")
                          + C(12, 14.2, 1.7, True))
    g["letter_open"] = (P("M4.2 10.4L12 5.2L19.8 10.4") + P("M4.2 10.4V18.6H19.8V10.4")
                        + P("M4.2 10.4L12 15.2L19.8 10.4") + P("M8 12.6H16"))
    post = P("M5.2 16.4H18.8") + P("M5.2 11.6V16.4") + P("M18.8 11.6V16.4") + P("M5.2 11.6C5.2 8 18.8 8 18.8 11.6") + P("M12 20.4V16.4")
    g["mailbox"] = post + P("M18.8 7.2V11.2") + P("M18.8 7.2H21.4V9.4")
    g["mailbox_down"] = post + P("M18.8 13.6H21.4V15.6")
    g["mailbox_open"] = post + P("M5.6 16.4V19.8H13.2")
    g["yinyang"] = (P("M12 4A8 8 0 1 1 12 20A4 4 0 1 0 12 12A4 4 0 1 1 12 4Z"
                      "M10.9 8.2A1.1 1.1 0 1 0 13.1 8.2A1.1 1.1 0 1 0 10.9 8.2",
                      f' fill="{W}" fill-rule="evenodd" stroke="none"')
                    + C(12, 15.8, 1.15, True) + C(12, 12, 8))
    g["clock"] = C(12, 12.2, 7.8) + P("M12 12.2V7.2") + P("M12 12.2L16 14.4") + C(12, 12.2, 0.8, True)
    g["timer"] = (C(12, 13.2, 6.6) + P("M12 6.6V4.2") + P("M10.2 4.2H13.8")
                  + P("M12 13.2V9.2") + P("M12 5.6A7.6 7.6 0 0 1 18.8 16.4"))
    g["stopwatch"] = (C(12, 13.4, 6.6) + RR(10.7, 2.6, 2.6, 2.4, 0.6) + P("M12 5V6.8")
                      + P("M17.4 7.4L19.2 5.6") + P("M12 13.4V9.2") + P("M12 13.4H15.8"))
    g["alarm"] = (C(12, 13.4, 6.2) + P("M7.4 8.6L4.8 5.4") + P("M16.6 8.6L19.2 5.4")
                  + P("M6.2 6.6C7.6 4.6 9.2 4.8 9.2 4.8") + P("M17.8 6.6C16.4 4.6 14.8 4.8 14.8 4.8")
                  + P("M12 13.4V9.6") + P("M12 13.4L15.2 15")
                  + P("M8.4 19L6.8 20.8") + P("M15.6 19L17.2 20.8"))
    g["hourglass"] = (P("M7 4.2H17") + P("M7 19.8H17")
                      + P("M7.4 4.6C7.4 8.6 12 10.2 12 12C12 13.8 7.4 15.4 7.4 19.4")
                      + P("M16.6 4.6C16.6 8.6 12 10.2 12 12C12 13.8 16.6 15.4 16.6 19.4")
                      + P("M9.8 17.4C10.8 16.4 13.2 16.4 14.2 17.4"))
    return g

SET1_DESC = {
    "edit": "Pencil over a baseline", "settings": "Gear: ring with six teeth", "pin": "Push pin",
    "unpin": "Push pin with a slash", "favorite": "Star outline", "favorite_filled": "Solid star",
    "alert": "Triangle with !", "popup": "Open-corner window with an arrow leaving it",
    "window": "Window with title bar", "close": "X", "add": "Plus", "remove": "Minus",
    "search": "Magnifier", "refresh": "Clockwise circular arrow", "undo": "Hooked back arrow",
    "lock": "Closed padlock", "unlock": "Open padlock", "visible": "Open eye", "hidden": "Closed eye with lashes",
    "info": "Open ring with i", "help": "Open ring with ?", "check": "Check mark",
    "circle_check": "Open ring with check", "trash": "Trash can", "filter": "Funnel",
    "sort": "Shortening lines with a down arrow", "menu": "Three lines", "list": "Bulleted list",
    "more": "Three dots", "more_vertical": "Three vertical dots", "drag": "Grip dots",
    "move": "Four-way arrows around a dot", "copy": "Two sheets", "clipboard": "Clipboard",
    "save": "Floppy disk", "download": "Arrow into tray", "upload": "Arrow out of tray",
    "link": "Two chain links", "bell": "Bell", "expand": "Chevron down", "collapse": "Chevron up",
    "chevron_left": "Chevron left", "chevron_right": "Chevron right", "minimize": "Arrows inward",
    "maximize": "Arrows outward", "home": "House", "user": "Person",
}
SET1 = list(SET1_DESC)
SET2_DESC = {
    "solo": "One person", "duo": "Two people", "party": "Three people", "warband": "Swallow-tail banner",
    "account": "Person on an ID card", "note_character": "Page with a person (character only)",
    "note_account": "Page with a globe (account wide)", "click_more": "Cursor with a plus",
    "mouse_click": "Cursor with click rays", "double_click": "Cursor with a 2",
    "drag_move": "Cursor with four-way arrows", "drag_hand": "Grabbing hand",
    "hold": "Cursor with a clock", "filter_button": "Funnel in an open-corner square",
    "arrow_left": "Solid arrow left", "arrow_right": "Solid arrow right",
    "arrow_up": "Solid arrow up", "arrow_down": "Solid arrow down",
}
SET2 = list(SET2_DESC)
SET3_DESC = {
    "nav_left": "Solid triangle left (back)", "nav_right": "Solid triangle right (forward)",
    "nav_up": "Solid triangle up", "nav_down": "Solid triangle down",
    "paste": "Arrow into a page", "cut": "Scissors", "group": "Four people",
    "duel": "Crossed swords", "map": "Folded map with a route", "minimap": "Round map with a player arrow",
    "boss": "Skull", "elite": "Dragon head", "player": "Person in a helm", "npc": "Person with a speech bubble",
    "mob": "Horned creature (trash mob)", "dropdown": "Open square with a caret",
    "manage": "Three sliders", "categories": "Four tiles", "system_menu": "Menu in an open square",
    "quest": "Scroll", "collections": "Chest", "mount": "Horse", "pet": "Paw",
    "note_saved": "Page with a check (note saved)", "reset": "Counterclockwise arrow over a baseline",
    "notify": "Bell with a badge", "question": "Question mark", "waypoint": "Diamond marker",
    "path": "Route with an arrow", "location": "Map pin", "rally": "Flag with a muster dot",
    "flag": "Pennant", "here": "Crosshair", "there": "Arrow pointing at a ring",
    "soon": "Hourglass", "image_missing": "Picture with a slash", "default": "Picture placeholder",
    "bank": "Vault door", "bag": "One satchel", "bags": "Bag bar, center pack taller",
    "warband_camp": "Campfire (warband camp)", "vendor": "Stack of coins", "merchant": "Person with a coin",
    "poi_flight": "Bird in flight (flight master)", "poi_hearth": "Flame in a ring (inn)", "poi_mail": "Envelope",
    "poi_auction": "Gavel", "poi_portal": "Oval portal", "poi_dungeon": "Arched door",
    "poi_stable": "Horseshoe", "poi_repair": "Anvil", "poi_treasure": "Cut gem", "poi_boat": "Sailboat",
    "tank": "Shield", "healer": "Plus in a circle", "dps": "Sword",
    "tracker": "Two footprints", "herb": "Leaf", "ore": "Pickaxe",
    "bnet": "Three linked nodes", "token": "Coin with a slot", "reputation": "Medallion on ribbons",
    "friendly": "Smile", "enemy": "Scowl", "max_level": "Crown", "max": "Arrow stopped by a ceiling",
    "finished": "Trophy", "completed": "Check in a rounded square", "active": "Play mark in a circle",
    "in_works": "Hammer",
    "mouse_left": "Mouse, left button pressed", "mouse_right": "Mouse, right button pressed",
    "alliance": "Lion on a shield", "horde": "Tusks on a shield",
    "letter": "Written page", "letter_sealed": "Envelope with a seal", "letter_open": "Open envelope",
    "mailbox": "Mailbox, flag up", "mailbox_down": "Mailbox, flag down", "mailbox_open": "Mailbox, door open",
    "yinyang": "Yin yang", "clock": "Clock face", "timer": "Countdown timer", "stopwatch": "Stopwatch",
    "alarm": "Alarm clock", "hourglass": "Hourglass with sand",
}
SET3 = list(SET3_DESC)
_overlap = (set(SET1) | set(SET2)) & set(SET3)
assert not _overlap, _overlap
_s3 = set3()
assert set(_s3) == set(SET3), (set(SET3) - set(_s3), set(_s3) - set(SET3))

# Solid swatches. Not white, and not for Texture:SetVertexColor.
SWATCHES = [
    ("red", "#E4453A"),
    ("orange", "#F07820"),
    ("gold", "#F0B429"),
    ("yellow", "#FFE24A"),
    ("lime", "#B5E031"),
    ("green", "#3DDC64"),
    ("emerald", "#1BAA78"),
    ("forest", "#1F8A4C"),
    ("mint", "#5EE0B5"),
    ("teal", "#2BBBAD"),
    ("cyan", "#3DCEEA"),
    ("sky", "#4AA3FF"),
    ("blue", "#3A6FE3"),
    ("indigo", "#5B50E0"),
    ("purple", "#9B45E3"),
    ("violet", "#C44BD0"),
    ("pink", "#F25C9A"),
    ("magenta", "#E04088"),
    ("brown", "#A56B38"),
    ("tan", "#D4A56A"),
    ("white", "#FFFFFF"),
    ("silver", "#D8DDE6"),
    ("grey", "#9AA1AB"),
    ("slate", "#5E6772"),
    ("black", "#16181D"),
]

def swatch_svg(kind, name, color):
    if kind == "circle":
        shape = f'<circle cx="12" cy="12" r="10" fill="{color}" stroke="none"/>'
    else:
        shape = f'<rect x="2" y="2" width="20" height="20" fill="{color}" stroke="none"/>'
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">\n'
        f'  <!-- OneWoW swatch "{kind}_{name}" {color} - solid, do not tint -->\n'
        f'  {shape}\n</svg>\n'
    )

HEAD = ('<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"\n'
        '  fill="none" stroke="#FFFFFF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">\n')

def plain_svg(name, inner):
    return HEAD + f'  <!-- OneWoW icon "{name}" - original artwork for OneWoW -->\n  {inner}\n</svg>\n'

CIRCLE_SCALE = 0.6
CIRCLE_INNER_STROKE = 1.7

def circle_svg(name, inner):
    sw = f"{CIRCLE_INNER_STROKE / CIRCLE_SCALE:.3f}"
    return (HEAD + f'  <!-- OneWoW icon "{name}_circle" - original artwork for OneWoW -->\n'
            f'  {ring()}\n'
            f'  <g transform="translate(12 12) scale({CIRCLE_SCALE}) translate(-12 -12)" stroke-width="{sw}">\n'
            f'  {inner}\n  </g>\n</svg>\n')
