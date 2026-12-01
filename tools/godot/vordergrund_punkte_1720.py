#!/usr/bin/env python3
# 1720 (Chef 30.11., 20:19: „zuerst lokal am Bild, Prüfer sieht das Bild“): zeichnet die Bodenpunkte von tests/vordergrund_1720.gd
# in die Bilder je Stelle und Schalter und schreibt die Tabelle. Punkt grün: in Sicht hell, rot: in Sicht fast schwarz,
# gelb: gesehen außer Sicht, blau: nie gesehen (gefüllt = fast schwarz). Je Stelle eine Reihe der Schalter nebeneinander.
# Aufruf: python3 tools/godot/vordergrund_punkte_1720.py <ordner mit <schalter>/<stelle>.png|txt> <ziel> <beschriftung>
import os, re, sys
from PIL import Image, ImageDraw, ImageFont

R, Z, TEXT = sys.argv[1], sys.argv[2], sys.argv[3]
os.makedirs(Z, exist_ok=True)
SCHALTER = [s for s in ['alt', 'nebel_aus', 'licht_mittag', 'loch_aus', 'vorn_A', 'vorn_B', 'licht_B'] if os.path.isdir(os.path.join(R, s))]
STELLEN = ['wald_11_19', 'tiefwald_9_12', 'hoehle_krogg', 'hoehle_10_9', 'dorf_12_12', 'dorf_blatt_19_15', 'bild_2127']
FARBE = {2: (40, 220, 60), 1: (240, 200, 40), 0: (60, 120, 255)}
try: FONT = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 15)
except OSError: FONT = ImageFont.load_default()

def lies(p):
    zeilen = open(p).read().splitlines()
    kopf = zeilen[0]
    pkt = [tuple(int(v) for v in z.split(',')) for z in zeilen[1:] if z]
    return kopf, pkt

def zahl(kopf, k):
    m = re.search(r' %s=(\d+)/(\d+)' % k, kopf)
    return (int(m.group(1)), int(m.group(2))) if m else (0, 0)

tabelle = ['| Stelle | ' + ' | '.join(SCHALTER) + ' |', '|---|' + '---|' * len(SCHALTER)]
for st in STELLEN:
    bilder, zelle = [], []
    for s in SCHALTER:
        p = os.path.join(R, s, st)
        if not os.path.exists(p + '.png'):
            zelle.append('–'); continue
        kopf, pkt = lies(p + '.txt')
        im = Image.open(p + '.png').convert('RGB')
        d = ImageDraw.Draw(im)
        for x, y, nb, sw in pkt:
            c = (230, 30, 30) if (nb == 2 and sw) else FARBE[nb]
            if nb == 2 or sw: d.ellipse([x - 2, y - 2, x + 2, y + 2], fill=c, outline=(0, 0, 0))
            else: d.ellipse([x - 2, y - 2, x + 2, y + 2], outline=c)
        a, b = zahl(kopf, 'sicht'); g = zahl(kopf, 'gesehen'); n = zahl(kopf, 'nie')
        rot = ' ROT' if 'ROT' in kopf.split()[-1] else ''
        kampf = re.search(r'kampf=(\w+) monster=(\d+)', kopf)
        txt = '%s %s\nin Sicht schwarz %d/%d (%.0f %%)%s\ngesehen %d/%d, nie %d/%d\nKampf %s, Aufrufe %s' % (
            st, s, a, b, 100 * a / max(b, 1), rot, g[0], g[1], n[0], n[1], kampf.group(1) if kampf else '?',
            re.search(r'aufrufe=(\d+)', kopf).group(1))
        d.rectangle([0, 0, 540, 82], fill=(0, 0, 0))
        d.multiline_text((6, 4), txt, fill=(212, 175, 106), font=FONT)
        bilder.append(im)
        zelle.append('%d/%d (%.0f %%)%s; gesehen %d/%d; nie %d/%d' % (a, b, 100 * a / max(b, 1), rot, g[0], g[1], n[0], n[1]))
    tabelle.append('| %s | %s |' % (st, ' | '.join(zelle)))
    if not bilder: continue
    w = sum(i.width for i in bilder) + 4 * (len(bilder) - 1)
    reihe = Image.new('RGB', (w, bilder[0].height + 26), (0, 0, 0))
    x = 0
    for i in bilder:
        reihe.paste(i, (x, 0)); x += i.width + 4
    ImageDraw.Draw(reihe).text((6, bilder[0].height + 4), '1720 %s · %s · grün in Sicht hell, rot in Sicht schwarz, gelb gesehen, blau nie gesehen'
                               % (st, TEXT), fill=(212, 175, 106), font=FONT)
    reihe.save(os.path.join(Z, '1720-punkte-%s.webp' % st), quality=80)
open(os.path.join(Z, '1720-tabelle.md'), 'w').write('\n'.join(tabelle) + '\n')
print('\n'.join(tabelle))
