#!/usr/bin/env python3
# Raum und Flucht Schritt 3 (PROJEKTPLAN 2.3 Muss-Punkt (5); Chef 07.12., 15:0x Punkt (c): „Kampfort mit natürlichem Rand als Vieleck
# (Teichufer, Fels, Hecke), Lücken als Ausgänge, innerhalb 14 × 10 m“): leitet Rand, Ausgänge und Hindernisse je Kampfort aus der
# gebauten Kulisse ab und schreibt godot/regeln/kampforte.json.
# Eingabe: die Rohbilder von godot/tests/kampfort_vermessen.gd (Draufsicht, 40 Bildpunkte je Meter, Rot = Kulisse zwischen 0,3 und
# 1,6 m Höhe, Grün = Oberkante, Blau = Wasser).
# Aufruf im Hauptordner (nach bau_am_rechner.py):
#   ~/godot/godot --headless --path godot -s res://tests/kampfort_vermessen.gd -- --nach=<Ordner>
#   python3 tools/sim444/kampfort_daten.py <Ordner>
# Verfahren: (1) Was im Rechteck rand_m steht und den Rand des Rechtecks nicht berührt, ist ein Hindernis im Feld (Kreis, wenn
# rundlich, sonst Vieleck). (2) Der Rand ist die freie Fläche um die Mitte, von der Mitte aus gesehen (ein Strahl je halbes Grad bis
# zur Kulisse, zum Wasser oder zum Rechteck), vereinfacht. (3) Ein Stück des Rands auf dem Rechteck ist Ausgang, wenn dahinter
# AUSGANG_M weit freier Boden liegt (bis an den Rand der Messung); alles andere ist Wand. (4) Von Hand (tools/sim444/kampfort_hand.json,
# mit Grund): Ausgänge, die die Messung nicht sehen kann (Höhle: der Weg, den die Gruppe kam; der Mund in der Rückwand).
import json, math, os, sys
import numpy as np
from PIL import Image

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PPM = 40.0; BX = 10.0; BY = 8.0          # wie kampfort_vermessen.gd
AUSGANG_M = 2.9     # so weit freier Boden hinter dem Rechteck macht ein Randstück zum Ausgang
KLEIN_M2 = 0.06     # kleiner: Kleinteil (Stein, Büschel), kein Hindernis
LUFT_M = 0.08       # so weit bleibt der Rand vor der Kulisse
GENAU_M = 0.12      # Vereinfachung des Rands (Douglas-Peucker)
FEUER, REQUISITE = 4, 5     # Stoffzahl der Requisiten des Höhlenlichts im Rohbild (Blau 120, 150)
RUND = 0.75         # Fläche / Umkreisfläche ab hier: Kreis
ORTE = ['wald:lichtung', 'wald:waldrand', 'wald:teich', 'wald:baum', 'wald:felsen', 'wald:steinkreis',
        'hoehle:eingang', 'hoehle:gang', 'hoehle:halle', 'hoehle:teich', 'hoehle:lager']


def zu_m(px, py): return (px + 0.5) / PPM - BX, (py + 0.5) / PPM - BY
def zu_px(x, y): return int((x + BX) * PPM), int((y + BY) * PPM)


def teile(maske):
    """zusammenhängende Teile (8er-Nachbarschaft): Liste von Listen (y, x)"""
    h, w = maske.shape
    marke = np.zeros((h, w), bool)
    aus = []
    for y0, x0 in zip(*np.nonzero(maske)):
        if marke[y0, x0]: continue
        stapel = [(y0, x0)]; marke[y0, x0] = True; teil = []
        while stapel:
            y, x = stapel.pop(); teil.append((y, x))
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    yy, xx = y + dy, x + dx
                    if 0 <= yy < h and 0 <= xx < w and maske[yy, xx] and not marke[yy, xx]:
                        marke[yy, xx] = True; stapel.append((yy, xx))
        aus.append(teil)
    return aus


def huelle(pts):
    pts = sorted(set(pts))
    if len(pts) < 3: return pts
    def kreuz(o, a, b): return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    unten, oben = [], []
    for p in pts:
        while len(unten) >= 2 and kreuz(unten[-2], unten[-1], p) <= 0: unten.pop()
        unten.append(p)
    for p in reversed(pts):
        while len(oben) >= 2 and kreuz(oben[-2], oben[-1], p) <= 0: oben.pop()
        oben.append(p)
    return unten[:-1] + oben[:-1]


