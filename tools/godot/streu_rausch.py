#!/usr/bin/env python3
# Wilhelm 11.12.2026 (Build 319.5: Bodenleben kostet am A56 etwa 2 Bilder/s): die Rauschflecken für Laub und Moos im boden.gdshader
# nicht mehr je Bildpunkt rechnen (6 Mal Wertrauschen), sondern einmal hier als kachelbares Bild backen; der Shader liest es einmal.
# R = Laubflecken (drei Lagen), G = Moosflecken (zwei Lagen), B = Moos-Feinheit. Das Bild deckt 16 m; Wiederholungen je Lage ganzzahlig.
import os, sys
import numpy as np
from PIL import Image

N = 512
M = 16.0   # Meter je Bild (im Shader streu_rausch_m)
R = np.random.default_rng(1217)
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ZIEL = sys.argv[1] if len(sys.argv) > 1 else os.path.join(REPO, 'godot', 'daten', 'streu_rausch.bild')

def wert(zyklen):
    g = R.random((zyklen, zyklen))
    u = np.arange(N) * zyklen / N
    i = np.floor(u).astype(int); f = u - i; f = f * f * (3 - 2 * f)
    j = (i + 1) % zyklen
    x0 = g[:, i] * (1 - f) + g[:, j] * f            # längs x
    return x0[i, :] * (1 - f)[:, None] + x0[j, :] * f[:, None]

# Frequenzen wie bisher im Shader (je Meter): Laub 0,55 / 1,7 / 4,3; Moos 1,2 / 3,6; Feinheit 7
z = lambda fq: max(1, round(fq * M))
laub = wert(z(0.55)) * 0.55 + wert(z(1.7)) * 0.3 + wert(z(4.3)) * 0.15
moos = wert(z(1.2)) * 0.65 + wert(z(3.6)) * 0.35
fein = wert(z(7.0))
bild = np.stack([laub, moos, fein], -1)
Image.fromarray((np.clip(bild, 0, 1) * 255 + 0.5).astype(np.uint8), 'RGB').save(ZIEL, format='PNG')
print('streu_rausch', ZIEL, bild.shape, [round(float(a.min()), 2) for a in (laub, moos, fein)], [round(float(a.max()), 2) for a in (laub, moos, fein)])
