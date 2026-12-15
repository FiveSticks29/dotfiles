#!/usr/bin/env python3
"""Crop the part of your desktop wallpaper that sits behind a window.

Mimics `feh --bg-fill` (scale to cover the screen, center-crop), then cuts out
the window's client area so the cropped image lines up with the real wallpaper.

Needs Pillow:  sudo pacman -S python-pillow
Example:       ./wp-crop.py wallpaper.png --box 20,72,1880,988 -o minecraft-bg.png
Darkened like a see-through terminal (kitty background_opacity 0.9 on #1c1a21):
               ./wp-crop.py wallpaper.png --box 20,72,1880,988 --dim 0.9 -o bg-dark.jpg
"""
import argparse
from PIL import Image

p = argparse.ArgumentParser()
p.add_argument("wallpaper")
p.add_argument("--screen", default="1920x1080", help="monitor size, e.g. 1920x1080")
p.add_argument("--box", required=True, help="x,y,w,h of the window's inner area, in screen pixels")
p.add_argument("--dim", type=float, default=0.0,
               help="0-1: how strongly to blend toward --dim-color (kitty background_opacity)")
p.add_argument("--dim-color", default="1c1a21", help="hex colour to blend toward")
p.add_argument("-o", "--out", default="window-bg.png")
a = p.parse_args()

sw, sh = map(int, a.screen.lower().split("x"))
x, y, w, h = map(int, a.box.split(","))

img = Image.open(a.wallpaper).convert("RGB")
s = max(sw / img.width, sh / img.height)
nw, nh = round(img.width * s), round(img.height * s)
img = img.resize((nw, nh), Image.LANCZOS)
left, top = (nw - sw) // 2, (nh - sh) // 2
img = img.crop((left, top, left + sw, top + sh))

out = img.crop((x, y, x + w, y + h))
if a.dim > 0:
    c = a.dim_color.lstrip("#")
    tint = Image.new("RGB", out.size, tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)))
    out = Image.blend(out, tint, a.dim)  # out*(1-dim) + tint*dim
if a.out.lower().endswith((".jpg", ".jpeg")):
    out.save(a.out, quality=95, subsampling=0)
else:
    out.save(a.out)
print(f"saved {a.out} ({w}x{h}) from screen {sw}x{sh} at +{x}+{y}")
