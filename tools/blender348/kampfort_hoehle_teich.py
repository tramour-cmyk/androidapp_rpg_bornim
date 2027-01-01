"""K1-132: Kampfort 'hoehle:teich' (Hoehlenteich) in der Machart von Graks Halle und des Gangs.

Aufruf ueber kampfort_hoehle.py (SPOT=teich). Die Bausteine kommen aus kampfort_hoehle_halle.py und kampfort_hoehle_gang.py, hier
stehen nur die Masse des Teichs. Raum: a = zu den Gegnern, b = quer nach rechts, Ursprung = Mitte des Kampfs.
Bleibt wie vorher: das Wasser links hinter den Gegnern, die Leuchtpilze, der Fels vorn rechts, der offene Rueckweg. Neu: Ufer mit nasser
Kante und Steinen im Wasser, Kristalle, Felsboden mit Platten, ausgeformte Waende rundum ohne Loch, Felsen als Deckung (gemessen von
tests/kampfort_vermessen.gd). Das Wasser ist ein Faecher um eine Mitte (Stoff teichwasser): kampf/kampfwasser.gd nimmt die Tiefe daraus.
"""
import json
import math
import os
import random

import bmesh
import bpy
from mathutils import Matrix, Vector

import kampfort_hoehle_gang as _g
import kampfort_hoehle_halle as _h
import kampfort_hoehle_lager as _lg

ss, fbm, ridged_fbm, mixc, fight = _lg.ss, _lg.fbm, _lg.ridged_fbm, _lg.mixc, _lg.fight

LAENGE, BREITE = 9.9, 9.5       # Wandellipse um die Kampfmitte (hinten, quer)
AUSSEN = 17.5                   # dunkle Hoehle hinter den Felsbaenken, damit keine Ansicht ins Leere sieht
HOCH = 10.0

TEICH = (4.7, -6.95, 4.35, 2.55)        # Mitte a, b, Halbachsen a, b
SPIEGEL = -0.15                         # Hoehe des Wassers unter dem Kampfboden
WASSER_WEIT = 1.07                      # so weit reicht die Flaeche unter das Ufer (der flache Rand mit dem Schaum bleibt zu sehen)

# Felsen im Feld: Name, a, b, rx, ry, Hoehe, Keim, Drehung, Art
FELSEN = [
    ("halb_vorn", -2.28, 2.82, 0.63, 0.52, 1.08, 4102, 1.12, "boulder"),
    ("hoch_links", -1.75, -3.55, 0.62, 0.52, 2.00, 5102, 0.40, "monolith"),
    ("halb_rechts", 1.05, 2.80, 0.62, 0.50, 1.06, 4107, -0.40, "boulder"),
]
NASS = [(1.6, -3.9, 1.5, 0.8), (-3.6, -2.7, 1.1, 0.7), (4.6, 2.6, 1.0, 0.8), (-0.6, 2.9, 1.0, 0.6)]
START = ((-3.2, 0.35), (-3.2, -0.9), (-3.2, 0.9), (3.1, 0.0), (3.1, 1.2), (3.65, -1.65), (-4.5, -0.1), (-4.5, 1.3), (-5.1, 0.35), (4.9, -1.2),
         (4.9, 1.2), (5.3, 2.4))

# Leuchtpilze mit Kristallen: a, b, Hoehe der groessten Spitze, Zahl Kristalle, Zahl Pilze, tuerkis, Keim
LEUCHTEN = [(4.35, -8.95, 1.55, 7, 5, True, 11), (7.85, -6.10, 1.05, 5, 6, False, 12), (1.05, -4.55, 0.42, 3, 9, True, 13), (8.35, 1.55, 0.75, 4, 7, True, 14)]
STEINE_IM_WASSER = [(2.55, -6.15, 0.55, 0.42), (3.45, -6.95, 0.36, 0.30), (6.55, -5.75, 0.62, 0.50), (5.75, -8.25, 0.70, 0.55), (4.60, -5.55, 0.30, 0.22)]

