#!/usr/bin/env python3
"""Gera Scripts/dmg-background.png no padrao arrastar-para-Applications.

Janela do DMG: 720x440 pt. Background em 1440x880 px (2x).
Icone do app centrado em (200, 200) pt, Applications em (520, 200) pt,
icones de 128 pt. O background carrega so fundo claro, glow violeta
atras do icone do app e o chevron central; icones e rotulos sao do Finder.
"""
from PIL import Image, ImageDraw, ImageFilter
import os

SCALE = 4  # supersampling; reduzido para 2x no fim
W, H = 720 * SCALE, 440 * SCALE
APP_CENTER = (200 * SCALE, 200 * SCALE)
BACKGROUND = (245, 243, 255)
GLOW = (124, 58, 237)
CHEVRON = (58, 58, 60)

img = Image.new("RGB", (W, H), BACKGROUND)

glow = Image.new("L", (W, H), 0)
gd = ImageDraw.Draw(glow)
r = 150 * SCALE
gd.ellipse(
    [APP_CENTER[0] - r, APP_CENTER[1] - r, APP_CENTER[0] + r, APP_CENTER[1] + r],
    fill=72,
)
glow = glow.filter(ImageFilter.GaussianBlur(55 * SCALE))
img = Image.composite(Image.new("RGB", (W, H), GLOW), img, glow)

d = ImageDraw.Draw(img)
cx, cy = W // 2, 200 * SCALE
half_w, half_h = 17 * SCALE, 27 * SCALE
width = 10 * SCALE
points = [(cx - half_w, cy - half_h), (cx + half_w, cy), (cx - half_w, cy + half_h)]
d.line(points, fill=CHEVRON, width=width, joint="curve")
for px, py in (points[0], points[2]):
    d.ellipse([px - width // 2, py - width // 2, px + width // 2, py + width // 2], fill=CHEVRON)

out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "dmg-background.png")
img = img.resize((1440, 880), Image.LANCZOS)
img.save(out, dpi=(144, 144))  # 1440px a 144dpi = 720pt: cabe exato na janela
print(out, img.size)
