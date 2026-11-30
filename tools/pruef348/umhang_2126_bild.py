#!/usr/bin/env python3
"""2126: Prüfbilder Umhang alt (wie main) gegen neu, je Volk der Fall mit dem schlechtesten Messwert an main.
Fälle: umhang_2126_faelle.json (aus dem Rasterlauf --alt von tests/umhang_1570.gd, schreibt --faelle <Ordner mit den Ausgaben>).
--befehle: je Zeile „<Name> <Argumente für tests/umhang_bild_2126.gd>“; --setzen <Ordner> <Commit>: zwei Bilder WebP, höchstens
800 px und 60 KB (2126-welt.webp: je Volk Rücken und Seite; 2126-kampf.webp: je Volk Hieb von hinten). Stelle als Ring markiert."""
import glob, json, os, re, sys

HIER = os.path.dirname(os.path.abspath(__file__))
FAELLE = os.path.join(HIER, 'umhang_2126_faelle.json')
VOELKER = ['Mensch', 'Orkblütiger', 'Zwerg', 'Hügelvolk', 'Elf']
ST = {'schlank': 'schlank', 'normal': 'normal', 'kraeftig': 'kräftig'}
Z = re.compile(r'^UMHANG1570 (\S+) (\S+) (\S) (\S+) (Welt|Kampf) (\S+): Beule (\d+) Ecken \(bis ([\d.]+) cm.*?links (\d+) rechts (\d+), durch (\d+)(?:  (.*))?$')


def lies(ordner):
    """Zeilen UMHANG1570 je (Volk, Herkunft, G, Statur, Ort, Bewegung) -> Werte"""
    aus = {}
    for f in sorted(glob.glob(os.path.join(ordner, '*.log'))):
        for z in open(f, encoding='utf-8', errors='replace'):
            m = Z.match(z.strip())
            if m:
                aus[m.group(1, 2, 3, 4, 5, 6)] = {'beule': int(m[7]), 'cm': float(m[8]), 'l': int(m[9]), 'r': int(m[10]),
                                                  'durch': int(m[11]), 'wo': m[12] or ''}
    return aus