BANK_LINKS = [(0.25, -9.6), (0.05, -8.0), (-0.45, -6.75), (-1.5, -6.0), (-3.2, -5.6), (-5.0, -4.85), (-6.2, -3.6), (-6.9, -2.45), (-8.2, -2.1), (-9.6, -2.2), (-11.5, -2.8)]
BANK_RECHTS = [(8.0, 5.0), (6.4, 5.65), (4.3, 5.95), (2.0, 6.0), (-0.6, 5.9), (-2.8, 5.65), (-4.6, 5.1), (-5.9, 4.0), (-6.7, 2.75), (-7.5, 2.1), (-9.6, 2.1), (-11.5, 2.7)]


def ufer(a, b):
    """Abstand von der Teichmitte, 1 an der Wasserlinie; unregelmaessig gewachsen"""
    x, y = (a - TEICH[0]) / TEICH[2], (b - TEICH[1]) / TEICH[3]
    return math.hypot(x, y) / _ufer_r(math.atan2(y, x))


def _ufer_r(t):
    return 1.0 + 0.055 * math.sin(3.0 * t + 1.1) + 0.045 * math.sin(5.0 * t + 0.4) + 0.14 * (fbm(math.cos(t) * 1.9 + 4.0, math.sin(t) * 1.9, 611, 3) - 0.5)


def _weit(g):
    """1 wo die Wand nach aussen ins Dunkel zuruecktritt (Blickseite der Kamera)"""
    return max(ss(-97.0, -124.0, g), ss(34.0, 62.0, g))


def shell_r(ang):
    eng = LAENGE * BREITE / math.hypot(BREITE * math.cos(ang), LAENGE * math.sin(ang))
    eng += 0.7 * (fbm(math.cos(ang) * 2.3 + 5.0, math.sin(ang) * 2.3, 613, 2) - 0.5)
    weit = AUSSEN + 0.7 * (fbm(math.cos(ang) * 2.4 + 2.7, math.sin(ang) * 2.4, 614, 2) - 0.5)
    w = _weit(math.degrees(ang))
    return eng * (1.0 - w) + weit * w


def wall_dist(a, b):
    return shell_r(math.atan2(b, a)) - math.hypot(a, b)


def wand_punkt(ang, u):
    weit = _weit(math.degrees(ang))
    z = (HOCH + 2.4 * weit) * (1.0 - (1.0 - u) ** 1.5)
    zw = z + 0.5 * (fbm(math.cos(ang) * 3.4, math.sin(ang) * 3.4, 644, 3) - 0.5)
    grob = 1.0 + 1.8 * weit      # die ferne Wand braucht grobe Massen, sonst wirkt sie gemauert
    schicht = (0.26 * math.sin(zw * 1.35 + 0.8) + 0.13 * math.sin(zw * 3.1 + 0.6)) * (1.0 + 0.8 * weit)
    zacken = (ridged_fbm(math.cos(ang) * 5.0 + 3.1, z * 0.40 + math.sin(ang) * 2.6, 615, 3) - 0.44) * 0.80 * grob
    fein = (fbm(ang * 9.0, z * 0.9, 619, 2) - 0.5) * 0.16
    fuss = (1.0 - ss(0.0, 0.16, u)) ** 1.5 * (0.35 + 0.45 * fbm(math.cos(ang) * 5.0, math.sin(ang) * 5.0, 677, 3))
    decke = ss(0.55, 1.0, u) ** 1.25
    r = shell_r(ang) - (schicht + zacken + fein + fuss) * (1.0 - decke)
    p = fight(r * math.cos(ang), r * math.sin(ang), z if u > 0.02 else -0.95)      # Fuss unter dem Teichgrund
    return p.lerp(fight(-2.2, 0.0, HOCH + 3.4), decke * 0.95)


def _flach(a, b):
    return ss(0.0, 1.0, max((abs(a) - 6.6) / 1.6, (abs(b) - 4.3) / 1.3))


