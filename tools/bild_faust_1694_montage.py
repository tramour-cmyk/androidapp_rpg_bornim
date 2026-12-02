#!/usr/bin/env python3
# 1694-Ü96 (zweiter Bildlauf, nur fürs Bild): Blätter aus den Bildern von bild_faust_1694.gd (ALLE=1, eigene Nahkamera je Art).
#   python3 tools/bild_faust_1694_montage.py <bilder> <aus> <commit>
# <bilder>/{Stehen,Gehen,ls5,ls5alt,axtalt}/<art>-<stufe>-{spiel,nah}.png und <ordner>.txt (Ausgabe des Laufs, Zeilen BILD1694)
import json, os, re, sys
from PIL import Image, ImageDraw, ImageFont

B, O, C = sys.argv[1], sys.argv[2], sys.argv[3]
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ARTEN = [('dagger', 'Dolch'), ('shortsword', 'Kurzschwert'), ('scimitar', 'Krummsäbel'), ('handaxe', 'Handbeil'), ('mace', 'Streitkolben'),
         ('spear', 'Speer'), ('longsword', 'Langschwert'), ('battleaxe', 'Streitaxt'), ('morningstar', 'Morgenstern'),
         ('warhammer', 'Kriegshammer'), ('greatsword', 'Großschwert'), ('greataxe', 'Großaxt'), ('maul', 'Zweihandhammer'),
         ('halberd', 'Hellebarde'), ('staff', 'Stab'), ('shortbow', 'Kurzbogen'), ('longbow', 'Langbogen'), ('light_crossbow', 'Armbrust')]
F = lambda n: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', n)
ROT = (230, 0, 0)


def zeilen(ordner):
    p = f'{B}/{ordner}.txt'
    return open(p, encoding='utf-8', errors='replace').read() if os.path.exists(p) else ''


