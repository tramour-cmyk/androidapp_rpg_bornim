#!/usr/bin/env python3
# 2182: Blätter aus dem einen Bildlauf (tools/bild_faust_2182_lauf.sh): je Waffe ein Blatt (Zeilen Stehen, Gehen, Hieb; alt links, neu
# rechts; je Kachel Spielkamera 540x1170 als Ausschnitt um die Haltehand und Nahkamera auf die Haltehand von ihrer Seite), dazu ein
# Sammelblatt Hieb der zehn Waffen, die schon saßen. Unter jeder Kachel das Wort aus <bilder>/urteil.json („passt“/„falsch“; fehlt: „?“).
#   python3 tools/bild_faust_2182_montage.py <bilder> <aus> <commit neu> <commit alt>
# <bilder>/{neu,alt}/<art>-<BEW>-{spiel,nahA,nahB,nahC}.png und {neu,alt}.txt (Zeilen BILD2182); blick.json wählt den Nahblick je
# „<art>-<BEW>“ (A quer von der Seite, B schräg längs des Griffs, C schräg auf die Finger; sonst STANDARD), alt und neu gleich.
import json, os, re, sys
from PIL import Image, ImageDraw, ImageFont

B, O, CN, CA = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NAMEN = {'dagger': 'Dolch', 'shortsword': 'Kurzschwert', 'scimitar': 'Krummsäbel', 'handaxe': 'Handbeil', 'mace': 'Streitkolben',
         'spear': 'Speer', 'longsword': 'Langschwert', 'battleaxe': 'Streitaxt', 'morningstar': 'Morgenstern', 'warhammer': 'Kriegshammer',
         'greatsword': 'Großschwert', 'greataxe': 'Großaxt', 'maul': 'Zweihandhammer', 'halberd': 'Hellebarde', 'staff': 'Stab',
         'shortbow': 'Kurzbogen', 'longbow': 'Langbogen', 'light_crossbow': 'Armbrust'}
SIEBEN = ['staff', 'spear', 'greataxe', 'halberd', 'shortbow', 'longbow', 'light_crossbow']
ZEHN = ['shortsword', 'scimitar', 'handaxe', 'mace', 'longsword', 'battleaxe', 'morningstar', 'warhammer', 'greatsword', 'maul']
STANDARD = os.environ.get('BLICK', 'A')
F = lambda n: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', n)
FB = lambda n: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', n)
ROT, GRUEN, WEISS, GRAU, GELB = (235, 40, 40), (60, 200, 90), (255, 255, 255), (170, 170, 170), (255, 210, 0)
ST = json.load(open(f'{REPO}/godot/daten/waffen/staffel.json'))['waffen']
lade = lambda p: json.load(open(p)) if os.path.exists(p) else {}
URTEIL, BLICK = lade(f'{B}/urteil.json'), lade(f'{B}/blick.json')
BEKANNT = 'bekannt: Waffen ohne Licht (fast schwarz), eigener Vorgang 2176'


def zeile(stand, art, bew):
    p = f'{B}/{stand}.txt'
    t = open(p, encoding='utf-8', errors='replace').read() if os.path.exists(p) else ''
    m = re.search(r'BILD2182 %s %s seite=(\w) px=(\d+),(\d+) tex=(\d+)x(\d+)(.*)' % (re.escape(art), bew), t)
    return m


def spiel(stand, art, bew, w, h):
    """Spielkamera: Ausschnitt 300 Punkte breit um die Haltehand, Hand rot markiert"""
    p = f'{B}/{stand}/{art}-{bew}-spiel.png'; m = zeile(stand, art, bew) or zeile('neu', art, bew)
    if not os.path.exists(p) or not m: return None
    im = Image.open(p).convert('RGB')
    k = im.width / int(m.group(4)); hx, hy = int(m.group(2)) * k, int(m.group(3)) * k
    bw = 300; bh = int(bw * h / w)
    x0 = int(min(max(hx - bw / 2, 0), im.width - bw)); y0 = int(min(max(hy - bh * 0.62, 0), im.height - bh))
    im = im.crop((x0, y0, x0 + bw, y0 + bh)).resize((w, h), Image.LANCZOS)
    s = w / bw; x, y = (hx - x0) * s, (hy - y0) * s
    ImageDraw.Draw(im).ellipse((x - 16, y - 16, x + 16, y + 16), outline=ROT, width=2)
    return im