def boden_z(a, b):
    st, rand, _ = _h.steine_ab(a, b)
    unter = 0.0
    for _n, fa, fb, rx, ry, *_r in FELSEN:
        rr = max(rx, ry) + 0.35
        unter = max(unter, 1.0 - ss(rr * 0.7, rr * 1.15, math.hypot(a - fa, b - fb)))
    ruhe = 1.0
    for sa, sb in START[:6]:
        ruhe = min(ruhe, 1.0 - 0.55 * (1.0 - ss(0.30, 0.80, math.hypot(a - sa, b - sb))))
    z = (0.007 * (fbm(a * 0.8, b * 0.8, 621, 3) - 0.5) - 0.013 * (1.0 - ss(0.03, 0.14, rand)) + 0.008 * (st - 0.45)) * ruhe * (1.0 - 0.75 * unter)
    z = max(-0.022, min(-0.002, z - 0.008 * (1.0 - unter)))
    f = _flach(a, b)
    t = ufer(a, b)
    am_ufer = 1.0 - ss(1.15, 1.7, t)
    z += f * (1.0 - 0.8 * am_ufer) * (0.24 * (fbm(a * 0.4, b * 0.4, 622, 3) - 0.44) + 0.10 * (fbm(a * 1.1, b * 1.1, 623, 3) - 0.5) + 0.03 * (st - 0.4))
    return z - 0.62 * (1.0 - ss(0.86, 1.13, t))      # steiles Ufer hinab zum Grund


def ufer_nass(fn, stark=0.62):
    """Nasser, dunkler Saum an der Wasserlinie, darueber ein heller Kalkrand"""
    def col(p, n):
        c = fn(p, n)
        t = ufer(p.x, -p.y)
        if t > 1.5 or p.z > 0.9:
            return c
        k = 1.0 - stark * (1.0 - ss(1.06, 1.24, t + 0.10 * (fbm(p.x * 2.1, p.y * 2.1, 631, 2) - 0.5)))
        kalk = 0.16 * ss(1.19, 1.25, t) * (1.0 - ss(1.27, 1.38, t))
        return tuple(max(0.05, min(1.0, x * k * (1.0 + kalk))) for x in c)
    return col


# Die Bausteine der Halle rechnen mit ihren eigenen Massen; hier gelten die des Teichs (je Ort ein eigener Lauf von Blender)
_h.shell_r, _h.boden_z, _h.wall_dist = shell_r, boden_z, wall_dist
_h.DAMP_SPOTS, _h.TACTICAL_ROCKS = NASS, FELSEN
_h.FIRE_POS_A, _h.FIRE_POS_B = 99.0, 99.0        # kein Feuer, kein Russ am Boden


def wasser(buf):
    mitte = fight(TEICH[0], TEICH[1], SPIEGEL)
    ring = []
    for k in range(64):
        t = 2.0 * math.pi * k / 64
        r = _ufer_r(t) * WASSER_WEIT
        ring.append(fight(TEICH[0] + math.cos(t) * TEICH[2] * r, TEICH[1] + math.sin(t) * TEICH[3] * r, SPIEGEL))
    kasten = (Vector((min(p.x for p in ring), min(p.y for p in ring), SPIEGEL)) + Vector((max(p.x for p in ring), max(p.y for p in ring), SPIEGEL))) / 2
    assert (mitte - kasten).length < min((p - kasten).length for p in ring)      # kampfwasser.gd nimmt die Ecke naechst der Kastenmitte als tief
    for k in range(64):
        buf.add_face([mitte, ring[(k + 1) % 64], ring[k]], (0.9, 0.95, 1.0), mat="teichwasser", tag="teich", uvs=[(p.x / 2.5, p.y / 2.5) for p in (mitte, ring[(k + 1) % 64], ring[k])])


def wasserlinie(buf, a, b, r, keim):
    """Heller Saum und ein Wellenring um einen Stein im Wasser, in Stuecken"""
    rl = random.Random(keim)
    for abstand, breit, hell in ((0.02, 0.035, 0.95), (0.17, 0.018, 0.60)):
        for k in range(28):
            if rl.random() < (0.12 if hell > 0.8 else 0.38):
                continue
            ecken = []
            for kk, d in ((k, 0.0), (k, breit), (k + 1, breit), (k + 1, 0.0)):
                t = 2.0 * math.pi * kk / 28
                rr = r * (0.93 + 0.10 * fbm(math.cos(t) * 2.0 + keim, math.sin(t) * 2.0, 641, 2)) + abstand + d
                ecken.append(fight(a + math.cos(t) * rr, b + math.sin(t) * rr * 0.84, SPIEGEL + 0.022))
            buf.add_face(ecken[::-1], (0.80 * hell, 0.95 * hell, 0.95 * hell), mat="boden", tag="teich", alpha=0.0)


