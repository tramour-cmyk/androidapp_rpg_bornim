#!/usr/bin/env python3
# Wilhelm (11.12.2026, Probe „Boden der Gebietskarten lebendiger“): malt eine kachelbare Waldstreu als Bild fuer boden.gdshader
# (Variante A): dunkle Erde, altes Laub (Eiche, Buche, Ahornrest) in matten Braun- und Ockertoenen, Fichtennadeln, duenne Zweige,
# kleine Kiesel. Eigene Arbeit, keine fremde Vorlage. Alles mit Umlauf gezeichnet, damit die Kachel nahtlos wiederholt.
# Aufruf: python3 tools/godot/waldstreu.py [ziel.bild] (Standard godot/daten/waldstreu.bild, PNG-Bytes wie die anderen .bild)
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

N = 512                      # Bildpunkte; im Shader 1,7 m je Kachel des Bildes
R = np.random.default_rng(1211)
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ZIEL = sys.argv[1] if len(sys.argv) > 1 else os.path.join(REPO, 'godot', 'daten', 'waldstreu.bild')

def rauschen(zelle, saat):
    g = np.random.default_rng(saat).random((N // zelle + 1, N // zelle + 1))
    g[-1, :] = g[0, :]; g[:, -1] = g[:, 0]
    y, x = np.mgrid[0:N, 0:N] / zelle
    i, j = y.astype(int), x.astype(int); fy, fx = y - i, x - j
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    return (g[i, j] * (1 - fx) + g[i, j + 1] * fx) * (1 - fy) + (g[i + 1, j] * (1 - fx) + g[i + 1, j + 1] * fx) * fy

# Grund: feuchte Erde, fleckig, mit Humus dunkler
n = 0.55 * rauschen(64, 1) + 0.3 * rauschen(16, 2) + 0.15 * rauschen(4, 3)
erde_hell = np.array([74, 58, 42]); erde_dunkel = np.array([34, 27, 21])
grund = erde_dunkel + (erde_hell - erde_dunkel) * n[..., None]
bild = Image.fromarray(grund.clip(0, 255).astype(np.uint8), 'RGB')

LAUB = [(84, 72, 50), (74, 62, 44), (92, 84, 58), (78, 74, 48), (62, 54, 40), (70, 62, 46), (86, 82, 56), (54, 46, 36)]   # Chef 11.12., 11:02: nicht rostfarben; Grauoliv und Dunkelbraun

def umlauf(fn):
    for dx in (-N, 0, N):
        for dy in (-N, 0, N):
            fn(dx, dy)

def blatt(d, cx, cy, laenge, breite, winkel, farbe, form):
    pts = []
    for k in range(24):
        t = k / 23.0                                  # 0 Stiel bis 1 Spitze
        if form == 'eiche':                           # gebuchteter Rand
            w = breite * math.sin(math.pi * t) ** 0.8 * (0.75 + 0.25 * math.cos(t * math.pi * 7))
        elif form == 'buche':
            w = breite * math.sin(math.pi * t) ** 0.7
        else:                                          # schmales Weidenblatt, eingerollt
            w = breite * 0.5 * math.sin(math.pi * t)
        pts.append((t * laenge - laenge / 2, w))
    pts = pts + [(x, -y) for x, y in reversed(pts)]
    c, s = math.cos(winkel), math.sin(winkel)
    poly = [(cx + x * c - y * s, cy + x * s + y * c) for x, y in pts]
    schatten = [(x + 1.5, y + 2.0) for x, y in poly]
    dunkel = tuple(int(v * 0.45) for v in farbe)
    ader = tuple(int(v * 0.7) for v in farbe)
    def zeichne(dx, dy):
        d.polygon([(x + dx, y + dy) for x, y in schatten], fill=(22, 17, 13))
        d.polygon([(x + dx, y + dy) for x, y in poly], fill=farbe, outline=dunkel)
        d.line([(cx + dx - laenge / 2 * c, cy + dy - laenge / 2 * s), (cx + dx + laenge / 2 * c, cy + dy + laenge / 2 * s)], fill=ader, width=1)
    umlauf(zeichne)

d = ImageDraw.Draw(bild)
# Zweige zuerst (unter dem Laub)
for _ in range(26):
    x, y = R.random(2) * N; a = R.random() * math.tau; L = R.uniform(30, 90)
    farbe = tuple(int(v) for v in R.choice([(58, 46, 34), (72, 60, 46), (48, 40, 32)]))
    pts = [(x, y)]
    for k in range(4):
        a += R.uniform(-0.35, 0.35); x += math.cos(a) * L / 4; y += math.sin(a) * L / 4; pts.append((x, y))
    w = int(R.integers(2, 4))
    umlauf(lambda dx, dy: (d.line([(p[0] + dx + 1, p[1] + dy + 2) for p in pts], fill=(20, 16, 12), width=w),
                           d.line([(p[0] + dx, p[1] + dy) for p in pts], fill=farbe, width=w)))
# Laub in drei Lagen, unten dunkel und zerfallen, oben heller
for lage, (zahl, hell) in enumerate([(520, 0.6), (420, 0.8), (260, 1.0)]):
    for _ in range(zahl):
        f = LAUB[int(R.integers(len(LAUB)))]
        f = tuple(int(min(255, v * hell * R.uniform(0.85, 1.1))) for v in f)
        form = R.choice(['eiche', 'buche', 'buche', 'weide'])
        L = R.uniform(14, 30) if form != 'weide' else R.uniform(16, 26)
        blatt(d, R.random() * N, R.random() * N, L, L * R.uniform(0.28, 0.42), R.random() * math.tau, f, form)
# Fichtennadeln
for _ in range(900):
    x, y = R.random(2) * N; a = R.random() * math.tau; L = R.uniform(4, 8)
    farbe = tuple(int(v) for v in R.choice([(74, 62, 44), (60, 52, 38), (84, 72, 52)]))
    umlauf(lambda dx, dy: d.line([(x + dx, y + dy), (x + dx + math.cos(a) * L, y + dy + math.sin(a) * L)], fill=farbe, width=1))
# Kiesel
for _ in range(40):
    x, y = R.random(2) * N; r = R.uniform(2.5, 5.5); g = int(R.uniform(70, 100))
    umlauf(lambda dx, dy: (d.ellipse([x + dx - r + 1, y + dy - r * 0.7 + 2, x + dx + r + 1, y + dy + r * 0.7 + 2], fill=(20, 17, 14)),
                           d.ellipse([x + dx - r, y + dy - r * 0.7, x + dx + r, y + dy + r * 0.7], fill=(g, g - 4, g - 10)),
                           d.ellipse([x + dx - r * 0.5, y + dy - r * 0.6, x + dx + r * 0.2, y + dy - r * 0.1], fill=(g + 18, g + 14, g + 8))))
bild = bild.filter(ImageFilter.GaussianBlur(0.6))
os.makedirs(os.path.dirname(ZIEL), exist_ok=True)
bild.save(ZIEL, format='PNG')
print('waldstreu', ZIEL, bild.size)
