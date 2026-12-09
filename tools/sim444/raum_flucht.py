#!/usr/bin/env python3
"""Rechnung zur Regelseite docs/entwurf/raum-flucht.md (PROJEKTPLAN 2.3, Reihe (e) Schritt 1).

Nur Rechnung, kein Spielcode. Zahlen aus tools/sim444/werte.json; Formen und Prüfungen wie godot/regeln/ebene.gd
(kapsel_bei, im_rand, frei_fuer, stellung_frei mit 4 Zwischenstufen, schritt mit AUSWEICH_GRAD, flucht). Hindernisse: keine
(Liste heute leer). Aufruf: python3 tools/sim444/raum_flucht.py
"""
import json
import math
import os

WJ = json.load(open(os.path.join(os.path.dirname(__file__), 'werte.json')))
W = WJ['arena']
S = W['start_je_platz']
K = W['kapsel_je_art']
BX, BY = W['rand_m'][0] / 2, W['rand_m'][1] / 2
SCHRITT = W['schritt_m']
SCHRAEG = 35.0                       # godot/regeln/arena.gd 417 SCHRAEG_GRAD
AUSWEICH = [0, 20, -20, 40, -40, 60, -60, 80, -80]   # godot/regeln/ebene.gd AUSWEICH_GRAD
G = 0.001


def v(a, b):
    return (a[0] + b[0], a[1] + b[1])


def m(a, s):
    return (a[0] * s, a[1] * s)


def kapsel(k, p, b):
    u = (math.cos(b), math.sin(b))
    c = v(p, m(u, k['vorn'] - k['r']))
    if k['achse'] == 'laengs':
        return (c, v(c, m(u, -k['laenge'])), k['r'])
    if k['achse'] == 'quer':
        o = (-u[1], u[0])
        return (v(c, m(o, k['laenge'] / 2)), v(c, m(o, -k['laenge'] / 2)), k['r'])
    return (c, c, k['r'])


def punkt_strecke(q, a, b):
    d = (b[0] - a[0], b[1] - a[1])
    L = d[0] ** 2 + d[1] ** 2
    t = 0 if L < 1e-12 else max(0, min(1, ((q[0] - a[0]) * d[0] + (q[1] - a[1]) * d[1]) / L))
    return math.dist(q, (a[0] + t * d[0], a[1] + t * d[1]))


def strecke_strecke(a, b, c, d):
    return min(punkt_strecke(a, c, d), punkt_strecke(b, c, d), punkt_strecke(c, a, b), punkt_strecke(d, a, b))


def abstand(k1, k2):
    return strecke_strecke(k1[0], k1[1], k2[0], k2[1]) - k1[2] - k2[2]


def im_rand(k):
    return all(abs(q[0]) <= BX - k[2] + G and abs(q[1]) <= BY - k[2] + G for q in (k[0], k[1]))


class F:
    def __init__(s, name, key, p, b):
        s.name, s.k, s.p, s.b = name, K[key], p, b


def frei(f, k, alle):
    return all(abstand(k, kapsel(x.k, x.p, x.b)) >= -G for x in alle if x is not f)


def stellung_frei(f, p, b, alle, flucht=False):
    for i in range(1, 5):
        t = i / 4
        q = (f.p[0] + (p[0] - f.p[0]) * t, f.p[1] + (p[1] - f.p[1]) * t)
        k = kapsel(f.k, q, f.b + (b - f.b) * t)
        if not frei(f, k, alle) or (not flucht and not im_rand(k)):
            return False
    return True


def zurueck(f, alle, winkel):
    """Schritte rückwärts mit Blick +x (zum Gegner), je Schritt der erste freie Winkel aus [winkel]; bis nichts mehr frei ist."""
    p0 = f.p
    n = 0
    while True:
        for g in winkel:
            a = math.radians(180 + g)
            q = v(f.p, (SCHRITT * math.cos(a), SCHRITT * math.sin(a)))
            if stellung_frei(f, q, 0.0, alle):
                f.p = q
                n += 1
                break
        else:
            break
    weg = math.dist(p0, f.p)
    f.p = p0
    return n, weg


def flucht(f, alle):
    """Schritte bis fort: nächster Randpunkt, Blick in Wegrichtung, Ausweichen um Verbündete (ebene.gd flucht, schritt)."""
    p0, b0 = f.p, f.b
    ziele = [(-BX - f.k['r'], f.p[1]), (BX + f.k['r'], f.p[1]), (f.p[0], -BY - f.k['r']), (f.p[0], BY + f.k['r'])]
    z = min(ziele, key=lambda q: math.dist(q, f.p))
    f.b = math.atan2(z[1] - f.p[1], z[0] - f.p[0])
    n = 0
    while im_rand(kapsel(f.k, f.p, f.b)) and n < 50:
        d = (z[0] - f.p[0], z[1] - f.p[1])
        L = math.hypot(*d)
        for g in AUSWEICH:
            a = math.atan2(d[1], d[0]) + math.radians(g)
            q = v(f.p, (min(SCHRITT, L) * math.cos(a), min(SCHRITT, L) * math.sin(a)))
            if math.dist(q, z) >= L - G:
                continue
            b = math.atan2(z[1] - q[1], z[0] - q[0])
            if stellung_frei(f, q, b, alle, True):
                f.p, f.b = q, b
                n += 1
                break
        else:
            n = -1
            break
    f.p, f.b = p0, b0
    return n