def einfach(pts, tol):
    """Douglas-Peucker auf einer offenen Punktfolge"""
    if len(pts) < 3: return list(pts)
    (ax, ay), (bx, by) = pts[0], pts[-1]
    l = math.hypot(bx - ax, by - ay)
    best, bi = -1.0, 0
    for i in range(1, len(pts) - 1):
        px, py = pts[i]
        d = abs((bx - ax) * (ay - py) - (ax - px) * (by - ay)) / l if l > 1e-9 else math.hypot(px - ax, py - ay)
        if d > best: best, bi = d, i
    if best <= tol: return [pts[0], pts[-1]]
    return einfach(pts[:bi + 1], tol)[:-1] + einfach(pts[bi:], tol)


def huelle_einfach(h, tol):
    """geschlossene Hülle vereinfachen, nie kleiner (nur fast gerade Ecken fallen)"""
    aus = list(h); weiter = True
    while weiter and len(aus) > 4:
        weiter = False
        for i in range(len(aus)):
            a, b, c = aus[i - 1], aus[i], aus[(i + 1) % len(aus)]
            l = math.hypot(c[0] - a[0], c[1] - a[1])
            d = abs((c[0] - a[0]) * (a[1] - b[1]) - (a[0] - b[0]) * (c[1] - a[1])) / max(l, 1e-9)
            if d < tol:
                aus.pop(i); weiter = True; break
    return aus


VERSTECK_AB = [0.0]     # aus kampforte.json regeln.versteck_ab_m