def nah(stand, art, bew, w):
    b = BLICK.get(f'{art}-{bew}', STANDARD)
    p = f'{B}/{stand}/{art}-{bew}-nah{b}.png'
    if not os.path.exists(p): return None
    im = Image.open(p).convert('RGB')
    q = int(im.width * 0.62); x0 = (im.width - q) // 2; y0 = (im.height - q) // 2   # Hand in der Bildmitte
    im = im.crop((x0, y0, x0 + q, y0 + q)).resize((w, w), Image.LANCZOS)
    r = int(w * 0.42)
    ImageDraw.Draw(im).ellipse((w // 2 - r, w // 2 - r, w // 2 + r, w // 2 + r), outline=ROT, width=2)
    return im


def kachel(stand, art, bew, sw, nw, h):
    """Spielausschnitt links, Nahkamera rechts, darunter das Wort"""
    k = Image.new('RGB', (sw + nw + 2, h + 26), (0, 0, 0)); d = ImageDraw.Draw(k)
    s = spiel(stand, art, bew, sw, h); n = nah(stand, art, bew, nw)
    if s is None or n is None:
        d.text((6, h // 2 - 8), 'kein Bild' if stand == 'neu' else 'wie neu (keine Waffe im Kampf)', fill=WEISS, font=F(13))
    else:
        k.paste(s, (0, 0)); k.paste(n, (sw + 2, (h - nw) // 2))
    wort = URTEIL.get(f'{art}-{bew}-{stand}', '?')
    m = zeile(stand, art, bew)
    zus = ''
    if m and 'waffe_im_kampf=KEINE' in m.group(6): zus = ' · im Kampf keine Waffe in der Hand'
    d.text((4, h + 3), wort, fill=GRUEN if wort == 'passt' else (ROT if wort == 'falsch' else GELB), font=FB(17))
    d.text((80, h + 7), f'{stand} · {bew}{zus}', fill=GRAU, font=F(12))
    return k


def blatt(art):
    f = ST[art][0]; SW, NW, H = 250, 330, 330
    kw = SW + NW + 2; W = 2 * kw + 6; kopf = 64
    b = Image.new('RGB', (W, kopf + 3 * (H + 26 + 4)), (0, 0, 0)); d = ImageDraw.Draw(b)
    m = zeile('neu', art, 'Stehen')
    hand = 'linke Hand von links' if m and m.group(1) == 'l' else 'rechte Hand von rechts'
    d.text((4, 2), f'2182 {NAMEN[art]} · Form {f["datei"].split("_", 1)[1]} · Stufe {f["ab"]} · Held Mensch Mann · {hand}', fill=WEISS, font=FB(15))
    d.text((4, 22), f'links alt {CA} · rechts neu {CN} · gleiche Kamera, gleiche Pose · je Kachel Spielkamera 540x1170 (Ausschnitt) und Nahkamera auf die Haltehand (rot)', fill=GRAU, font=F(12))
    d.text((4, 40), BEKANNT + ' · Hieb: im Kampf ein Modell je Art (kampf/daten), keine Staffelform', fill=GELB, font=F(12))
    for z, bew in enumerate(['Stehen', 'Gehen', 'Hieb']):
        for s, stand in enumerate(['alt', 'neu']):
            b.paste(kachel(stand, art, bew, SW, NW, H), (s * (kw + 6), kopf + z * (H + 30)))
    p = f'{O}/2182-{art}.webp'; b.save(p, quality=int(os.environ.get('Q', '80')), method=6)
    print(p, b.size, os.path.getsize(p))


def sammel():
    SW, NW, H = 150, 200, 200; kw = SW + NW + 2; kopf = 48
    W = 4 * kw + 18; n = len(ZEHN); zeilen = (n + 1) // 2
    b = Image.new('RGB', (W, kopf + zeilen * (H + 26 + 22)), (0, 0, 0)); d = ImageDraw.Draw(b)
    d.text((4, 2), f'2182 Hieb der zehn Waffen, die schon saßen · je Waffe links alt {CA}, rechts neu {CN} · gleiche Kamera, gleiche Pose (Aufschlag)', fill=WEISS, font=FB(14))
    d.text((4, 22), BEKANNT + ' · im Kampf ein Modell je Art; ohne Modell (kampf/daten/<art>.bin fehlt) schlägt der Held mit leerer Hand', fill=GELB, font=F(12))
    for i, art in enumerate(ZEHN):
        x = (i % 2) * (2 * kw + 12); y = kopf + (i // 2) * (H + 48)
        d.text((x + 4, y), NAMEN[art], fill=WEISS, font=FB(14))
        for s, stand in enumerate(['alt', 'neu']):
            b.paste(kachel(stand, art, 'Hieb', SW, NW, H), (x + s * (kw + 4), y + 20))
    p = f'{O}/2182-hieb-zehn.webp'; b.save(p, quality=int(os.environ.get('Q', '80')), method=6)
    print(p, b.size, os.path.getsize(p))


os.makedirs(O, exist_ok=True)
for a in (sys.argv[5].split(',') if len(sys.argv) > 5 else SIEBEN): blatt(a)
if len(sys.argv) <= 5: sammel()