def leuchtgruppe(buf, a, b, hoch, kristalle, pilze, tuerkis, keim):
    """Kristalle und Leuchtpilze dicht beieinander; gibt den Ort ihres Scheins zurueck"""
    rl = random.Random(keim * 31)
    hell, tief = ((0.52, 0.94, 0.90), (0.10, 0.34, 0.36)) if tuerkis else ((0.72, 0.66, 0.98), (0.22, 0.17, 0.40))
    fuss = max(boden_z(a, b), SPIEGEL - 0.05)
    for i in range(kristalle):
        h = hoch * (1.0 if i == 0 else rl.uniform(0.35, 0.75))
        w = rl.uniform(0, 2 * math.pi)
        weg = 0.0 if i == 0 else rl.uniform(0.18, 0.42) * (0.6 + hoch * 0.5)
        r = h * rl.uniform(0.10, 0.14) + 0.025
        achse = Vector((math.cos(w) * 0.55 * min(1.0, weg * 2.0), math.sin(w) * 0.55 * min(1.0, weg * 2.0), 1.0)).normalized()
        u = achse.cross(Vector((0.3, 0.9, 0.1))).normalized()
        v = achse.cross(u)
        unten = fight(a, b, fuss - 0.12) + Vector((math.cos(w) * weg, math.sin(w) * weg, 0.0))
        dreh = rl.uniform(0, 1.0)
        ringe = [[unten + achse * (h * t) + (u * math.cos(2 * math.pi * k / 6 + dreh) + v * math.sin(2 * math.pi * k / 6 + dreh)) * r * s for k in range(6)]
                 for t, s in ((0.0, 0.9), (0.72, 1.0))]
        spitze = unten + achse * h * 1.05 + u * r * 0.3

        def farbe(p, n, _u=unten, _h=h):
            return mixc(tief, hell, ss(0.05, 1.0, (p - _u).length / _h) * (0.62 + 0.38 * max(0.0, n.z * 0.5 + n.x * 0.4 + 0.5)))
        for k in range(6):
            kn = (k + 1) % 6
            buf.add_face([ringe[0][k], ringe[0][kn], ringe[1][kn], ringe[1][k]], farbe, mat="pilz", tag="kristall")
            buf.add_face([ringe[1][k], ringe[1][kn], spitze], farbe, mat="pilz", tag="kristall")
    for i in range(pilze):
        w, weg = rl.uniform(0, 2 * math.pi), rl.uniform(0.30, 0.85)
        pa, pb = a + math.cos(w) * weg, b + math.sin(w) * weg
        if boden_z(pa, pb) < SPIEGEL + 0.02:      # nicht im Wasser
            continue
        q = fight(pa, pb, boden_z(pa, pb) - 0.02)
        h, r = rl.uniform(0.10, 0.30), rl.uniform(0.06, 0.13)
        kopf = q + Vector((rl.uniform(-0.05, 0.05), rl.uniform(-0.05, 0.05), h))
        _lg.add_tube(buf, q, kopf, 0.022, 0.015, 6, mixc(tief, hell, 0.35), "pilz", "pilz", rings=2, cap0=False, cap1=False)
        hut = [[kopf + Vector((math.cos(2 * math.pi * k / 9) * r * s, math.sin(2 * math.pi * k / 9) * r * s, r * z)) for k in range(9)]
               for s, z in ((0.25, -0.05), (1.0, -0.16), (0.92, 0.10), (0.55, 0.42), (0.12, 0.56))]
        buf.add_grid(hut, lambda p, n, _k=kopf, _r=r: mixc(mixc(tief, hell, 0.45), hell, ss(-0.2, 0.5, (p.z - _k.z) / _r)), smooth=True, mat="pilz", tag="pilz", closed_u=True)
    return fight(a, b, fuss + max(0.28, hoch * 0.55))


