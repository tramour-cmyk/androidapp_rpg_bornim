#!/usr/bin/env python3
# 1694 D: Prüfbild aus bild_faust_1694.gd (alt und neu): je Waffe eine Zeile, alt links, neu rechts; je Seite Spielbild (Hand markiert)
# und Hand nah von vorn und von der Seite (dreifach vergrößerter Ausschnitt). Ergebnis WebP, höchstens 800 px breit.
#   python3 tools/messung_1694/bild_faust.py <alt-ordner> <neu-ordner> <alt-commit> <neu-commit> <hand.tsv> <aus.webp>
# hand.tsv: Zeilen „<ordner> <tag> <blick> <x> <y>“ (aus den Zeilen BILD1694)
import sys
from PIL import Image, ImageDraw, ImageFont

alt, neu, ca, cn, tsv, aus = sys.argv[1:7]
WAFFEN = [('longsword-5', 'Langschwert Stufe 5'), ('longsword-11', 'Langschwert Stufe 11'), ('greataxe-1', 'Großaxt Stufe 1')]
pos = {}
for z in open(tsv):
    o, t, b, x, y = z.split()
    pos[(o, t, b)] = (int(x), int(y))
try:
    F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 12)
except OSError:
    F = ImageFont.load_default()
SH = 260                     # Höhe einer Zeile
SW = int(540 * SH / 1170)    # Spielbild verkleinert
NAH = 120                    # Ausschnitt-Kantenlänge vor der Vergrößerung (Bildpunkte im 540er Bild), dreifach: 360 -> auf SH skaliert
W = 2 * (SW + 2 * SH // 2) + 30
bild = Image.new('RGB', (W, 20 + len(WAFFEN) * (SH + 18)), (24, 22, 20))
d = ImageDraw.Draw(bild)
d.text((6, 4), f'Held, rechte Hand · links alt {ca} · rechts neu {cn} · Ausschnitt 3-fach vorn und Seite', font=F, fill=(240, 235, 220))
for r, (tag, name) in enumerate(WAFFEN):
    y0 = 20 + r * (SH + 18)
    d.text((6, y0), name, font=F, fill=(240, 235, 220))
    x = 0
    for o, c in ((alt, ca), (neu, cn)):
        sp = Image.open(f'{o}/{tag}-spiel.png').convert('RGB')
        hx, hy = pos[(o, tag, 'spiel')]
        dd = ImageDraw.Draw(sp)
        dd.ellipse((hx - 22, hy - 22, hx + 22, hy + 22), outline=(255, 40, 40), width=3)
        bild.paste(sp.resize((SW, SH)), (x, y0 + 16))
        x += SW + 2
        for b in ('vorn', 'seite'):
            im = Image.open(f'{o}/{tag}-{b}.png').convert('RGB')
            hx, hy = pos[(o, tag, b)]
            k = im.crop((hx - NAH // 2, hy - NAH // 2, hx + NAH // 2, hy + NAH // 2)).resize((SH // 2 * 2 // 2, SH // 2 * 2 // 2))
            k = k.resize((SH // 2, SH // 2))
            bild.paste(k, (x, y0 + 16 + (0 if b == 'vorn' else SH // 2)))
            ImageDraw.Draw(bild).text((x + 3, y0 + 18 + (0 if b == 'vorn' else SH // 2)), b, font=F, fill=(255, 80, 80))
        ImageDraw.Draw(bild).text((x + 3, y0 + SH + 2), ('alt ' if o == alt else 'neu ') + c, font=F, fill=(255, 220, 120))
        x += SH // 2 + 26
if bild.width > 800:
    bild = bild.resize((800, int(bild.height * 800 / bild.width)))
bild.save(aus, 'WEBP', quality=82)
print(aus, bild.size)
