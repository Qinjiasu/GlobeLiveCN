"""Render the GlobeLiveCN app icon: the China map in the night-study palette,
brass province borders, a glowing amber city pin and breathing rings.
App Store wants a 1024 × 1024 opaque PNG with no rounded corners.

    python3 scripts/make_icon.py
"""
import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
CHINA = ROOT / "Resources" / "china.json"
OUT = ROOT / "Resources" / "AppIcon-1024.png"
ASSETS = ROOT / "Resources" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon-1024.png"
WEB = ROOT / "docs" / "icon.png"

S = 2  # supersample
SIZE = 1024 * S


def hex_rgb(value):
    value = value.lstrip("#")
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4))


def radial_gradient(size, cx, cy, start, end, stops):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    dist = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
    t = np.clip((dist - start) / max(1e-6, end - start), 0, 1)
    out = np.zeros((size, size, 4), dtype=np.float32)
    for i in range(len(stops) - 1):
        p0, c0 = stops[i]
        p1, c1 = stops[i + 1]
        span = max(1e-6, p1 - p0)
        k = np.clip((t - p0) / span, 0, 1)
        mask = (t >= p0) & (t <= p1) if i < len(stops) - 2 else (t >= p0)
        for ch in range(4):
            out[..., ch] = np.where(mask, c0[ch] + (c1[ch] - c0[ch]) * k, out[..., ch])
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA")


# Albers equal-area conic (same as the app)
D2R = math.pi / 180
L0 = 105 * D2R
P1 = 25 * D2R
P2 = 47 * D2R
N = (math.sin(P1) + math.sin(P2)) / 2
C = math.cos(P1) ** 2 + 2 * N * math.sin(P1)
R0 = math.sqrt(C) / N


def albers(lng, lat):
    rho = math.sqrt(max(0, C - 2 * N * math.sin(lat * D2R))) / N
    th = N * (lng * D2R - L0)
    return rho * math.sin(th), R0 - rho * math.cos(th)


def main():
    data = json.loads(CHINA.read_text(encoding="utf-8"))
    provinces = data["p"]
    pts = []
    for _, rings in provinces:
        for r in rings:
            for i in range(0, len(r), 2):
                pts.append(albers(r[i], r[i + 1]))
    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    x0, x1 = min(xs), max(xs)
    y1, y0 = max(ys), min(ys)
    w0 = x1 - x0
    aspect = (y1 - y0) / w0

    size = SIZE
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    diag = np.clip((xx + yy) / (2 * size), 0, 1)[..., None]
    top = np.array(hex_rgb("#16304F"), dtype=np.float32)
    bottom = np.array(hex_rgb("#05070D"), dtype=np.float32)
    base = top * (1 - diag) + bottom * diag
    lamp = np.exp(-(((xx - size * 0.5) ** 2 + (yy - size * 0.34) ** 2) / (2 * (size * 0.4) ** 2)))[..., None]
    base = base + lamp * np.array([60, 110, 160], dtype=np.float32) * 0.20
    img = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8), "RGB").convert("RGBA")

    # Map panel
    px, py = size * 0.085, size * 0.145
    pw, ph = size - 2 * px, size - 2 * py
    radius = int(size * 0.095)
    panel_mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(panel_mask).rounded_rectangle((px, py, px + pw, py + ph), radius=radius, fill=255)

    sea = radial_gradient(size, size * 0.42, size * 0.34, size * 0.05, size * 0.85,
                          [(0.0, (*hex_rgb("#1A4A6E"), 255)),
                           (0.55, (*hex_rgb("#0E2C4A"), 255)),
                           (1.0, (*hex_rgb("#061426"), 255))])
    img.paste(sea, (0, 0), panel_mask)

    # Fit China into the panel, slightly left of centre like the app.
    fit = min(pw * 0.90, ph * 0.94 / aspect)
    cx = px + pw / 2 - fit * 0.034
    cy = py + ph / 2

    def P(lng, lat):
        qx, qy = albers(lng, lat)
        nx = (qx - x0) / w0
        ny = (y1 - qy) / w0
        return cx + (nx - 0.5) * fit, cy + (ny - aspect / 2) * fit

    lands = ["#1B4436", "#173B2F", "#204C3C", "#16372C", "#1D4737"]
    border = (*hex_rgb("#F2C879"), 235)
    land_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(land_layer)
    for idx, (_, rings) in enumerate(provinces):
        for r in rings:
            poly = [P(r[i], r[i + 1]) for i in range(0, len(r), 2)]
            if len(poly) >= 3:
                draw.polygon(poly, fill=(*hex_rgb(lands[idx % len(lands)]), 255))
    for _, rings in provinces:
        for r in rings:
            poly = [P(r[i], r[i + 1]) for i in range(0, len(r), 2)]
            if len(poly) >= 3:
                draw.line(poly + [poly[0]], fill=border, width=max(2, int(1.7 * S)), joint="curve")
    land_layer.putalpha(Image.composite(land_layer.split()[3], Image.new("L", (size, size), 0), panel_mask))
    img.alpha_composite(land_layer)

    # A handful of city lights
    lights = [(116.4, 39.9), (121.47, 31.23), (113.26, 23.13), (104.07, 30.57), (114.06, 22.54),
              (120.15, 30.27), (118.8, 32.06), (114.31, 30.59), (108.94, 34.34), (117.2, 39.13),
              (123.43, 41.8), (113.63, 34.75), (120.38, 36.07), (118.09, 24.48), (112.94, 28.23),
              (106.55, 29.56), (117.23, 31.82), (119.3, 26.07), (115.86, 28.68), (112.55, 37.87),
              (114.17, 22.3), (113.54, 22.2), (121.57, 25.03)]
    dots = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dots)
    for lng, lat in lights[1:]:
        x, y = P(lng, lat)
        r = size * 0.0042
        dd.ellipse((x - r, y - r, x + r, y + r), fill=(255, 214, 142, 235))
    img.alpha_composite(dots)

    # Hero pin at Beijing with breathing rings + glow
    hx, hy = P(116.4, 39.9)
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gr = size * 0.085
    gd.ellipse((hx - gr, hy - gr, hx + gr, hy + gr), fill=(242, 170, 90, 120))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=size * 0.045))
    img.alpha_composite(glow)

    pin = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    pd = ImageDraw.Draw(pin)
    for rad, alpha, width in [(0.058, 70, 2.6), (0.036, 130, 3.0)]:
        rr = size * rad
        pd.ellipse((hx - rr, hy - rr, hx + rr, hy + rr),
                   outline=(255, 214, 142, alpha), width=max(2, int(width * S)))
    pr = size * 0.018
    pd.ellipse((hx - pr, hy - pr, hx + pr, hy + pr), fill=(255, 226, 168, 255))
    img.alpha_composite(pin)

    # Panel frame
    frame = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    fd = ImageDraw.Draw(frame)
    fd.rounded_rectangle((px, py, px + pw, py + ph), radius=radius,
                         outline=(140, 200, 230, 90), width=max(2, int(1.6 * S)))
    img.alpha_composite(frame)

    final = img.convert("RGB").resize((1024, 1024), Image.LANCZOS)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    ASSETS.parent.mkdir(parents=True, exist_ok=True)
    WEB.parent.mkdir(parents=True, exist_ok=True)
    final.save(OUT, optimize=True)
    final.save(ASSETS, optimize=True)
    final.resize((512, 512), Image.LANCZOS).save(WEB)
    print("wrote", OUT, "and", ASSETS)


if __name__ == "__main__":
    main()