def faelle(ordner):
    w = lies(ordner)
    aus = {'welt': [], 'kampf': []}
    for v in VOELKER:
        # Welt, Gehen: meiste Ecken von Unterarm und Hand unter dem Umhang; Seite des schlechteren Arms
        k = [(x['l'] + x['r'] + x['beule'], s) for s, x in w.items() if s[0] == v and s[4] == 'Welt' and s[5] == 'Gehen']
        if k:
            _, s = max(k)
            x = w[s]
            se = 'l' if x['l'] > x['r'] else 'r'
            aus['welt'].append({'volk': v, 'herkunft': s[1], 'g': s[2].lower(), 'statur': s[3], 'seite': se, 'stelle': 'arm_' + se,
                                'wert': 'Unterarm unter Umhang links %d, rechts %d Ecken' % (x['l'], x['r'])})
        # Kampf, Hieb: meistes Durchstechen (und Beule); Stelle in der Höhe des häufigsten Durchstechens
        k = [(x['durch'] + x['beule'], s) for s, x in w.items() if s[0] == v and s[4] == 'Kampf' and s[5] == 'Hieb']
        if k:
            _, s = max(k)
            x = w[s]
            m = re.match(r'.*? ([\d.]+): \d+', x['wo'])
            aus['kampf'].append({'volk': v, 'herkunft': s[1], 'g': s[2].lower(), 'statur': s[3], 'seite': 'r',
                                 'stelle': m.group(1) if m else '1.2', 'wert': 'Durchstechen %d Ecken' % x['durch']})
    json.dump(aus, open(FAELLE, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(json.dumps(aus, ensure_ascii=False, indent=1))


def name(f, fall):
    return '%s-%s' % (fall, f['volk'].replace('ü', 'ue'))


def befehle():
    d = json.load(open(FAELLE, encoding='utf-8'))
    for fall, liste in (('welt_ruecken', d['welt']), ('welt_seite', d['welt']), ('kampf', d['kampf'])):
        for f in liste:
            a = '--fall=%s --volk=%s --herkunft=%s --g=%s --statur=%s --stelle=%s --seite=%s' % (
                fall, f['volk'], f['herkunft'], f['g'], f['statur'], f['stelle'], f['seite'])
            if fall == 'kampf':
                a += ' --bewegung=Hieb'
            print(name(f, fall), a)


def feld(ordner, n, stand, bw, bh, je_m):
    """Ausschnitt bw x bh um die Figur (Fuß unten Mitte), je_m Bildpunkte je Meter; Ring an der Stelle"""
    from PIL import Image, ImageDraw
    png = os.path.join(ordner, '%s-%s.png' % (n, stand))
    lg = os.path.join(ordner, '%s-%s.log' % (n, stand))
    log = open(lg, encoding='utf-8', errors='replace').read() if os.path.exists(lg) else ''
    r = re.search(r'RAHMEN2126 (-?\d+) (-?\d+) ([\d.]+)', log)
    s = re.search(r'STELLE2126 (-?\d+) (-?\d+)', log)
    if not (os.path.exists(png) and r and s):
        b = Image.new('RGB', (bw, bh), (60, 0, 0))
        ImageDraw.Draw(b).text((6, 30), 'fehlt: %s %s' % (n, stand), fill=(255, 255, 255))
        return b
    im = Image.open(png).convert('RGB')
    fx, fy, m = int(r[1]), int(r[2]), float(r[3])
    f = je_m / m
    w, h = bw / f, bh / f
    x0, y0 = fx - w / 2, fy - h * 0.94
    b = im.crop((int(x0), int(y0), int(x0 + w), int(y0 + h))).resize((bw, bh), Image.LANCZOS)
    z = ImageDraw.Draw(b)
    sx, sy = (int(s[1]) - x0) * f, (int(s[2]) - y0) * f
    rr = max(9, int(0.13 * je_m))
    z.ellipse((sx - rr, sy - rr, sx + rr, sy + rr), outline=(255, 60, 40), width=2)
    return b


def schrift(g):
    from PIL import ImageFont
    for p in ('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', '/usr/share/fonts/dejavu/DejaVuSans.ttf'):
        if os.path.exists(p):
            return ImageFont.truetype(p, g)
    return ImageFont.load_default()


def text(z, xy, t, f):
    x, y = xy
    for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        z.text((x + dx, y + dy), t, font=f, fill=(0, 0, 0))
    z.text((x, y), t, font=f, fill=(255, 255, 255))


def webp(b, ziel):
    for q in range(82, 4, -4):
        b.save(ziel, 'WEBP', quality=q, method=6)
        if os.path.getsize(ziel) <= 60000:
            break
    print('BILD', ziel, b.size, os.path.getsize(ziel), 'Byte, Güte', q)


def kopf(f):
    return '%s · %s · %s · %s' % (f['volk'], f['herkunft'], f['g'].upper(), ST.get(f['statur'], f['statur']))


def setzen(ordner, commit):
    from PIL import Image, ImageDraw
    d = json.load(open(FAELLE, encoding='utf-8'))
    f9, f10 = schrift(10), schrift(11)
    # Bild 1 Welt: je Volk eine Reihe, Rücken alt | Rücken neu | Seite alt | Seite neu
    K, BW, BH = 22, 150, 155
    b = Image.new("RGB", (4 * BW, K + BH * len(d["welt"])), (20, 20, 24))
    z = ImageDraw.Draw(b)
    for i, t in enumerate(('Rücken: alt (wie main)', 'Rücken: neu (%s)' % commit, 'Seite: alt (wie main)', 'Seite: neu (%s)' % commit)):
        z.text((i * BW + 6, 5), t, font=f10, fill=(255, 255, 255))
    for r, f in enumerate(d['welt']):
        for i, (fall, stand) in enumerate((('welt_ruecken', 'alt'), ('welt_ruecken', 'neu'), ('welt_seite', 'alt'), ('welt_seite', 'neu'))):
            b.paste(feld(ordner, name(f, fall), stand, BW, BH, 72.0), (i * BW, K + r * BH))
        text(z, (4, K + r * BH + 2), kopf(f) + ' · Gehen', f9)
        text(z, (4, K + r * BH + 14), 'an main: ' + f['wert'], f9)
    for i in (1, 2, 3):
        z.line((i * BW, K, i * BW, b.size[1]), fill=(255, 255, 255) if i == 2 else (120, 120, 120))
    webp(b, os.path.join(ordner, '2126-welt.webp'))
    # Bild 2 Kampf: je Volk ein Paar alt | neu, zwei Paare je Reihe
    BW, BH = 200, 258
    n = len(d['kampf'])
    b = Image.new('RGB', (800, K + BH * ((n + 1) // 2)), (20, 20, 24))
    z = ImageDraw.Draw(b)
    z.text((6, 5), 'Kampf, Hieb von hinten: je Volk links alt (wie main), rechts neu (%s); Ring = Stelle des Messwerts an main' % commit, font=f10, fill=(255, 255, 255))
    for k, f in enumerate(d['kampf']):
        x, y = (k % 2) * 2 * BW, K + (k // 2) * BH
        for i, stand in enumerate(('alt', 'neu')):
            b.paste(feld(ordner, name(f, 'kampf'), stand, BW, BH, 118.0), (x + i * BW, y))
            text(z, (x + i * BW + 4, y + BH - 14), stand, f9)
        text(z, (x + 4, y + 2), kopf(f), f9)
        text(z, (x + 4, y + 14), 'an main: ' + f['wert'], f9)
        z.line((x + BW, y, x + BW, y + BH), fill=(120, 120, 120))
    z.line((2 * BW, K, 2 * BW, b.size[1]), fill=(255, 255, 255))
    webp(b, os.path.join(ordner, '2126-kampf.webp'))


def zahlen(o_alt, o_neu):
    """je Volk und je Bewegung: Fälle, Beule, Unterarm, Durchstechen alt (wie main) gegen neu; nur Fälle, die beide Läufe haben"""
    import math
    a, n = lies(o_alt), lies(o_neu)
    for titel, idx in (('Volk', 0), ('Bewegung', 5)):
        gr = {}
        for s in a:
            if s not in n:
                continue
            x, y = a[s], n[s]
            g = gr.setdefault(s[idx], dict(n=0, ba=0, bn=0, aa=0, an=0, ea=0, en=0, ue=0, da=0, dn=0))
            g['n'] += 1; g['ba'] += x['beule'] > 0; g['bn'] += y['beule'] > 0
            g['aa'] += (x['l'] + x['r']) > 0; g['an'] += (y['l'] + y['r']) > 0
            g['ea'] += x['l'] + x['r']; g['en'] += y['l'] + y['r']
            g['ue'] += y['durch'] > x['durch'] + max(2, math.ceil(x['durch'] * 0.02)); g['da'] += x['durch']; g['dn'] += y['durch']
        for k, g in gr.items():
            print('%s %s: %d Fälle; Beule alt %d neu %d; Unterarm Fälle alt %d neu %d, Ecken alt %d neu %d; Durchstechen über main %d, Ecken alt %d neu %d'
                  % (titel, k, g['n'], g['ba'], g['bn'], g['aa'], g['an'], g['ea'], g['en'], g['ue'], g['da'], g['dn']))


if __name__ == '__main__':
    if sys.argv[1:2] == ['--zahlen']:
        zahlen(sys.argv[2], sys.argv[3])
        sys.exit(0)
    if sys.argv[1:2] == ['--faelle']:
        faelle(sys.argv[2])
    elif sys.argv[1:2] == ['--befehle']:
        befehle()
    elif sys.argv[1:2] == ['--setzen']:
        setzen(sys.argv[2], sys.argv[3])
    else:
        sys.exit(__doc__)
