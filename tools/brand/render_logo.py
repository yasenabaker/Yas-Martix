"""Renders the Yas-Martix logo (Option C: YM monogram, chosen Dec 2026) to
every PNG the project uses: app logos, admin lockups, splash marks, app and
web icons. Design: https://claude.ai/artifact/Rm3HtT5H5wq6cry2RXUo64

Usage (in an empty folder):
    npm i @fontsource/space-grotesk @fontsource/inter
    pip install playwright && playwright install chromium
    python3 render_logo.py        # writes ./out/*.png
Then copy the files as listed in docs/ISSUES_LOG.md (APP-25).
"""
import os, time
from playwright.sync_api import sync_playwright

ACC = "#4B68FF"; INK = "#141821"; WHITE = "#FFFFFF"; ACC_ON_DARK = "#7D93FF"
FONTS = os.path.abspath("node_modules/@fontsource")
OUT = "out"; os.makedirs(OUT, exist_ok=True)

def mark(ink, acc, size):
    return (f'<svg width="{size}" height="{size}" viewBox="0 0 100 100">'
            f'<path d="M18 90 V14 L50 54 L82 14 V90" fill="none" stroke="{ink}" stroke-width="11" '
            f'stroke-linejoin="miter" stroke-miterlimit="10"></path>'
            f'<rect x="44.5" y="54" width="11" height="36" fill="{acc}"></rect></svg>')

def words(ink, acc, px, align):  # the tagline is spaced by align_tagline()
    return (f'<div style="display:flex;flex-direction:column;gap:{px*0.18}px;align-items:{align}">'
            f'<span class="wm" style="font-family:SG;font-weight:600;font-size:{px}px;letter-spacing:-0.01em;color:{ink};line-height:1;white-space:nowrap">Yas Martix</span>'
            f'<span class="tag" style="font-family:IN;font-weight:500;font-size:{round(px*0.3)}px;color:{acc};line-height:1;white-space:nowrap">ONLINE STORE</span></div>')

import base64, io
import numpy as np
from PIL import Image

S_MEASURE = 4  # measured on a 4x render: quarter-pixel precision

def _ink(pg, show):
    """Alpha mask of one line of text ("wm" or "tag"), everything else hidden."""
    pg.evaluate("""(show) => { for (const el of document.querySelectorAll('svg, .wm, .tag'))
                     el.style.opacity = el.classList.contains(show) ? '1' : '0'; }""", show)
    png = pg.locator("#c").screenshot(omit_background=True, scale="device")
    a = np.array(Image.open(io.BytesIO(png)).convert("RGBA"))[..., 3] > 100
    return a

def _cols(m):
    c = np.where(m.any(0))[0]
    return c[0], c[-1]

def align_tagline(pg):
    """ONLINE STORE spans the name, measured on real pixels (not glyph boxes):
    its O starts under the middle of the Y's left arm (Option B, chosen
    2026-12-16) and its E ends exactly at the x's right edge."""
    name = _ink(pg, "wm")
    rows = np.where(name.any(1))[0]; top, bottom = rows[0], rows[-1]; h = bottom - top
    left = np.where(name[top + int(h * 0.45): top + int(h * 0.55)].any(0))[0][0]
    right = _cols(name)[1]
    s = dx = 0.0
    for _ in range(10):
        pg.evaluate("""([s, dx]) => { const t = document.querySelector('.tag');
            t.style.letterSpacing = s + 'px'; t.style.marginRight = (-s) + 'px';
            t.style.transform = 'translateX(' + dx + 'px)'; }""", [s, dx])
        tl, tr = _cols(_ink(pg, "tag"))
        if abs(tl - left) <= 1 and abs(tr - right) <= 1:
            break
        s += ((right - left) - (tr - tl)) / S_MEASURE / 11
        dx += (left - tl) / S_MEASURE
    else:
        raise SystemExit("tagline did not converge")
    pg.evaluate("() => { for (const el of document.querySelectorAll('svg, .wm, .tag')) el.style.opacity = '1'; }")
    print(f"  tagline: spacing {s:.2f}px, shift {dx:.2f}px, edges {(tl-left)/S_MEASURE:+.2f}/{(tr-right)/S_MEASURE:+.2f}px")
