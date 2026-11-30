#!/usr/bin/env python3
# 1676: Prüfbilder alt (main) links gegen neu rechts aus unterarm_bild_1676.gd, je Fall zwei WebP (höchstens 800 px, 60 KB):
#   <fall>.webp     Spielkamera 1:1 (Handy 540x1170), Ausschnitt 400x700 um den rechten Unterarm, Stelle markiert
#   <fall>-3x.webp  Ausschnitt um den rechten Unterarm, 3-fach
# Aufruf: unterarm_1676_blatt.py <ordner> <commit alt> <commit neu> <figur>   (im Ordner: alt_<fall>.png, neu_<fall>.png, stellen.txt)
import io, os, sys
from PIL import Image, ImageDraw, ImageFont

ordner, c_alt, c_neu, figur = sys.argv[1:5]
TITEL = {'schank': 'Schankraum, Gehen (wie t299.4)', 'axt': 'Dorf, Gehen mit Zweihänder (wie Bild 1621)', 'hinten': 'Dorf, Gehen, von hinten (Breite)'}
stellen = {}
for z in open(os.path.join(ordner, 'stellen.txt')):
    t = z.split()   # <seite> STELLE1676 <fall> x y
    if len(t) == 5 and t[1] == 'STELLE1676': stellen[(t[0], t[2])] = (int(t[3]), int(t[4]))
try:
    schrift = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 15)
except OSError:
    schrift = ImageFont.load_default()

def webp(im, p):
    for q in range(85, 10, -5):
        b = io.BytesIO(); im.save(b, 'WEBP', quality=q, method=6)
        if b.tell() <= 60000: break
    open(p, 'wb').write(b.getvalue()); print('BLATT', p, im.size, b.tell(), 'Byte, Güte', q)

def kasten(im, mx, my, w, h):
    x0 = min(max(0, mx - w // 2), im.width - w); y0 = min(max(0, my - h // 2), im.height - h)
    return im.crop((x0, y0, x0 + w, y0 + h)), (mx - x0, my - y0)

for fall in ('schank', 'axt', 'hinten'):
    paar = []
    for seite in ('alt', 'neu'):
        p = os.path.join(ordner, '%s_%s.png' % (seite, fall))
        if not os.path.exists(p): print('FEHLT', p); continue
        paar.append((seite, Image.open(p).convert('RGB'), stellen.get((seite, fall), (270, 585))))
    if len(paar) != 2: continue
    # 1:1, 400x700 je Seite
    voll = Image.new('RGB', (800, 760), (20, 20, 24)); d = ImageDraw.Draw(voll)
    d.text((6, 4), '1676 %s – %s' % (figur, TITEL[fall]), fill='white', font=schrift)
    for k, (seite, im, (mx, my)) in enumerate(paar):
        aus, (sx, sy) = kasten(im, mx, my - 120, 400, 700)   # Figur über dem Unterarm: Kasten 120 px höher
        sy += 120
        dd = ImageDraw.Draw(aus); r = 34
        dd.ellipse((sx - r, sy - r, sx + r, sy + r), outline=(255, 40, 40), width=3)
        voll.paste(aus, (k * 400, 40))
        d.text((k * 400 + 6, 22), ('alt (main %s)' % c_alt) if seite == 'alt' else ('neu (%s)' % c_neu), fill=(255, 220, 120), font=schrift)
    d.line((400, 22, 400, 760), fill='white', width=2)
    webp(voll, os.path.join(ordner, '1676-%s.webp' % fall))
    # 3-fach um den rechten Unterarm
    drei = Image.new('RGB', (800, 470), (20, 20, 24)); d = ImageDraw.Draw(drei)
    d.text((6, 4), '1676 %s – %s, rechter Unterarm 3-fach' % (figur, TITEL[fall]), fill='white', font=schrift)
    for k, (seite, im, (mx, my)) in enumerate(paar):
        aus, _ = kasten(im, mx, my, 132, 142)
        aus = aus.resize((396, 426), Image.NEAREST)
        drei.paste(aus, (k * 404, 42))
        d.text((k * 404 + 6, 22), ('alt (main %s)' % c_alt) if seite == 'alt' else ('neu (%s)' % c_neu), fill=(255, 220, 120), font=schrift)
    webp(drei, os.path.join(ordner, '1676-%s-3x.webp' % fall))