def pt(key):
    return tuple(S[key])


HELD = {'Kämpfer (Langschwert)': 'held:FIGHTER:longsword', 'Jägerkind (Kurzbogen)': 'held:ROGUE:shortbow'}
AUFSTELLUNG = {
    'A Held allein': [('Held', None, 'PARTY:vorn:allein')],
    'B Söldner hinten (Heiler)': [('Held', None, 'PARTY:vorn:allein'), ('Söldner', 'soeldner:CLERIC:quarterstaff', 'PARTY:hinten:allein')],
    'C Söldner vorn (Kämpfer)': [('Held', None, 'PARTY:vorn:0'), ('Söldner', 'soeldner:FIGHTER:longsword', 'PARTY:vorn:1')],
}

print('Arena %g x %g m, Rand x ±%g, y ±%g; Schritt %g m' % (W['rand_m'][0], W['rand_m'][1], BX, BY, SCHRITT))
print('Weg je Zug ohne Kerben (Schritte):', W['weg_ohne_kerben_schritte'], '| frei mit Kerben:', W['weg_je_zug_schritte'],
      '+', W['kerbe_weg_schritte'], 'je Kerbe außer einer')
print()
print('1) Platz hinter der Gruppe (Startpunkte start_je_platz; Gegner stehen davor, beeinflussen den Platz nicht)')
for hn, hk in HELD.items():
    for an, liste in AUFSTELLUNG.items():
        alle = [F(n, k or hk, pt(p), 0.0) for n, k, p in liste]
        for f in alle:
            ng, wg = zurueck(f, alle, [0.0])
            ns, ws = zurueck(f, alle, [0.0, SCHRAEG, -SCHRAEG])
            na, wa = zurueck(f, alle, AUSWEICH)
            rand = f.p[0] + BX
            nf = flucht(f, alle)
            print('  %-22s %-26s %-8s Punkt (%5.2f, %5.2f): bis Rand hinten %4.2f m | rückwärts gerade %d Schritte (%4.2f m) | '
                  'gerade oder schräg %d Schritte (%4.2f m) | bis ±80° %d Schritte (%4.2f m) | Flucht bis fort %d Schritte (%4.2f m)'
                  % (hn, an, f.name, f.p[0], f.p[1], rand, ng, wg, ns, ws, na, wa, nf, nf * SCHRITT))
print()
print('2) Gegner je Eröffnung: vordere Reihe x (Lücke der Punkte zum Held allein bei x = %g)' % S['PARTY:vorn:allein'][0])
hx = S['PARTY:vorn:allein'][0]
for er, vor in [('normal', 0.0), ('Überfall (AMBUSHED, Merkmal Überfall)', S['ueberfall_vor_m']), ('wir überraschen (HERO_FIRST)', 0.0)]:
    xs = [S[k][0] - vor for k in ('FOES:vorn:0', 'FOES:vorn:1', 'FOES:vorn:allein')]
    print('  %-38s vorn x %s -> Punktabstand %4.2f–%4.2f m' % (er, ', '.join('%4.2f' % x for x in xs), min(xs) - hx, max(xs) - hx))
print('  Überfall hinten seitlich: FOES:seitlich %s / %s' % (S['FOES:seitlich:0'], S['FOES:seitlich:1']))
print()
print('3) Weg je Zug in m (arena.gd weg_schritte: ohne Kerben weg_ohne_kerben_schritte; mit Kerben frei + kerbe_weg_schritte je Kerbe außer einer)')
for t in ('schnell', 'normal', 'langsam'):
    o = W['weg_ohne_kerben_schritte'][t]
    g2 = W['weg_je_zug_schritte'][t] + W['kerbe_weg_schritte'] * (WJ['kerbe']['gegner'] - 1)
    h3 = W['weg_je_zug_schritte'][t] + W['kerbe_weg_schritte'] * (WJ['kerbe']['held'] - 1)
    print('  %-8s ohne Kerben %d Schritte = %4.2f m | Gegner 2 Kerben %d = %4.2f m | Held 3 Kerben %d = %4.2f m'
          % (t, o, o * SCHRITT, g2, g2 * SCHRITT, h3, h3 * SCHRITT))
