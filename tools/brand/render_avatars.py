"""Flat illustrated avatars for the demo customers (no real people).

python3 tools/brand/render_avatars.py  -> assets/images/user/avatars/avatar_01..12.png
"""
import math
import os
import cairocffi as cairo

OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "images", "user", "avatars")
S = 256

# (background, shirt, skin, hair, style) in the order of DemoData._people
PEOPLE = [
    ("#DCE7FF", "#4B68FF", "#E0AC82", "#2B1D14", "short"),    # Ahmed
    ("#FFE3EC", "#D9467A", "#EDC09A", "#7A3E8E", "hijab"),    # Mona
    ("#E2F5EA", "#2F9E6A", "#C68A5E", "#1B1B1B", "curly"),    # Omar
    ("#FFF1D6", "#F29E38", "#F1C7A3", "#5B3A22", "long"),     # Sara
    ("#E8E4FF", "#6C4BD8", "#B97A50", "#111111", "short"),    # Youssef
    ("#E0F4F7", "#2A93A8", "#E8B48E", "#2C6E91", "hijab"),    # Nour
    ("#F3E6DA", "#8A5A3B", "#D49A6A", "#3A2618", "beard"),    # Karim
    ("#FCE4D6", "#E4683B", "#F0C4A0", "#2A1A12", "long"),     # Hana
    ("#E4ECF2", "#3E5A73", "#A86B45", "#141414", "curly"),    # Mahmoud
    ("#F6E3F7", "#A445B2", "#EBC0A0", "#B04A2C", "bun"),      # Laila
    ("#E6F0DA", "#5E8C31", "#CC915F", "#262626", "beard"),    # Tarek
    ("#FFE9E3", "#E2574C", "#F2C9A6", "#C2873F", "hijab"),    # Farida
]


def rgb(hexstr):
    h = hexstr.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def shade(hexstr, f):
    r, g, b = rgb(hexstr)
    return (r * f, g * f, b * f)


def draw(path, bg, shirt, skin, hair, style):
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, S, S)
    c = cairo.Context(surf)
    c.arc(S / 2, S / 2, S / 2, 0, 2 * math.pi)
    c.clip()
    c.set_source_rgb(*rgb(bg))
    c.paint()

    cx = S / 2
    # Hair behind the head (long hair / hijab drape).
    if style == "long":
        c.set_source_rgb(*rgb(hair))
        c.move_to(cx - 62, 110)
        c.curve_to(cx - 78, 170, cx - 70, 205, cx - 50, 215)
        c.line_to(cx + 50, 215)
        c.curve_to(cx + 70, 205, cx + 78, 170, cx + 62, 110)
        c.close_path()
        c.fill()
    if style == "hijab":
        c.set_source_rgb(*rgb(hair))
        c.arc(cx, 112, 66, math.pi, 2 * math.pi)
        c.line_to(cx + 70, 200)
        c.curve_to(cx + 40, 230, cx - 40, 230, cx - 70, 200)
        c.close_path()
        c.fill()

    # Shoulders.
    c.set_source_rgb(*rgb(shirt))
    c.move_to(cx - 100, S)
    c.curve_to(cx - 100, 200, cx - 60, 182, cx, 182)
    c.curve_to(cx + 60, 182, cx + 100, 200, cx + 100, S)
    c.close_path()
    c.fill()
    # Neck.
    if style != "hijab":
        c.set_source_rgb(*shade(skin, 0.9))
        c.rectangle(cx - 18, 150, 36, 36)
        c.fill()
        c.set_source_rgb(*shade(shirt, 0.8))
        c.move_to(cx - 26, 184)
        c.curve_to(cx - 10, 200, cx + 10, 200, cx + 26, 184)
        c.set_line_width(5)
        c.stroke()

    # Head.
    c.set_source_rgb(*rgb(skin))
    c.save()
    c.translate(cx, 115)
    c.scale(48, 56)
    c.arc(0, 0, 1, 0, 2 * math.pi)
    c.restore()
    c.fill()
    # Ears.
    if style not in ("hijab",):
        for side in (-1, 1):
            c.arc(cx + side * 48, 120, 9, 0, 2 * math.pi)
            c.fill()

    # Hair on top.
    c.set_source_rgb(*rgb(hair))
    if style in ("short", "beard"):
        c.move_to(cx - 50, 112)
        c.curve_to(cx - 54, 52, cx + 54, 52, cx + 50, 112)
        c.curve_to(cx + 40, 84, cx - 20, 80, cx - 50, 112)
        c.fill()
    elif style == "curly":
        for i in range(9):
            a = math.pi + i * math.pi / 8
            c.arc(cx + 44 * math.cos(a), 104 + 40 * math.sin(a), 15, 0, 2 * math.pi)
            c.fill()
    elif style in ("long", "bun"):
        c.move_to(cx - 52, 125)
        c.curve_to(cx - 60, 50, cx + 60, 50, cx + 52, 125)
        c.curve_to(cx + 30, 84, cx - 30, 84, cx - 52, 125)
        c.fill()
        if style == "bun":
            c.arc(cx, 52, 22, 0, 2 * math.pi)
            c.fill()
    elif style == "hijab":
        # The scarf frames the face.
        c.set_line_width(14)
        c.save()
        c.translate(cx, 117)
        c.scale(54, 62)
        c.arc(0, 0, 1, math.pi * 0.95, math.pi * 2.05)
        c.restore()
        c.stroke()
    if style == "beard":
        c.move_to(cx - 44, 128)
        c.curve_to(cx - 40, 178, cx + 40, 178, cx + 44, 128)
        c.curve_to(cx + 26, 150, cx - 26, 150, cx - 44, 128)
        c.fill()

    # Face.
    c.set_source_rgb(0.15, 0.12, 0.1)
    for side in (-1, 1):
        c.arc(cx + side * 17, 116, 4.5, 0, 2 * math.pi)
        c.fill()
    c.set_line_width(3)
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    for side in (-1, 1):
        c.move_to(cx + side * 10, 102)
        c.line_to(cx + side * 25, 100)
        c.stroke()
    c.set_source_rgb(0.62, 0.25, 0.22)
    c.arc(cx, 132, 13, math.pi * 0.15, math.pi * 0.85)
    c.stroke()
    # Cheeks.
    c.set_source_rgba(0.95, 0.45, 0.45, 0.25)
    for side in (-1, 1):
        c.arc(cx + side * 30, 132, 7, 0, 2 * math.pi)
        c.fill()

    surf.write_to_png(path)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for i, p in enumerate(PEOPLE, 1):
        draw(os.path.join(OUT, f"avatar_{i:02d}.png"), *p)
    print("ok", len(PEOPLE))