def _b64(path):
    return base64.b64encode(open(path, "rb").read()).decode()
SG = _b64(f"{FONTS}/space-grotesk/files/space-grotesk-latin-600-normal.woff2")
IN = _b64(f"{FONTS}/inter/files/inter-latin-500-normal.woff2")
HEAD = f"""<style>
@font-face{{font-family:SG;font-weight:600;src:url(data:font/woff2;base64,{SG}) format('woff2')}}
@font-face{{font-family:IN;font-weight:500;src:url(data:font/woff2;base64,{IN}) format('woff2')}}
html,body{{margin:0;background:transparent}}
#c{{display:inline-flex}}
</style>"""

jobs = {
  # Stacked logo (kept in docs/brand): light = for light backgrounds.
  "yas_martix_logo_stacked_light.png": f'<div id="c" style="flex-direction:column;align-items:center;gap:36px;padding:24px">{mark(INK,ACC,260)}{words(INK,ACC,96,"center")}</div>',
  "yas_martix_logo_stacked_dark.png":  f'<div id="c" style="flex-direction:column;align-items:center;gap:36px;padding:24px">{mark(WHITE,ACC_ON_DARK,260)}{words(WHITE,ACC_ON_DARK,96,"center")}</div>',
  # The app's logo (assets/logos): the mark beside the name.
  "yas_martix_logo_light.png": f'<div id="c" style="align-items:center;gap:40px;padding:16px">{mark(INK,ACC,220)}{words(INK,ACC,104,"flex-start")}</div>',
  "yas_martix_logo_dark.png":  f'<div id="c" style="align-items:center;gap:40px;padding:16px">{mark(WHITE,ACC_ON_DARK,220)}{words(WHITE,ACC_ON_DARK,104,"flex-start")}</div>',
  # Splash (Android 12 icon area: 1152 px with the mark inside the middle 768 px circle).
  "splash_mark_light.png": f'<div id="c" style="width:1152px;height:1152px;align-items:center;justify-content:center">{mark(INK,ACC,520)}</div>',
  "splash_mark_dark.png":  f'<div id="c" style="width:1152px;height:1152px;align-items:center;justify-content:center">{mark(WHITE,ACC_ON_DARK,520)}</div>',
  # App icon: full-bleed dark tile (the OS rounds the corners).
  "app_icon.png": f'<div id="c" style="width:1024px;height:1024px;background:{INK};align-items:center;justify-content:center">{mark(WHITE,ACC,620)}</div>',
  # Android adaptive-icon foreground: the mark inside the 66% safe zone.
  "app_icon_foreground.png": f'<div id="c" style="width:1024px;height:1024px;align-items:center;justify-content:center">{mark(WHITE,ACC,640)}</div>',
  # Favicon / web icons: rounded dark tile.
  "web_icon.png": f'<div id="c" style="width:512px;height:512px;background:{INK};border-radius:112px;align-items:center;justify-content:center">{mark(WHITE,ACC,310)}</div>',
  "web_icon_maskable.png": f'<div id="c" style="width:512px;height:512px;background:{INK};align-items:center;justify-content:center">{mark(WHITE,ACC,240)}</div>',
}

with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(device_scale_factor=S_MEASURE)
    for name, body in jobs.items():
        pg.set_content(f"<html><head>{HEAD}</head><body>{body}</body></html>")
        pg.evaluate("Promise.all([document.fonts.load('600 20px SG'), document.fonts.load('500 20px IN')])")
        time.sleep(0.3)
        if pg.locator(".tag").count():
            align_tagline(pg)
        ok = pg.evaluate("document.fonts.check('600 20px SG') && document.fonts.check('500 20px IN')")
        pg.locator("#c").screenshot(path=f"{OUT}/{name}", omit_background=True, scale="css")
        print(name, "fonts ok" if ok else "FONTS MISSING")
    b.close()

with open(f"{OUT}/yas_martix_mark.svg", "w") as f:
    f.write('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
            f'<path d="M18 90 V14 L50 54 L82 14 V90" fill="none" stroke="{INK}" stroke-width="11" stroke-linejoin="miter" stroke-miterlimit="10"/>'
            f'<rect x="44.5" y="54" width="11" height="36" fill="{ACC}"/></svg>\n')