def ort(kennung, ordner, rm, hand):
    bild = np.array(Image.open(os.path.join(ordner, kennung.replace(':', '-') + '-roh.png')).convert('RGB'))
    steht = bild[:, :, 0] > 100; hoch = bild[:, :, 1] / 255.0 * 4.0; wasser = (bild[:, :, 2] > 150) & ~steht; stoff = bild[:, :, 2] // 30
    h, w = steht.shape
    bx, by = rm[0] / 2.0, rm[1] / 2.0
    zu = steht | wasser
    hindernisse = []
    weg = np.zeros_like(zu)
    alle = teile(zu)
    # Höhlenlicht (28.12.): der Steinkranz eines Feuers ist ein Hindernis, ebenso Stein, Kiste oder Pfosten samt der angelehnten Fackel
    # (je Ort höchstens ein Feuer und eine solche Gruppe im Feld)
    gruppen = []
    for art in (FEUER, REQUISITE):
        g = [t for t in alle if steht[t[0][0], t[0][1]] and np.bincount([int(stoff[y, x]) for y, x in t], minlength=6).argmax() == art]
        alle = [t for t in alle if t not in g]
        if g: gruppen.append(sum(g, []))
    alle += gruppen
    for teil in alle:
        ms = [zu_m(x, y) for y, x in teil]
        drin = all(abs(x) < bx - 0.05 and abs(y) < by - 0.05 for x, y in ms)
        if not drin and not any(teil is g for g in gruppen): continue     # Requisite am Rand bleibt Hindernis, nie Wand
        for y, x in teil: weg[y, x] = True
        ist_wasser = sum(1 for y, x in teil if wasser[y, x]) > len(teil) / 2
        top = 0.0 if ist_wasser else max(float(hoch[y, x]) for y, x in teil)
        hu = [(float(x), float(y)) for x, y in huelle(ms)]
        cx = (min(p[0] for p in hu) + max(p[0] for p in hu)) / 2.0; cy = (min(p[1] for p in hu) + max(p[1] for p in hu)) / 2.0
        r = max(math.hypot(p[0] - cx, p[1] - cy) for p in hu) + 0.5 / PPM
        hf = abs(sum(hu[i][0] * hu[(i + 1) % len(hu)][1] - hu[(i + 1) % len(hu)][0] * hu[i][1] for i in range(len(hu)))) / 2.0
        if hf < KLEIN_M2: continue
        zahl = np.bincount([int(stoff[y, x]) for y, x in teil if steht[y, x]] or [0], minlength=6)
        eintrag = {'name': 'wasser' if ist_wasser else ['ding', 'busch', 'stamm', 'fels', 'feuer', 'ding'][int(np.argmax(zahl[:6]))]}
        flach = ist_wasser or eintrag['name'] == 'feuer'     # Feuer (Höhlenlicht, 28.12.): sperrt den Weg, nicht den Schuss
        if hf / (math.pi * r * r) >= RUND:
            eintrag.update(p=[round(cx, 2), round(cy, 2)], r=round(r, 2))
        else:
            eintrag['vieleck'] = [[round(x, 2), round(y, 2)] for x, y in huelle_einfach(hu, 0.05)]
        # sperrt Weg: immer. Sperrt Schuss und gibt Deckung nach der Höhe (ebene.gd bahn, sichtflaeche); Wasser nie
        # Chef 13.12., 16:01 und 16:07: ein halbhoher Fels sperrt den Weg am Boden und gibt Deckung (dahinter stellen, mit dem Bogen
        # darüber schießen), zum Verstecken oder Anschleichen reicht er nicht. versteck: erst ab regeln.versteck_ab_m Höhe.
        # Ob ein Schuss darüber geht, rechnet die Ebene aus hoehe (ebene.gd bahn, werte.json schuss_ueber_m). In Schritt 3 wirkt nur weg.
        hoehe_m = round(min(top, 4.0), 2)
        eintrag.update(weg=True, schuss=not flach, deckung=not flach, versteck=not flach and hoehe_m >= VERSTECK_AB[0], hoehe=hoehe_m)
        hindernisse.append(eintrag)
    rest = zu & ~weg
    # Rand: Strahlen aus der Mitte
    def frei(x, y):
        px, py = zu_px(x, y)
        return 0 <= px < w and 0 <= py < h and not rest[py, px]
    strahl = []
    N = 720
    for i in range(N):
        wkl = 2 * math.pi * i / N
        dx, dy = math.cos(wkl), math.sin(wkl)
        tmax = min(bx / abs(dx) if abs(dx) > 1e-9 else 1e9, by / abs(dy) if abs(dy) > 1e-9 else 1e9)
        t = 0.0; schritt = 0.5 / PPM; art = 'rechteck'
        while t < tmax:
            if not frei(dx * (t + LUFT_M), dy * (t + LUFT_M)):
                art = 'kulisse'; break
            t += schritt
        t = min(t, tmax)
        if art == 'rechteck':
            # Ausgang, wenn dahinter AUSGANG_M weit frei ist (senkrecht zur Rechteckseite)
            x, y = dx * tmax, dy * tmax
            nx, ny = ((1.0 if x > 0 else -1.0), 0.0) if abs(abs(x) - bx) < 1e-6 else (0.0, (1.0 if y > 0 else -1.0))
            offen = all(frei(x + nx * s, y + ny * s) for s in np.arange(0.05, AUSGANG_M, 0.5 / PPM))
            seite = 'x+' if nx > 0 else 'x-' if nx < 0 else 'y+' if ny > 0 else 'y-'
            art = ('ausgang:' if offen or seite in hand.get('ausgang_seite', []) else 'wand:') + seite
        strahl.append((dx * t, dy * t, art))
    # von Hand: der Mund in der Rückwand (quer zur Bildmitte [cx] m, wie MUND in kampfort_hoehle.py): wo die Blickrichtung der Kamera
    # (0,866, −0,5), um cx nach rechts (0,5, 0,866) versetzt, den Rand trifft, ist auf halbe_breite ein Ausgang
    for cx, halb in hand.get('ausgang_mund', []):
        best, bi = 1e9, -1
        for i, (x, y, art) in enumerate(strahl):
            # Abstand des Randpunkts von der Geraden, nur vor der Mitte (hinter den Gegnern)
            rx, ry = x - cx * 0.5, y - cx * 0.866
            vor = rx * 0.866 - ry * 0.5
            quer = abs(rx * 0.5 + ry * 0.866)
            if vor > 0 and quer < best: best, bi = quer, i
        mx, my = strahl[bi][0], strahl[bi][1]
        for i, (x, y, art) in enumerate(strahl):
            if math.hypot(x - mx, y - my) <= halb: strahl[i] = (x, y, 'ausgang:mund')
    # Läufe gleicher Art, je Lauf vereinfacht; Ecken des Rechtecks bleiben (Wechsel der Seite)
    start = next((i for i in range(N) if strahl[i][2] != strahl[i - 1][2]), 0)
    folge = strahl[start:] + strahl[:start]
    laeufe = []
    for s in folge:
        if laeufe and laeufe[-1][0] == s[2]: laeufe[-1][1].append((s[0], s[1]))
        else: laeufe.append([s[2], [(s[0], s[1])]])
    # kurze Läufe (unter 0,6 m, zu schmal für jede Figur) werden Wand
    for l in laeufe:
        p = l[1]
        if l[0].startswith('ausgang') and math.hypot(p[-1][0] - p[0][0], p[-1][1] - p[0][1]) < 0.6: l[0] = 'wand:' + l[0].split(':')[1]
    rand, ausgang = [], []
    for li, (art, pts) in enumerate(laeufe):
        nxt = laeufe[(li + 1) % len(laeufe)][1][0]
        if art == 'ausgang:mund':
            kette = einfach(pts, GENAU_M)
        elif art.startswith('ausgang') or art.startswith('wand'):
            kette = [pts[0], pts[-1]] if len(pts) > 1 else [pts[0]]     # auf einer Rechteckseite: gerade
        else:
            kette = einfach(pts, GENAU_M)
        for k, q in enumerate(kette):
            rand.append([round(q[0], 2), round(q[1], 2)])
            letzter = k == len(kette) - 1
            # die Kante von dieser Ecke zur nächsten ist Ausgang, wenn sie ganz in einem Ausgangs-Lauf liegt
            ausgang.append(art.startswith('ausgang') and not letzter)
        # Kante vom Ende dieses Laufs zum Anfang des nächsten: nie Ausgang
    # doppelte Ecken streichen
    r2, a2 = [], []
    for q, a in zip(rand, ausgang):
        if r2 and math.hypot(q[0] - r2[-1][0], q[1] - r2[-1][1]) < 0.03:
            a2[-1] = a
            continue
        r2.append(q); a2.append(a)
    if len(r2) > 1 and math.hypot(r2[0][0] - r2[-1][0], r2[0][1] - r2[-1][1]) < 0.03:
        r2.pop(); a2.pop()
    return {'rand': r2, 'ausgaenge': [i for i, a in enumerate(a2) if a], 'hindernisse': hindernisse}