def hand_px(ordner, tag):
    # Lage im Lauf in Punkten von get_texture().get_size() (beim Lauf 270 breit), das gespeicherte Bild ist 540 breit
    m = re.search(r'BILD1694 %s Hand im Spielbild bei (\d+), (\d+).*Bild (\d+)x' % re.escape(tag), zeilen(ordner))
    return (int(m.group(1)) * 540 // int(m.group(3)), int(m.group(2)) * 540 // int(m.group(3))) if m else None


def seite(ordner, tag):
    m = re.search(r'BILD1694 %s nah Seite (\w)' % re.escape(tag), zeilen(ordner))
    return m.group(1) if m else '?'


def nah(ordner, tag, w):
    # Nahkamera 540x1170, Faust in der Mitte: mittleres Quadrat, rote Markierung um die Faust
    p = f'{B}/{ordner}/{tag}-nah.png'
    if not os.path.exists(p): return None
    im = Image.open(p).convert('RGB').crop((0, 315, 540, 855)).resize((w, w), Image.LANCZOS)
    r = int(w * 0.4)   # Kreis um die ganze Faust, nicht über die Finger
    ImageDraw.Draw(im).ellipse((w // 2 - r, w // 2 - r, w // 2 + r, w // 2 + r), outline=ROT, width=2)
    return im


def spiel(ordner, tag, w, h):
    # Spielkamera 540x1170: Ausschnitt um den Helden (Faust als Bezug), verkleinert, Faust rot markiert
    p = f'{B}/{ordner}/{tag}-spiel.png'
    hp = hand_px(ordner, tag)
    if not os.path.exists(p) or hp is None: return None
    im = Image.open(p).convert('RGB')
    bw, bh = 300, int(300 * h / w)
    x0 = min(max(hp[0] - bw // 2, 0), 540 - bw); y0 = min(max(hp[1] - bh // 2, 0), 1170 - bh)
    im = im.crop((x0, y0, x0 + bw, y0 + bh)).resize((w, h), Image.LANCZOS)
    k = w / bw; x, y = (hp[0] - x0) * k, (hp[1] - y0) * k
    ImageDraw.Draw(im).ellipse((x - 7, y - 7, x + 7, y + 7), outline=ROT, width=2)
    return im


def leer(w, h, text):
    im = Image.new('RGB', (w, h), (40, 0, 0)); ImageDraw.Draw(im).text((4, h // 2 - 6), text, fill=(255, 255, 255), font=F(10)); return im


ST = json.load(open(f'{REPO}/godot/daten/waffen/staffel.json'))['waffen']
TW, NH, SH, LH = 132, 122, 109, 24
BEKANNT = 'bekannt: Waffen ohne Licht (fast schwarz), eigener Vorgang (Sokrates 02.12., 03:43)'


def blatt(ordner, titel, datei):
    W = 6 * TW + 5; H = 30 + 3 * (NH + SH + LH + 1)
    b = Image.new('RGB', (W, H), (0, 0, 0)); d = ImageDraw.Draw(b); d.text((3, 2), titel, fill=(255, 255, 255), font=F(10)); d.text((3, 15), BEKANNT, fill=(255, 210, 0), font=F(10))
    for i, (a, n) in enumerate(ARTEN):
        f = ST[a][0]; tag = f'{a}-{f["ab"]}'
        x = 1 + (i % 6) * (TW + 1); y = 30 + (i // 6) * (NH + SH + LH + 1)
        b.paste(nah(ordner, tag, NH) or leer(TW, NH, 'kein Bild'), (x + (TW - NH) // 2, y))
        b.paste(spiel(ordner, tag, TW, SH) or leer(TW, SH, 'kein Bild'), (x, y + NH))
        s = seite(ordner, tag)
        d.text((x + 2, y + NH + SH + 1), f'{n} St.{f["ab"]}' + (' · li. Hand' if s == 'l' else ''), fill=(255, 255, 255), font=F(9))
        d.text((x + 2, y + NH + SH + 13), f['datei'].split('_', 1)[1][:26], fill=(180, 180, 180), font=F(8))
    b.save(f'{O}/{datei}.webp', quality=int(os.environ.get('Q', '50')), method=6)
    print(datei, b.size, os.path.getsize(f'{O}/{datei}.webp'))


blatt('Stehen', f'1694 Stehen · Held Mensch Mann · je Art erste Form · oben eigene Nahkamera auf die Faust (rot), unten Spielkamera 540x1170 · {C}', '1694-faust-stehen')
blatt('Gehen', f'1694 Gehen (bei 0,3 angehalten) · sonst wie Stehen · {C}', '1694-faust-gehen')
b = Image.new('RGB', (400, 60), (0, 0, 0)); ImageDraw.Draw(b).text((5, 20), '1694 Hieb: folgt (Kampfmodelle, Sokrates 02.12., 01:22)', fill=(255, 255, 255), font=F(12))
b.save(f'{O}/1694-faust-hieb.webp', quality=70)

# alt gegen neu: gleiche Kamera (Ort, Drehung, Nahkamera fest), gleiche Pose (Stehen bei 0,3)
SP = [('Langschwert 5 alt', '0231d641b (gebilligt)', 'ls5alt', 'longsword-5'), ('Langschwert 5 neu', C, 'ls5', 'longsword-5'),
      ('Großaxt 1 alt', '0d9cacdbd (Stiel 7 cm)', 'axtalt', 'greataxe-1'), ('Großaxt 1 neu', C, 'Stehen', 'greataxe-1')]
CW = 196; NW = 196; SW = 196; SH2 = 170
b = Image.new('RGB', (4 * CW + 3, 30 + NW + SH2 + 30), (0, 0, 0)); d = ImageDraw.Draw(b); d.text((3, 15), BEKANNT, fill=(255, 210, 0), font=F(10))
d.text((3, 3), '1694 alt gegen neu · Stehen · gleiche Kamera, gleiche Pose · oben Nahkamera, unten Spielkamera', fill=(255, 255, 255), font=F(10))
for i, (n, c, o, tag) in enumerate(SP):
    x = i * (CW + 1)
    b.paste(nah(o, tag, NW) or leer(NW, NW, 'Faust außerhalb der festen Nahkamera'), (x, 30))
    b.paste(spiel(o, tag, SW, SH2) or leer(SW, SH2, 'kein Bild'), (x, 30 + NW))
    d.text((x + 2, 30 + NW + SH2 + 2), n, fill=(255, 255, 255), font=F(10)); d.text((x + 2, 30 + NW + SH2 + 15), c, fill=(180, 180, 180), font=F(9))
b.save(f'{O}/1694-faust-altneu.webp', quality=int(os.environ.get('Q', '50')) + 10, method=6)
print('1694-faust-altneu', b.size, os.path.getsize(f'{O}/1694-faust-altneu.webp'))