def baue(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    tex = os.path.join(out_dir, "tex_teich")
    _h.generate_halle_textures(tex)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mats = _h.make_halle_materials(tex)
    for name, farbe in (("teichwasser", (0.05, 0.10, 0.12, 1.0)),):      # ohne das Wasserpaket bleibt diese Flaeche
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = farbe
        mats[name] = m
    buf = _lg.MeshBuf("Hoehle")
    fels = lambda lo, hi: ufer_nass(_h.rock_col_fn(lo, hi, wall_ao=True, moss_base=True), 0.5)
    rl = random.Random(13209)

    # 1. Waende rundum
    grad, g = [], -180.0
    while g < 180.0:
        grad.append(g)
        g += 1.7 if -118.0 <= g < 60.0 else 3.0
    u_n = [0.0] + [0.035 + 0.965 * i / 43.0 for i in range(44)]
    rows = [[wand_punkt(math.radians(w), u) for w in grad] for u in u_n]
    schale = [p for r in rows for p in r]
    hell = fels(0.38, 0.64)

    def wandfarbe(p, n):
        k = 1.0 - 0.45 * ss(10.5, 15.5, math.hypot(p.x, p.y))      # fern dunkler: Tiefe statt Wand
        return tuple(c * k for c in hell(p, n))
    buf.add_grid(rows, wandfarbe, smooth=True, alpha=1.0, mat="feldstein", tag="wand", closed_u=True)
    oben = fight(-2.2, 0.0, HOCH + 3.5)
    for j in range(len(grad)):
        buf.add_face([rows[-1][j], rows[-1][(j + 1) % len(grad)], oben], _h.rock_col_fn(0.34, 0.5, wall_ao=False), smooth=True, mat="feldstein", tag="decke")

    # 2. Boden, am Ufer fein
    def stuetzen(teile):
        return sorted({round(lo + (hi - lo) * i / n, 3) for lo, hi, n in teile for i in range(n + 1)})
    a_w = stuetzen([(-19.0, -7.5, 9), (-7.5, -0.5, 23), (-0.5, 10.0, 62), (10.0, 19.0, 6)])
    b_w = stuetzen([(-19.0, -10.4, 6), (-10.4, -3.8, 44), (-3.8, 6.0, 34), (6.0, 19.0, 9)])
    buf.add_grid([[fight(a, b, boden_z(a, b)) for b in b_w] for a in a_w], ufer_nass(_h.floor_col_fn), smooth=True, alpha=1.0, mat="erde", tag="boden")

    # 3. Wasser, Steine im Wasser und am Ufer
    wasser(buf)
    for i, (a, b, r, h) in enumerate(STEINE_IM_WASSER):
        _lg.add_faceted_rock(buf, fight(a, b, SPIEGEL + h * 0.25), r, r * 0.78, h * 0.85, seed=3600 + i, rot_z=i * 1.3, sub=2, col_fn=ufer_nass(_h.rock_col_fn(0.46, 0.78, wall_ao=False), 0.30), alpha=0.0)
        wasserlinie(buf, a, b, r, 3650 + i)
    for k in range(58):
        t = 2.0 * math.pi * (k + rl.uniform(-0.35, 0.35)) / 58
        r = _ufer_r(t) * rl.uniform(1.03, 1.20)
        a, b = TEICH[0] + math.cos(t) * TEICH[2] * r, TEICH[1] + math.sin(t) * TEICH[3] * r
        if b > -4.05 or wall_dist(a, b) < 0.25:
            continue
        g_ = rl.choice((0.10, 0.14, 0.19, 0.28)) * rl.uniform(0.8, 1.25)
        _lg.add_faceted_rock(buf, fight(a, b, boden_z(a, b) + g_ * 0.22), g_, g_ * 0.78, g_ * 0.62, seed=3700 + k, rot_z=t * 3.0, sub=1 if g_ < 0.16 else 2, col_fn=fels(0.44, 0.72), alpha=0.0)

    # 4. Wandbloecke, Felsbaenke, Saeulen
    for w, zb, zt, br, aus, neig, keim in [
        (-84.0, -0.9, 4.0, 2.6, 0.55, 0.06, 1801), (-69.0, 2.6, 6.8, 2.8, 0.60, -0.05, 1802), (-52.0, 3.4, 7.4, 3.0, 0.55, 0.06, 1803), (-36.0, -0.9, 3.6, 2.4, 0.50, -0.06, 1804),
        (-22.0, 1.8, 6.4, 3.0, 0.55, 0.05, 1805), (-4.0, -0.35, 4.4, 2.8, 0.60, -0.06, 1806), (9.0, 2.8, 7.0, 2.8, 0.55, 0.06, 1807), (22.0, -0.35, 4.4, 3.0, 0.70, 0.05, 1808)]:
        _h.add_wall_block(buf, math.radians(w), zb, zt, br, aus, tilt=neig, seed=keim, col_fn=fels(0.40, 0.68), alpha=1.0)
    _g.felsbank(buf, BANK_LINKS, 1.15, 321)
    _g.felsbank(buf, BANK_RECHTS, 1.05, 322)
    for ca, cb, r, keim in [(-4.2, -11.0, 0.72, 2201), (-9.0, -8.2, 0.62, 2202), (3.6, 11.6, 0.72, 2203), (-3.2, 11.8, 0.66, 2204), (-9.5, 8.2, 0.62, 2205), (8.6, 9.2, 0.70, 2206), (8.9, -2.9, 0.46, 2207)]:
        _h.add_halle_column(buf, ca, cb, r, HOCH * 1.4, seed=keim, col_fn=fels(0.44, 0.72))
    for i in range(24):
        w, r = rl.uniform(0, 2 * math.pi), rl.uniform(9.0, 15.0)
        a, b = r * math.cos(w), r * math.sin(w)
        if wall_dist(a, b) < 0.8 or min(_g._weg_abstand(a, b, BANK_LINKS), _g._weg_abstand(a, b, BANK_RECHTS)) < 1.6 or (a < -7.0 and abs(b) < 3.0) or ufer(a, b) < 1.4:
            continue
        g_ = rl.uniform(0.35, 0.95)
        _lg.add_faceted_rock(buf, fight(a, b, boden_z(a, b) + g_ * 0.25), g_, g_ * 0.8, g_ * 0.7, seed=3800 + i, rot_z=w, sub=2, col_fn=fels(0.38, 0.64), alpha=0.0)

    # 5. Platten, zum Ufer hin gebrochen
    def toene(i, dm, weich):
        ton = mixc((0.86, 0.87, 0.86), (0.96, 0.93, 0.88), (i % 7) / 6.0)
        if weich:
            return [ufer_nass(_h.slab_col_fn(lo, hi, tint=ton, damp=dm * 0.72)) for lo, hi in ((0.52, 0.76), (0.40, 0.58), (0.26, 0.42))]
        return [ufer_nass(_h.slab_col_fn(lo, hi, tint=ton, damp=dm * 0.72)) for lo, hi in ((0.56, 0.82), (0.28, 0.44), (0.22, 0.36))]
    for i, (a, b, rx, ry, h, rz, sp, n, sp_b, keim) in enumerate([
        (-3.45, 0.15, 1.38, 1.00, 0.0098, -0.30, 0.80, 3, 0.050, 2801), (-1.45, 1.35, 1.26, 0.90, 0.0104, 0.45, 1.05, 2, 0.055, 2802),
        (0.45, -0.35, 1.44, 1.04, 0.0100, -0.55, -0.45, 3, 0.052, 2803), (2.55, 0.95, 1.30, 0.96, 0.0098, 0.30, 1.15, 3, 0.046, 2804),
        (-1.90, -1.65, 1.24, 0.84, 0.0102, -0.50, -0.70, 2, 0.060, 2805), (4.15, -1.35, 1.24, 0.86, 0.0096, -0.25, 0.80, 2, 0.046, 2806),
        (-5.45, -0.55, 1.14, 0.84, 0.0092, 0.40, 0.50, 2, 0.046, 2807), (4.75, 1.75, 1.10, 0.82, 0.0094, -0.70, 0.35, 2, 0.048, 2808),
        (-4.15, 2.55, 1.04, 0.74, 0.0096, -0.20, 0.95, 2, 0.050, 2809), (-4.05, -2.55, 1.10, 0.76, 0.0096, 0.50, 0.65, 2, 0.050, 2810),
        (2.05, -2.45, 1.10, 0.74, 0.0096, 0.20, 1.20, 2, 0.050, 2811)]):
        cfn, rfn, kfn = toene(i, _h.damp_mask(a, b), i % 3 == 0)
        _h.add_cracked_slab(buf, a, b, rx, ry, h, sink_depth=0.048, rot_z=rz, split_ang=sp, pieces=n, gap=sp_b, seed=keim,
                            col_fn=cfn, rim_col_fn=rfn, crack_rim_fn=kfn, tag="platte", segs=11, bevel_ratio=0.86)
    klein = [(-0.45, 2.75, 0.56, 0.36), (0.85, 1.25, 0.44, 0.27), (-1.15, -0.25, 0.48, 0.30), (-0.25, 0.75, 0.32, 0.21), (3.35, 2.75, 0.60, 0.36), (1.55, 2.05, 0.40, 0.24),
             (-2.35, 0.95, 0.30, 0.20), (-3.05, -1.35, 0.40, 0.26), (-2.55, 4.15, 0.66, 0.40), (0.35, 4.55, 0.72, 0.42), (0.35, -3.25, 0.66, 0.42), (-0.65, -4.55, 0.62, 0.38),
             (3.45, -3.35, 0.60, 0.36), (5.85, 0.35, 0.58, 0.36), (5.95, -2.45, 0.66, 0.42), (-6.65, 0.65, 0.66, 0.44), (1.60, 0.15, 0.24, 0.16), (-2.75, -4.35, 0.76, 0.44),
             (2.15, 4.75, 0.78, 0.46), (-4.35, 4.15, 0.70, 0.42), (4.10, 4.30, 0.66, 0.40), (6.35, 3.20, 0.66, 0.42), (7.05, -1.10, 0.62, 0.40), (6.90, 1.45, 0.60, 0.38),
             (5.15, -3.60, 0.50, 0.30), (-4.55, -3.95, 0.56, 0.36)]
    for i, (a, b, rx, ry) in enumerate(klein):
        cfn, rfn, _k = toene(i + 2, _h.damp_mask(a, b), i % 4 == 0)
        _h.add_flagstone_plate(buf, a, b, rx, ry, 0.0100, sink_depth=0.048, rot_z=rl.uniform(-1.5, 1.5), tilt_a=rl.uniform(-0.003, 0.003),
                               tilt_b=rl.uniform(-0.003, 0.003), seed=2850 + i, col_fn=cfn, rim_col_fn=rfn, tag="platte", segs=6 + i % 4, bevel_ratio=0.86)

    # 6. Deckung
    for _n, a, b, rx, ry, h, keim, rz, art in FELSEN:
        if art == "monolith":
            _h.add_tactical_monolith(buf, a, b, rx, ry, h, seed=keim, rot_z=rz, col_fn=_h.monolith_col_fn())
        else:
            _h.add_tactical_boulder(buf, a, b, rx, ry, h, seed=keim, rot_z=rz, col_fn=_h.rock_col_fn(0.50, 0.80, wall_ao=True, moss_base=True))

    # 7. Splitt: um die Felsen, in den Fugen, dicht als Kies am Ufer
    nester = [(a, b, 0.95, 20, 0) for _n, a, b, *_r in FELSEN] + [(-4.2, 1.4, 0.9, 14, 0), (-0.7, 0.4, 0.9, 14, 0), (3.0, -0.8, 0.9, 14, 0), (-2.8, 4.9, 1.0, 20, 0), (2.8, 4.9, 1.0, 20, 0),
              (-3.0, -4.7, 1.0, 20, 0), (6.4, 2.2, 0.9, 18, 0)] + [(1.6 + 1.0 * i, -4.35, 0.9, 20, 1) for i in range(6)]
    k = 0
    for na, nb, streu, zahl, kies in nester:
        for _ in range(zahl):
            k += 1
            a, b = na + rl.gauss(0, streu * 0.5), nb + rl.gauss(0, streu * (0.3 if kies else 0.5))
            if any(math.hypot(a - sa, b - sb) < 0.75 for sa, sb in START) or wall_dist(a, b) < 0.1 or ufer(a, b) < 1.02:
                continue
            if any(math.hypot(a - fa, b - fb) < max(rx, ry) * 0.75 for _n, fa, fb, rx, ry, *_r in FELSEN):
                continue
            innen = abs(a) < 5.4 and abs(b) < 3.9
            rx = rl.uniform(0.045, 0.13) * (0.85 if innen else 1.2)
            rz = min(0.009, rx * 0.19) if innen else rx * rl.uniform(0.30, 0.55)
            buf._cur_m = "boden"
            n1 = len(buf.M)
            _lg.add_pebble_chip(buf, fight(a, b, boden_z(a, b) + rz * 0.17), rx, rx * rl.uniform(0.68, 0.96), rz, seed=2900 + k, rot_z=rl.uniform(0, 6.28),
                                col_fn=ufer_nass(_h.rock_col_fn(0.46, 0.72, wall_ao=False)), alpha=0.0, tag="geroell")
            buf.M[n1:] = ["boden"] * (len(buf.M) - n1)      # feldstein wird beim Drehen weggeschnitten
            buf._cur_m = "feldstein"

    # 8. Leuchtpilze und Kristalle, Tropfsteine ueber dem Wasser
    scheine = [leuchtgruppe(buf, *x) for x in LEUCHTEN]
    for i, (a, b, r, spitze) in enumerate([
        (4.4, -7.9, 0.34, 4.0), (3.2, -7.4, 0.22, 4.9), (5.6, -7.3, 0.26, 4.5), (6.5, -6.6, 0.20, 5.1), (2.2, -8.2, 0.26, 4.6), (7.6, -4.4, 0.28, 4.6), (8.3, -1.2, 0.22, 5.2),
        (8.4, 0.4, 0.30, 4.6), (7.9, 2.6, 0.24, 5.0), (1.0, -7.6, 0.20, 5.3), (6.6, 4.6, 0.26, 5.0)]):
        anker = max(7.0, min(_lg.find_ceiling_anchor_z([p for p in schale if p.z > 4.5], a, b, fallback_z=8.2), 9.2)) + 0.8
        _lg.add_stalactite_natural(buf, fight(a, b, anker), r, anker - spitze, seed=3450 + i, col_fn=_h.rock_col_fn(0.42, 0.70, wall_ao=True), alpha=1.0, segs=9, rings=6, flare_mul=0.9)
    for i, (a, b, r, h) in enumerate([(1.25, -8.6, 0.34, 1.5), (1.75, -8.95, 0.22, 0.9), (8.55, -4.7, 0.36, 1.7), (8.2, -4.15, 0.22, 0.95), (8.75, 2.5, 0.34, 1.5)]):
        _lg.add_stalagmite(buf, fight(a, b, boden_z(a, b) - 0.1), r, h, seed=3470 + i, col_fn=fels(0.46, 0.76))

    # Pruefung: Kampfbahn hoechstens 12,5 mm ueber Null, ausser den Felsen nichts auf den Plaetzen, kein Wasser im Kampffeld
    oben_z = max(buf.V[v].z for fi, f in enumerate(buf.F) if buf.T[fi] in ("boden", "platte", "geroell") for v in f if abs(buf.V[v].x) < 5.2 and abs(buf.V[v].y) < 3.55)
    print("TEICH Kampfbahn hoechstens %.1f mm" % (oben_z * 1000))
    assert oben_z <= 0.0125
    fremd = {buf.T[fi] for fi, f in enumerate(buf.F) for v in f if abs(buf.V[v].x) < 5.2 and abs(buf.V[v].y) < 3.7 and 0.03 < buf.V[v].z < 3.0} - {"hindernis"}
    assert not fremd, fremd
    assert all(ufer(a * 0.1, -3.7) > 1.0 for a in range(-70, 71))

    ob = buf.build_object(mats)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=os.path.join(out_dir, "kampfort-hoehle-teich.glb"), export_format="GLB", use_selection=True,
                              export_vertex_color="ACTIVE", export_yup=True, export_image_format="AUTO")
    dreiecke = sum(len(f) - 2 for f in buf.F)
    orte = [[round(p.x, 3), round(p.z, 3), round(-p.y, 3)] for p in scheine]
    info = dict(
        ort="teich", dreiecke=dreiecke, stoffe=sorted(set(buf.M)),
        lampen=[dict(pos=[p[0], round(max(0.3, p[1] + 0.2), 3), p[2]], farbe="7AF0E0" if x[5] else "B890FF", reichweite=3.2, staerke=0.45, art="pilz") for p, x in zip(orte, LEUCHTEN)] +
               [dict(pos=[0.5, 4.0, 0.0], farbe="C8D4DC", reichweite=8.5, staerke=0.9, art="kampf")],
        merk=[dict(name="Wasser", pos=[TEICH[0], SPIEGEL, TEICH[1]])] + [dict(name="Pilze", pos=p) for p in orte],
        hinweis="K1-132: Lampen im Kampf aus daten/hoehlenlicht.json")
    with open(os.path.join(out_dir, "hoehle-info-teich.json"), "w", encoding="utf-8") as f:
        json.dump(info, f, indent=1)
    print("HOEHLE teich Dreiecke", dreiecke, "Stoffe", info["stoffe"], "Leuchten", orte)