def main():
    ordner = sys.argv[1]
    rm = json.load(open(os.path.join(REPO, 'tools/sim444/werte.json'), encoding='utf-8'))['arena']['rand_m']
    ziel = os.path.join(REPO, 'godot/regeln/kampforte.json')
    alt = json.load(open(ziel, encoding='utf-8'))
    VERSTECK_AB[0] = float(alt['regeln']['versteck_ab_m'])
    hand = json.load(open(os.path.join(REPO, 'tools/sim444/kampfort_hand.json'), encoding='utf-8'))
    orte = {}
    for k in ORTE:
        orte[k] = ort(k, ordner, rm, hand.get(k, {}))
        o = orte[k]
        print('%-16s Rand %2d Ecken, %d Ausgänge, Hindernisse: %s' % (k, len(o['rand']), len(o['ausgaenge']),
              ', '.join('%s %s' % (x['name'], x.get('p', 'Vieleck')) for x in o['hindernisse']) or 'keine'))
    alt['orte'] = orte
    with open(ziel, 'w', encoding='utf-8') as f:
        # "regeln" (Schalter und Zahlen von Hand) bleibt, wie es in der Datei steht
        f.write('{\n "_": %s,\n "regeln": %s,\n "orte": {\n' % (json.dumps(alt['_'], ensure_ascii=False), json.dumps(alt['regeln'], ensure_ascii=False)))
        for i, k in enumerate(ORTE):
            o = orte[k]
            f.write('  %s: {\n   "rand": %s,\n   "ausgaenge": %s,\n   "hindernisse": [%s]\n  }%s\n' % (
                json.dumps(k), json.dumps(o['rand']), json.dumps(o['ausgaenge']),
                ''.join('\n    ' + json.dumps(x, ensure_ascii=False) + (',' if j < len(o['hindernisse']) - 1 else '\n   ')
                        for j, x in enumerate(o['hindernisse'])), ',' if i < len(ORTE) - 1 else ''))
        f.write(' }\n}\n')


if __name__ == '__main__':
    main()
