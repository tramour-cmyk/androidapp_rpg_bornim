#!/usr/bin/env python3
# 2121 Prüfbild: eine Person in einer Pose (vorn, Arme gehoben), alt gegen modular nebeneinander aus der Spielkamera (1080x2340, bild.sh),
# darunter Ausschnitt Kopf und Hals 2-fach. Abweichungen (Farbe um mehr als 40 von 255; Zellen von 20 Punkten mit mindestens 5) rot umrandet.
# Aufruf: python3 tools/messung_2121/bild_2121.py <bilder> <ziel.webp> <person> <vorn|arm> <commit alt> <commit modular>
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
quelle, ziel, wer, q, ca, cm = sys.argv[1:7]
FIG = (270, 870, 770, 1450)   # Figur im Handybild
KOPF = (420, 890, 620, 1040)
try: F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 16)
except OSError: F = ImageFont.load_default()
GOLD = (235, 220, 170)

def lade(a): return Image.open('%s/%s_%s_%s.png' % (quelle, wer, a, q)).convert('RGB')

def kaesten(a, b, box):
    d = np.abs(np.asarray(a.crop(box)).astype(int) - np.asarray(b.crop(box)).astype(int)).max(2) > 40
    k = [(x, y) for y in range(0, d.shape[0], 20) for x in range(0, d.shape[1], 20) if d[y:y + 20, x:x + 20].sum() >= 5]
    return k, int(d.sum())

a, m = lade('alt'), lade('modular')
s = 400 / (FIG[2] - FIG[0]); th = int((FIG[3] - FIG[1]) * s)
kh = int((KOPF[3] - KOPF[1]) * 2)
bild = Image.new('RGB', (800, 26 + 22 + th + 22 + kh + 24), (20, 18, 16))
dr = ImageDraw.Draw(bild)
qn = {'vorn': 'vorn, Stehen', 'arm': 'beide Arme gehoben'}[q]
dr.text((8, 5), '%s, %s – Spielkamera Handy (1080x2340), Dorf' % (wer.capitalize(), qn), fill=GOLD, font=F)
k, n = kaesten(a, m, FIG)
kk, _ = kaesten(a, m, KOPF)
for i, (im, nm) in enumerate(((a, 'alt %s (heute)' % ca), (m, 'modular %s (Probe)' % cm))):
    dr.text((i * 400 + 8, 28), nm, fill=GOLD, font=F)
    t = im.crop(FIG).resize((400, th), Image.LANCZOS)
    z = im.crop(KOPF).resize((400, kh), Image.NEAREST)
    if i == 1:
        d2, d3 = ImageDraw.Draw(t), ImageDraw.Draw(z)
        for (x, y) in k: d2.rectangle((x * s, y * s, (x + 20) * s, (y + 20) * s), outline=(255, 40, 40), width=2)
        for (x, y) in kk: d3.rectangle((x * 2, y * 2, x * 2 + 40, y * 2 + 40), outline=(255, 40, 40), width=2)
    bild.paste(t, (i * 400, 48)); bild.paste(z, (i * 400, 48 + th + 22))
dr.text((8, 48 + th + 3), 'Ausschnitt Kopf und Hals, 2-fach (rot: Abweichung alt/modular)', fill=GOLD, font=F)
dr.text((8, 48 + th + 22 + kh + 4), 'Abweichende Bildpunkte (>40/255) in der Figur: %d' % n, fill=GOLD, font=F)
bild.save(ziel, 'WEBP', quality=45, method=6)
print(ziel, bild.size, n)
