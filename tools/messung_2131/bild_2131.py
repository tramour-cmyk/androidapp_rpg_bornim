#!/usr/bin/env python3
# 2131 Prüfbild je Person: Spielkamera Handy (1080x2340, Dorf, vorn, Stehen), alt (main) links gegen neu (Zweig) rechts, darunter
# Ausschnitt Kopf und Hals 3-fach; Kragen rot markiert (Kasten wie kragen_2131.gd: Kopfknochen bis 10 cm unter neck_01, je Seite 13 cm).
# Aufruf: python3 tools/messung_2131/bild_2131.py <bilder> <log> <person> <ziel.webp> <commit alt> <commit neu>
import re, sys
from PIL import Image, ImageDraw, ImageFont
quelle, log, wer, ziel, ca, cn = sys.argv[1:7]
ARTEN = (sys.argv[7] if len(sys.argv) > 7 else 'alt,neu').split(',')
NAME = {'alt': 'alt = main %s' % ca, 'neu': 'neu = Zweig %s' % cn, 'lagen': 'neu, Rückseiten magenta (Lagen)'}
PX = 1080 / 3.4   # Bildpunkte je Meter (Kamera.NAH, KEEP_WIDTH)
try: F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 15)
except OSError: F = ImageFont.load_default()
GOLD = (235, 220, 170)
pos = {}
for z in open(log):
    m = re.match(r'BILD2131 (\w+) \S+_(alt|neu|lagen)\.png Kopf (-?\d+) (-?\d+) Hals (-?\d+) (-?\d+) Fuss (-?\d+) (-?\d+)', z)
    if m and m.group(1) == wer: pos[m.group(2)] = [int(x) for x in m.groups()[2:]]
W = 400
bild = Image.new('RGB', (2 * W, 900), (20, 18, 16)); d = ImageDraw.Draw(bild)
d.text((8, 6), '%s, vorn, Stehen - Spielkamera Handy (1080x2340), Dorf' % wer.capitalize(), font=F, fill=GOLD)
y_unten = 0
for s, (art, c) in enumerate([(a, NAME[a]) for a in ARTEN]):
    img = Image.open('%s/%s_%s.png' % (quelle, wer, art)).convert('RGB')
    kx, ky, hx, hy, fx, fy = pos[art]
    kasten = (hx - int(0.13 * PX), ky, hx + int(0.13 * PX), hy + int(0.10 * PX))
    # ganze Figur: vom Scheitel (Kopf + 0,3 m) bis unter die Füße, 500 breit
    top = ky - int(0.35 * PX); fig = (fx - 250, top, fx + 250, fy + 30)
    teil = img.crop(fig); f = W / teil.width
    teil = teil.resize((W, int(teil.height * f)), Image.LANCZOS); dt = ImageDraw.Draw(teil)
    dt.rectangle([(kasten[0] - fig[0]) * f, (kasten[1] - fig[1]) * f, (kasten[2] - fig[0]) * f, (kasten[3] - fig[1]) * f], outline=(230, 30, 30), width=2)
    bild.paste(teil, (s * W, 48)); d.text((s * W + 8, 26), c, font=F, fill=GOLD)
    y = 48 + teil.height + 26
    d.text((s * W + 8, y - 22), 'Ausschnitt Kopf und Hals, 3-fach', font=F, fill=GOLD)
    aus = (hx - 66, ky - 45, hx + 67, hy + 55)
    nah = img.crop(aus).resize((W, int((aus[3] - aus[1]) * W / (aus[2] - aus[0]))), Image.NEAREST); dn = ImageDraw.Draw(nah)
    g = W / (aus[2] - aus[0])
    dn.rectangle([(kasten[0] - aus[0]) * g, (kasten[1] - aus[1]) * g, (kasten[2] - aus[0]) * g, (kasten[3] - aus[1]) * g], outline=(230, 30, 30), width=2)
    bild.paste(nah, (s * W, y)); y_unten = max(y_unten, y + nah.height)
d.line([(W, 26), (W, y_unten)], fill=(80, 70, 60), width=2)
d.text((8, y_unten + 6), 'rot: Kragen (Kopfknochen bis 10 cm unter dem Hals, je Seite 13 cm)', font=F, fill=GOLD)
bild = bild.crop((0, 0, 2 * W, y_unten + 30))
for q in (80, 70, 60, 50, 40):
    bild.save(ziel, 'WEBP', quality=q)
    import os
    if os.path.getsize(ziel) < 60000: break
print('BILD', ziel, bild.size, os.path.getsize(ziel), 'Bytes, Qualität', q)
