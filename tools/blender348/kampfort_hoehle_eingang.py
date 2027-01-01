"""K1-132: Kampfort 'hoehle:eingang' (Hoehlenmund) in der Machart von Graks Halle, des Gangs und des Teichs.

Aufruf ueber kampfort_hoehle.py (SPOT=eingang), vorher v3/tex.py mit demselben OUT (Bilder gras, laub, rinde fuer draussen). Die Bausteine
kommen aus kampfort_hoehle_halle.py und kampfort_hoehle_gang.py, hier stehen nur die Masse des Eingangs. Raum: a = zu den Gegnern, b = quer
nach rechts, Ursprung = Mitte des Kampfs.
Bleibt wie vorher: der Mund links hinter den Gegnern, Lagerfeuer vorn rechts, Fackel rechts vom Mund. Neu: gewachsener Felsbogen mit
Durchgang, draussen Waldboden, Staemme, Gestruepp und Dunst, Felsboden mit Platten, Felsen als Deckung, Fackeln in der Tiefe der Hoehle.
"""
import json
import math
import os
import random

import bpy
from mathutils import Vector

import kampfort_hoehle_gang as _g
import kampfort_hoehle_halle as _h
import kampfort_hoehle_lager as _lg

ss, fbm, ridged_fbm, mixc, fight = _lg.ss, _lg.fbm, _lg.ridged_fbm, _lg.mixc, _lg.fight

LAENGE, BREITE = 9.9, 9.5       # Wandellipse um die Kampfmitte (hinten, quer)
AUSSEN = 15.5                   # Hoehle hinter den Felsbaenken, damit keine Ansicht ins Leere sieht
HOCH = 10.0

MUND_W = math.radians(-37.0)            # Richtung des Munds von der Kampfmitte
MUND_HB, MUND_H = 2.75, 4.1             # halbe Breite, Hoehe
TX, TY = math.cos(MUND_W), math.sin(MUND_W)      # nach draussen; quer dazu (-TY, TX)
GANG_L = 2.5                            # so dick ist der Fels am Mund
WEIT_L = 10.5                           # so weit reicht der Wald dahinter

# Felsen im Feld: Name, a, b, rx, ry, Hoehe, Keim, Drehung, Art
FELSEN = [
    ("hoch_links", -1.75, -3.50, 0.60, 0.52, 1.95, 5204, -0.30, "monolith"),
    ("halb_rechts", 1.30, 2.95, 0.64, 0.50, 1.08, 4203, 0.55, "boulder"),
]
FEUER = (-0.82, 2.5)
NASS = [(3.9, -3.2, 1.5, 0.9), (-3.6, -2.7, 1.1, 0.7), (4.6, 2.6, 1.0, 0.8)]
START = ((-3.2, 0.35), (-3.2, -0.9), (-3.2, 0.9), (3.1, 0.0), (3.1, 1.2), (3.65, -1.65), (-4.5, -0.1), (-4.5, 1.3), (-5.1, 0.35), (4.9, -1.2),
         (4.9, 1.2), (5.3, 2.4))

# Saeulen mit Fackel in der Tiefe: a, b, Halbmesser, Keim
FACKELSAEULEN = [(-1.0, 10.3, 0.72, 2301), (-10.9, -1.7, 0.66, 2302), (-4.3, -10.4, 0.72, 2303)]
SAEULEN = [(-9.0, -7.9, 0.62, 2304), (5.2, 11.4, 0.66, 2305), (-7.0, 10.6, 0.66, 2306), (8.8, 8.6, 0.70, 2307)]
WANDFACKEL = (-9.0, 2.45)               # Grad, Hoehe

BANK_LINKS = [(0.6, -9.2), (0.0, -7.9), (-0.9, -6.9), (-2.1, -6.25), (-3.7, -5.9), (-5.4, -5.3), (-6.9, -4.3), (-8.0, -3.6), (-9.6, -3.4), (-12.0, -3.8)]
BANK_RECHTS = [(8.0, 5.0), (6.4, 5.65), (4.3, 5.95), (2.0, 6.0), (-0.6, 6.0), (-2.8, 5.9), (-4.8, 5.6), (-6.5, 4.8), (-7.8, 3.9), (-9.6, 3.6), (-12.0, 4.0)]


def _weit(g):
    """1 wo die Wand nach aussen ins Dunkel zuruecktritt (Blickseite der Kamera)"""
    return max(ss(-97.0, -124.0, g), ss(34.0, 62.0, g))


def shell_r(ang):
    eng = LAENGE * BREITE / math.hypot(BREITE * math.cos(ang), LAENGE * math.sin(ang))
    eng += 0.7 * (fbm(math.cos(ang) * 2.3 + 8.0, math.sin(ang) * 2.3, 713, 2) - 0.5)
    weit = AUSSEN + 1.2 * (fbm(math.cos(ang) * 2.4 + 2.7, math.sin(ang) * 2.4, 714, 2) - 0.5)
    w = _weit(math.degrees(ang))
    return eng * (1.0 - w) + weit * w


R0 = shell_r(MUND_W)


def wall_dist(a, b):
    d, q = mund_lage(a, b)
    if d > R0 - 1.5 and abs(q) < MUND_HB:      # im Durchgang keine Wand
        return MUND_HB - abs(q) + 0.3
    return shell_r(math.atan2(b, a)) - math.hypot(a, b)


def mund_lage(a, b):
    """Weg nach draussen und Abstand quer dazu"""
    return a * TX + b * TY, -a * TY + b * TX


def wand_punkt(ang, u):
    weit = _weit(math.degrees(ang))
    z = (HOCH + 2.4 * weit) * (1.0 - (1.0 - u) ** 1.5)
    zw = z + 0.5 * (fbm(math.cos(ang) * 3.4, math.sin(ang) * 3.4, 744, 3) - 0.5)
    grob = 1.0 + 1.8 * weit      # die ferne Wand braucht grobe Massen, sonst wirkt sie gemauert
    schicht = (0.26 * math.sin(zw * 1.35 + 0.8) + 0.13 * math.sin(zw * 3.1 + 0.6)) * (1.0 + 0.8 * weit)
    zacken = (ridged_fbm(math.cos(ang) * 5.0 + 3.1, z * 0.40 + math.sin(ang) * 2.6, 715, 3) - 0.44) * 0.80 * grob
    fein = (fbm(ang * 9.0, z * 0.9, 719, 2) - 0.5) * 0.16
    fuss = (1.0 - ss(0.0, 0.16, u)) ** 1.5 * (0.35 + 0.45 * fbm(math.cos(ang) * 5.0, math.sin(ang) * 5.0, 777, 3))
    decke = ss(0.55, 1.0, u) ** 1.25
    r = shell_r(ang) - (schicht + zacken + fein + fuss) * (1.0 - decke)
    p = fight(r * math.cos(ang), r * math.sin(ang), z if u > 0.02 else -0.6)
    return p.lerp(fight(-2.2, 0.0, HOCH + 3.4), decke * 0.95)


# ---- der Mund: e < 1 offen; der Rand der Wand liegt genau auf e = 1
def _mund_rau(phi):
    return 1.0 + 0.13 * (fbm(math.cos(phi) * 2.1 + 3.0, math.sin(phi) * 2.1, 731, 3) - 0.5) + 0.05 * math.sin(phi * 5.0 + 0.7)


def mund_e(x, h):
    h = max(0.0, h)
    return (abs(x) ** 2.5 + h ** 2.5) ** 0.4 / _mund_rau(math.atan2(h, x))


def _u_von_z(z):
    return 1.0 - (1.0 - min(0.999, max(0.0, z) / HOCH)) ** (1.0 / 1.5)


def _z_von_u(u):
    return HOCH * (1.0 - (1.0 - u) ** 1.5) if u > 0.02 else 0.0


def _flach(a, b):
    return ss(0.0, 1.0, max((abs(a) - 6.6) / 1.6, (abs(b) - 4.3) / 1.3))


def weg_hinaus(a, b):
    """1 auf dem Weg durch den Mund"""
    d, q = mund_lage(a, b)
    return ss(6.2, 8.6, d) * (1.0 - ss(2.6, 4.6, abs(q)))


def boden_z(a, b):
    st, rand, _ = _h.steine_ab(a, b)
    unter = 1.0 - ss(0.6, 1.0, math.hypot(a - FEUER[0], b - FEUER[1]))
    for _n, fa, fb, rx, ry, *_r in FELSEN:
        rr = max(rx, ry) + 0.35
        unter = max(unter, 1.0 - ss(rr * 0.7, rr * 1.15, math.hypot(a - fa, b - fb)))
    ruhe = 1.0
    for sa, sb in START[:6]:
        ruhe = min(ruhe, 1.0 - 0.55 * (1.0 - ss(0.30, 0.80, math.hypot(a - sa, b - sb))))
    z = (0.007 * (fbm(a * 0.8, b * 0.8, 721, 3) - 0.5) - 0.013 * (1.0 - ss(0.03, 0.14, rand)) + 0.008 * (st - 0.45)) * ruhe * (1.0 - 0.75 * unter)
    z = max(-0.022, min(-0.002, z - 0.008 * (1.0 - unter)))
    z += _flach(a, b) * (0.24 * (fbm(a * 0.4, b * 0.4, 722, 3) - 0.44) + 0.10 * (fbm(a * 1.1, b * 1.1, 723, 3) - 0.5) + 0.03 * (st - 0.4))
    d, _q = mund_lage(a, b)
    return z + weg_hinaus(a, b) * 0.30 * ss(6.6, R0 + GANG_L, d) - 0.7 * ss(R0 + GANG_L + 0.6, R0 + GANG_L + 2.2, d)      # hinaus leicht bergan; weiter draussen liegt Waldboden


def wald_z(d, q):
    """Waldboden: kommt mit unruhigem Rand aus der Erde des Durchgangs und steigt an"""
    a, b = d * TX - q * TY, d * TY + q * TX
    w = d - R0
    rand = (ss(0.5, 2.9, w + 1.5 * (fbm(a * 0.9, b * 0.9, 741, 3) - 0.5)) - 0.5) * 0.16
    nah = 0.30 + rand + 0.10 * (fbm(a * 0.5, b * 0.5, 742, 3) - 0.5)
    return nah + 0.055 * max(0.0, w - 2.0) ** 1.25 + 0.35 * (fbm(a * 0.22, b * 0.22, 743, 2) - 0.5) * ss(2.5, 7.0, w)


def moosig(fn, stark=1.0):
    """Am Mund Moos und Feuchte, zum Inneren hin kahler Fels"""
    def col(p, n):
        c = fn(p, n)
        d, q = mund_lage(p.x, -p.y)
        nah = ss(5.4, 9.0, d) * (1.0 - ss(3.2, 6.0, abs(q))) * (1.0 - ss(3.0, 6.5, p.z))
        k = stark * nah * ss(0.40, 0.66, fbm(p.x * 1.3, p.y * 1.3 + p.z * 0.7, 751, 3)) * (0.45 + 0.55 * max(0.0, n.z))
        return mixc(c, (0.40, 0.47, 0.30), min(0.75, k))
    return col


# Die Bausteine der Halle rechnen mit ihren eigenen Massen; hier gelten die des Eingangs (je Ort ein eigener Lauf von Blender)
_h.shell_r, _h.boden_z, _h.wall_dist = shell_r, boden_z, wall_dist
_h.DAMP_SPOTS = NASS
_h.TACTICAL_ROCKS = []      # kein gemalter Schatten am Fuss der Felsen: beim Drehen blendet das Spiel sie aus, der Fleck bliebe liegen
_h.FIRE_POS_A, _h.FIRE_POS_B = FEUER


def wand_mit_mund(buf, farbe):
    grad, g = [], -180.0
    while g < 180.0:
        grad.append(g)
        g += 1.3 if -66.0 <= g < -8.0 else (1.9 if -118.0 <= g < 60.0 else 3.0)
    u_n = [0.0] + [0.03 + 0.30 * i / 22.0 for i in range(23)] + [0.33 + 0.67 * i / 26.0 for i in range(1, 27)]
    rows, offen = [], []
    for u in u_n:
        zeile, off = [], []
        for w in grad:
            ang = math.radians(w)
            x, h = (ang - MUND_W) * R0 / MUND_HB, _z_von_u(u) / MUND_H
            e = mund_e(x, h) if abs(x) < 2.0 else 9.0
            uu = u
            if abs(e - 1.0) < 0.075:      # auf den Rand des Munds ziehen: glatte Kante statt Zacken
                ang = MUND_W + x / e * MUND_HB / R0
                uu = _u_von_z(h / e * MUND_H) if u > 0.02 else u
                e = 1.0
            zeile.append(wand_punkt(ang, uu))
            off.append(e)
        rows.append(zeile)
        offen.append(off)
    n0 = len(buf.F)
    buf.add_grid(rows, farbe, smooth=True, alpha=1.0, mat="feldstein", tag="wand", closed_u=True)
    nc, weg = len(grad), set()
    for i in range(len(rows) - 1):
        for j in range(nc):
            jn = (j + 1) % nc
            if (offen[i][j] + offen[i][jn] + offen[i + 1][j] + offen[i + 1][jn]) / 4 < 1.0:
                weg.add(frozenset(tuple(round(k, 5) for k in p) for p in (rows[i][j], rows[i][jn], rows[i + 1][jn], rows[i + 1][j])))
    behalten = []
    for fi in range(n0, len(buf.F)):
        ecken = {tuple(round(k, 5) for k in buf.V[v]) for v in buf.F[fi]}
        behalten.append(not any(ecken <= w for w in weg) if mund_lage(buf.V[buf.F[fi][0]].x, -buf.V[buf.F[fi][0]].y)[0] > 5.0 else True)
    for liste in (buf.F, buf.C, buf.UV, buf.M, buf.S, buf.T):
        liste[n0:] = [x for x, ok in zip(liste[n0:], behalten) if ok]
    assert behalten.count(False) > 60, behalten.count(False)
    oben = fight(-2.2, 0.0, HOCH + 3.5)
    for j in range(nc):
        buf.add_face([rows[-1][j], rows[-1][(j + 1) % nc], oben], _h.rock_col_fn(0.34, 0.5, wall_ao=False), smooth=True, mat="feldstein", tag="decke")
    return [p for r in rows for p in r]


def durchgang(buf, farbe):
    """Dicke des Felses: vom Rand des Munds nach draussen, innen rau, aussen wieder weiter"""
    n = 40
    ringe = []
    for t in (0.0, 0.10, 0.25, 0.42, 0.60, 0.80, 1.0):
        ring = []
        for j in range(n + 1):
            phi = math.pi * j / n
            cx, sz = math.cos(phi), math.sin(phi)
            k = _mund_rau(phi) / (abs(cx) ** 2.5 + sz ** 2.5) ** 0.4
            x, h = cx * k, sz * k
            rand = wand_punkt(MUND_W + x * MUND_HB / R0, _u_von_z(h * MUND_H) if h > 0.03 else 0.0)
            if t == 0.0:
                ring.append(rand)
                continue
            weite = 1.0 - 0.10 * math.sin(math.pi * t) + 0.16 * t * t + 0.20 * (fbm(cx * 2.4 + t * 3.0, sz * 2.4, 761, 3) - 0.5)
            d = R0 + GANG_L * t
            q = x * MUND_HB * weite
            ziel = fight(d * TX - q * TY, d * TY + q * TX, h * MUND_H * weite if h > 0.03 else -0.6)
            ring.append(rand.lerp(ziel, ss(0.0, 0.35, t)))
        ringe.append(ring)
    buf.add_grid(ringe, farbe, smooth=True, alpha=1.0, mat="feldstein", tag="mund")


def wurzel(buf, punkte, r0, r1, farbe, mat):
    for i in range(len(punkte) - 1):
        k0, k1 = i / (len(punkte) - 1), (i + 1) / (len(punkte) - 1)
        _lg.add_tube(buf, punkte[i], punkte[i + 1], r0 + (r1 - r0) * k0, r0 + (r1 - r0) * k1, 7, farbe, mat, "wurzel", rings=1, cap0=False, cap1=False)


def draussen(buf):
    """Waldboden, Staemme mit Wurzelanlauf, Gestruepp; dahinter Dunst statt Himmel: die Kamera schaut von oben durch den Mund"""
    rl = random.Random(13222)

    def lage(d, q, z=0.0):
        return fight(d * TX - q * TY, d * TY + q * TX, z)

    def dunst(c, d):
        return mixc(c, (0.92, 0.98, 1.0), 0.45 * ss(R0 + 4.0, R0 + WEIT_L, d))
    weit = [R0 + 0.3 + 0.28 * i for i in range(14)] + [R0 + 4.2 + (WEIT_L - 3.2) * i / 12.0 for i in range(1, 13)]
    quer = [-10.0, -8.0, -6.4, -5.2] + [-4.4 + 0.4 * i for i in range(23)] + [5.2, 6.4, 8.0, 10.0]

    def boden(p, n):
        d, _q = mund_lage(p.x, -p.y)
        hell = 0.55 + 0.60 * (fbm(p.x * 0.8, p.y * 0.8, 771, 3) - 0.3)
        return dunst(tuple(min(1.0, x * hell) for x in (1.0, 0.66, 0.62)), d)
    # im Fels neben dem Durchgang liegt kein Gras
    rows = [[lage(d, q if d > R0 + GANG_L else max(-MUND_HB * 1.05, min(MUND_HB * 1.05, q)), wald_z(d, q)) for q in quer] for d in weit]
    buf.add_grid(rows, boden, smooth=True, mat="draussen_gras", tag="draussen")
    for w, q, r in ([(4.3, -2.9, 0.30), (5.6, 1.7, 0.36), (6.9, -0.7, 0.27), (8.2, 3.9, 0.34), (8.6, -3.8, 0.33), (9.9, 1.1, 0.28), (10.6, -1.9, 0.34),
                                   (11.8, 3.0, 0.30), (12.4, -4.9, 0.36), (12.9, 0.2, 0.27), (13.6, 5.4, 0.34), (4.9, 4.6, 0.32), (13.9, -2.9, 0.30), (14.3, 2.0, 0.28)]):
        d = R0 + 1.2 + w * 0.64
        z = wald_z(d, q)
        farbe = dunst((0.60, 0.55, 0.50), d)
        neig = (rl.uniform(-0.35, 0.35), rl.uniform(-0.35, 0.35))
        wurzel(buf, [lage(d, q, z - 0.15), lage(d, q, z + 0.5), lage(d + neig[0], q + neig[1], z + 3.4), lage(d + neig[0] * 1.6, q + neig[1] * 1.6, z + 8.0)], r, r * 0.66, farbe, "draussen_rinde")
        for k in range(5):
            t = 2 * math.pi * (k + rl.uniform(-0.25, 0.25)) / 5
            l = r * rl.uniform(2.4, 3.8)
            wurzel(buf, [lage(d + math.cos(t) * r * 0.5, q + math.sin(t) * r * 0.5, z + r * 1.5), lage(d + math.cos(t) * r * 1.4, q + math.sin(t) * r * 1.4, z + r * 0.45),
                         lage(d + math.cos(t) * l, q + math.sin(t) * l, z - 0.08)], r * 0.50, r * 0.14, farbe, "draussen_rinde")
    for i in range(64):      # Gestruepp und Farn in Buescheln aus Blattwerk, dichter am Rand des Blicks
        w = rl.uniform(2.9, 9.8)
        q = rl.choice((-1, 1)) * (1.5 + 0.20 * w) * rl.uniform(0.55, 1.7)
        d = R0 + w
        g = rl.uniform(0.28, 0.62) * (1.0 + 0.035 * w)
        z = wald_z(d, q)
        ton = rl.choice(((0.62, 0.72, 0.46), (0.50, 0.62, 0.42), (0.74, 0.70, 0.44)))
        for k in range(15):
            t, s = rl.uniform(0, 2 * math.pi), rl.uniform(0.15, 1.0)
            fuss = Vector((math.cos(t) * g * s * 0.35, math.sin(t) * g * s * 0.35, 0.0))
            spitze = Vector((math.cos(t) * g * s * 1.25, math.sin(t) * g * s * 1.25, g * rl.uniform(0.75, 1.5) * (1.15 - 0.6 * s)))
            breit = Vector((-math.sin(t), math.cos(t), 0.0)) * g * rl.uniform(0.10, 0.19)
            m = lage(d, q, z - 0.03)
            mitte = m + fuss.lerp(spitze, 0.55) + Vector((0, 0, g * 0.16))
            hell = rl.uniform(0.55, 1.0)
            fuss_c, spitz_c = (dunst(tuple(x * hell * f for x in ton), d) for f in (0.45, 1.0))
            buf.add_face([m + fuss, mitte + breit, m + spitze, mitte - breit], lambda p, n, _z=z, _g=g, a=fuss_c, b=spitz_c: mixc(a, b, ss(_z, _z + _g, p.z)), mat="draussen_laub", tag="draussen")
    # Dunst hinter dem Wald, unten hell, nach oben kuehler und dunkler
    bogen = [(-12.5, -3.0), (-7.0, 0.0), (0.0, 1.0), (7.0, 0.0), (12.5, -3.0)]
    buf.add_grid([[lage(R0 + WEIT_L + k, q, z) for q, k in bogen] for z in (-0.5, 0.6, 1.1, 1.6, 2.2, 3.0, 5.0, 9.0)],
                 lambda p, n: mixc((0.035, 0.045, 0.035), mixc((0.21, 0.27, 0.29), (0.09, 0.13, 0.16), ss(2.0, 8.0, p.z)), ss(0.7, 2.3, p.z + 0.5 * fbm(p.x, p.y, 781, 2))), smooth=True, mat="himmel", tag="himmel")


def baue(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    tex = os.path.join(out_dir, "tex_eingang")
    _h.generate_halle_textures(tex)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mats = _h.make_halle_materials(tex)
    for name, bild in (("draussen_gras", "gras"), ("draussen_laub", "laub"), ("draussen_rinde", "rinde"), ("laub", "laub"), ("himmel", "")):
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        if bild:
            tn = m.node_tree.nodes.new("ShaderNodeTexImage")
            tn.image = bpy.data.images.load(os.path.join(out_dir, "tex", bild + ".png"), check_existing=True)      # aus v3/tex.py
            m.node_tree.links.new(tn.outputs["Color"], m.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
        mats[name] = m
    buf, aus = _lg.MeshBuf("Hoehle"), _lg.MeshBuf("Draussen")
    fels = lambda lo, hi: moosig(_h.rock_col_fn(lo, hi, wall_ao=True, moss_base=True))
    rl = random.Random(13221)

    # 1. Waende rundum, der Mund, draussen
    hell = fels(0.38, 0.64)

    def wandfarbe(p, n):
        k = 1.0 - 0.25 * ss(11.0, 15.5, math.hypot(p.x, p.y))
        return tuple(c * k for c in hell(p, n))
    schale = wand_mit_mund(buf, wandfarbe)
    durchgang(buf, fels(0.42, 0.70))
    draussen(aus)

    # 2. Boden
    def stuetzen(teile):
        return sorted({round(lo + (hi - lo) * i / n, 3) for lo, hi, n in teile for i in range(n + 1)})
    a_w = stuetzen([(-17.0, -7.5, 9), (-7.5, 5.0, 42), (5.0, 11.5, 34), (11.5, 17.0, 6)])
    b_w = stuetzen([(-17.0, -9.5, 7), (-9.5, -3.6, 31), (-3.6, 6.0, 34), (6.0, 17.0, 9)])
    buf.add_grid([[fight(a, b, boden_z(a, b)) for b in b_w] for a in a_w], moosig(_h.floor_col_fn, 0.7), smooth=True, alpha=1.0, mat="erde", tag="boden")

    # 3. Wandbloecke, Felsbaenke, Saeulen, Brocken
    for w, zb, zt, br, aussen, neig, keim in [
        (-88.0, -0.4, 4.2, 2.6, 0.55, 0.06, 1901), (-72.0, 2.4, 6.6, 2.6, 0.60, -0.05, 1902), (-37.0, 5.0, 8.0, 3.6, 0.50, 0.04, 1903), 
        (-1.0, 4.2, 7.6, 2.6, 0.55, 0.06, 1906), (10.0, -0.35, 4.2, 2.8, 0.60, -0.06, 1907), (23.0, -0.35, 4.4, 3.0, 0.70, 0.05, 1908)]:
        _h.add_wall_block(buf, math.radians(w), zb, zt, br, aussen, tilt=neig, seed=keim, col_fn=fels(0.40, 0.68), alpha=1.0)
    _g.felsbank(buf, BANK_LINKS, 1.10, 421)
    _g.felsbank(buf, BANK_RECHTS, 1.05, 422)
    for ca, cb, r, keim in SAEULEN + FACKELSAEULEN:
        _h.add_halle_column(buf, ca, cb, r, HOCH * 1.4, seed=keim, col_fn=fels(0.46, 0.76))
    for i in range(30):
        w, r = rl.uniform(0, 2 * math.pi), rl.uniform(8.6, 14.0)
        a, b = r * math.cos(w), r * math.sin(w)
        d, q = mund_lage(a, b)
        if wall_dist(a, b) < 0.8 or min(_g._weg_abstand(a, b, BANK_LINKS), _g._weg_abstand(a, b, BANK_RECHTS)) < 1.6 or (a < -7.0 and abs(b) < 2.6) or d > 5.0:
            continue
        g_ = rl.uniform(0.35, 0.95)
        _lg.add_faceted_rock(buf, fight(a, b, boden_z(a, b) + g_ * 0.25), g_, g_ * 0.8, g_ * 0.7, seed=3900 + i, rot_z=w, sub=2, col_fn=fels(0.38, 0.64), alpha=0.0)
    for i, (w, q, g_) in enumerate([(-1.3, -2.95, 0.62), (-0.5, -2.55, 0.40), (0.7, -2.35, 0.50), (1.9, -2.30, 0.62), (-1.2, 2.85, 0.50), (-0.3, 2.55, 0.66), (1.0, 2.25, 0.36),
                                    (2.0, 2.45, 0.56), (-2.0, 3.35, 0.34), (-2.2, -3.55, 0.36)]):      # Blockschutt beiderseits des Munds
        d = R0 + w
        a, b = d * TX - q * TY, d * TY + q * TX
        _lg.add_faceted_rock(buf, fight(a, b, boden_z(a, b) + g_ * 0.25), g_, g_ * 0.8, g_ * 0.75, seed=3950 + i, rot_z=i * 1.7, sub=2, col_fn=fels(0.44, 0.72), alpha=0.0)
    for i in range(9):      # Wurzeln haengen ueber den Mund herein
        x = -0.85 + 1.7 * (i + rl.uniform(-0.3, 0.3)) / 8
        h = (1.0 - abs(x) ** 2.5) ** 0.4 * _mund_rau(math.atan2(1.0, x))
        oben = wand_punkt(MUND_W + x * MUND_HB / R0, _u_von_z(h * MUND_H + 0.35))
        innen = Vector((-TX, TY, 0.0)) * 0.10
        l = rl.uniform(0.5, 1.5)
        wurzel(buf, [oben + innen * -1.0, oben + innen * 1.4 - Vector((0, 0, 0.30)), oben + innen * 1.8 - Vector((rl.uniform(-0.1, 0.1), rl.uniform(-0.1, 0.1), 0.35 + l * 0.5)),
                     oben + innen * 1.2 - Vector((rl.uniform(-0.2, 0.2), rl.uniform(-0.2, 0.2), 0.35 + l))], rl.uniform(0.035, 0.07), 0.010, (0.62, 0.52, 0.42), "balken")

    # 4. Platten, zum Mund hin Erde
    def toene(i, dm, weich):
        ton = mixc((0.86, 0.87, 0.86), (0.96, 0.93, 0.88), (i % 7) / 6.0)
        stufen = ((0.52, 0.76), (0.40, 0.58), (0.26, 0.42)) if weich else ((0.56, 0.82), (0.28, 0.44), (0.22, 0.36))
        return [moosig(_h.slab_col_fn(lo, hi, tint=ton, damp=dm * 0.72)) for lo, hi in stufen]
    for i, (a, b, rx, ry, h, rz, sp, n, sp_b, keim) in enumerate([
        (-3.35, 0.25, 1.36, 1.02, 0.0098, 0.35, 0.60, 3, 0.050, 2801), (-1.25, -0.75, 1.30, 0.94, 0.0104, -0.40, 1.15, 2, 0.055, 2802),
        (0.75, 0.65, 1.42, 1.02, 0.0100, 0.50, -0.55, 3, 0.052, 2803), (2.85, -0.45, 1.28, 0.98, 0.0098, -0.35, 1.05, 3, 0.046, 2804),
        (-2.95, -2.05, 1.18, 0.82, 0.0102, 0.45, -0.80, 2, 0.060, 2805), (4.55, 0.95, 1.22, 0.88, 0.0096, 0.30, 0.70, 2, 0.046, 2806),
        (-5.35, 0.75, 1.12, 0.86, 0.0092, -0.35, 0.60, 2, 0.046, 2807), (3.15, 2.15, 1.08, 0.80, 0.0094, 0.65, 0.45, 2, 0.048, 2808),
        (-3.55, 2.65, 1.06, 0.76, 0.0096, 0.25, 0.85, 2, 0.050, 2809), (-5.05, -1.55, 1.04, 0.74, 0.0096, -0.50, 0.75, 2, 0.050, 2810),
        (1.05, -2.15, 1.16, 0.78, 0.0096, -0.25, 1.10, 2, 0.050, 2811)]):
        cfn, rfn, kfn = toene(i, _h.damp_mask(a, b), i % 3 == 0)
        _h.add_cracked_slab(buf, a, b, rx, ry, h, sink_depth=0.048, rot_z=rz, split_ang=sp, pieces=n, gap=sp_b, seed=keim,
                            col_fn=cfn, rim_col_fn=rfn, crack_rim_fn=kfn, tag="platte", segs=11, bevel_ratio=0.86)
    klein = [(-2.25, 1.35, 0.50, 0.32), (-0.75, 0.75, 0.40, 0.26), (1.95, 1.75, 0.34, 0.22), (2.55, -2.05, 0.54, 0.34), (-0.55, -2.35, 0.48, 0.30), (-1.35, -2.05, 0.30, 0.20),
             (4.35, -1.15, 0.42, 0.28), (-4.35, 1.75, 0.34, 0.22), (-4.25, -0.75, 0.30, 0.22), (-2.05, 4.25, 0.68, 0.40), (0.55, 4.55, 0.72, 0.42), (-3.45, -3.55, 0.66, 0.40),
             (0.25, -3.75, 0.62, 0.38), (3.75, -2.75, 0.50, 0.32), (5.95, -0.35, 0.58, 0.36), (-6.75, -0.55, 0.66, 0.44), (-0.25, -5.10, 0.70, 0.42), (2.55, 4.55, 0.74, 0.44),
             (-4.75, 4.15, 0.70, 0.42), (4.65, 3.35, 0.66, 0.40), (6.35, 2.20, 0.66, 0.42), (2.05, -3.35, 0.44, 0.26), (-1.95, -5.15, 0.62, 0.38), (-6.35, 2.35, 0.62, 0.40)]
    for i, (a, b, rx, ry) in enumerate(klein):
        cfn, rfn, _k = toene(i + 2, _h.damp_mask(a, b), i % 4 == 0)
        _h.add_flagstone_plate(buf, a, b, rx, ry, 0.0100, sink_depth=0.048, rot_z=rl.uniform(-1.5, 1.5), tilt_a=rl.uniform(-0.003, 0.003),
                               tilt_b=rl.uniform(-0.003, 0.003), seed=2850 + i, col_fn=cfn, rim_col_fn=rfn, tag="platte", segs=6 + i % 4, bevel_ratio=0.86)

    # 5. Deckung
    for _n, a, b, rx, ry, h, keim, rz, art in FELSEN:
        if art == "monolith":
            _h.add_tactical_monolith(buf, a, b, rx, ry, h, seed=keim, rot_z=rz, col_fn=_h.monolith_col_fn())
        else:
            _h.add_tactical_boulder(buf, a, b, rx, ry, h, seed=keim, rot_z=rz, col_fn=_h.rock_col_fn(0.50, 0.80, wall_ao=True, moss_base=True))

    # 6. Splitt und hereingewehtes Laub
    nester = [(a, b, 0.95, 18, 0) for _n, a, b, *_r in FELSEN] + [(-4.2, 1.4, 0.9, 14, 0), (-0.4, 0.1, 0.9, 14, 0), (3.0, 0.9, 0.9, 14, 0), (-2.8, 4.9, 1.0, 20, 0), (2.8, 4.9, 1.0, 20, 0),
              (-3.0, -4.9, 1.0, 20, 0), (6.0, -3.6, 1.2, 34, 1), (7.2, -5.0, 1.2, 34, 1), (4.6, -4.4, 1.1, 24, 1), (6.4, 2.2, 0.9, 18, 0)]
    k = 0
    for na, nb, streu, zahl, kies in nester:
        for _ in range(zahl):
            k += 1
            a, b = na + rl.gauss(0, streu * 0.5), nb + rl.gauss(0, streu * 0.5)
            if any(math.hypot(a - sa, b - sb) < 0.75 for sa, sb in START) or wall_dist(a, b) < 0.1 or math.hypot(a - FEUER[0], b - FEUER[1]) < 0.9:
                continue
            if any(math.hypot(a - fa, b - fb) < max(rx, ry) * 0.75 for _n, fa, fb, rx, ry, *_r in FELSEN):
                continue
            innen = abs(a) < 5.4 and abs(b) < 3.9
            rx = rl.uniform(0.045, 0.13) * (0.85 if innen else 1.2)
            rz = min(0.009, rx * 0.19) if innen else rx * rl.uniform(0.30, 0.55)
            buf._cur_m = "boden"
            n1 = len(buf.M)
            _lg.add_pebble_chip(buf, fight(a, b, boden_z(a, b) + rz * 0.17), rx, rx * rl.uniform(0.68, 0.96), rz, seed=2900 + k, rot_z=rl.uniform(0, 6.28),
                                col_fn=_h.rock_col_fn(0.46, 0.72, wall_ao=False), alpha=0.0, tag="geroell")
            buf.M[n1:] = ["boden"] * (len(buf.M) - n1)      # feldstein wird beim Drehen weggeschnitten
            buf._cur_m = "feldstein"
    for i in range(120):
        d, q = R0 + 1.6 - abs(rl.gauss(0, 2.6)), rl.gauss(0, 1.5)
        a, b = d * TX - q * TY, d * TY + q * TX
        if (abs(a) < 5.3 and abs(b) < 3.8) or wall_dist(a, b) < 0.2:
            continue
        t, r = rl.uniform(0, math.pi), rl.uniform(0.05, 0.11)
        p = fight(a, b, boden_z(a, b) + 0.025)
        ecken = [p + Vector((math.cos(t + j * math.pi / 2) * r * (1.0 if j % 2 else 0.55), math.sin(t + j * math.pi / 2) * r * (1.0 if j % 2 else 0.55), 0.02 * (j == 1))) for j in range(4)]
        buf.add_face(ecken, rl.choice(((0.95, 0.62, 0.34), (0.80, 0.50, 0.28), (0.70, 0.60, 0.40))), mat="laub", tag="laub", alpha=0.0)

    # 7. Fackeln, Tropfsteine
    fackeln = []
    ang = math.radians(WANDFACKEL[0])
    p = wand_punkt(ang, _u_von_z(WANDFACKEL[1]))
    fackeln.append(_h.add_wall_torch(buf, p.x, -p.y, WANDFACKEL[1], math.atan2(-p.y, -p.x)))
    for ca, cb, r, _k in FACKELSAEULEN:
        l = math.hypot(ca, cb)
        fackeln.append(_h.add_wall_torch(buf, ca * (1.0 - r * 1.05 / l), cb * (1.0 - r * 1.05 / l), 2.5, math.atan2(cb, -ca)))
    for i, (a, b, r, spitze) in enumerate([
        (1.9, -8.0, 0.30, 4.6), (1.1, -7.2, 0.20, 5.3), (8.4, -1.0, 0.24, 5.2), (8.2, 0.9, 0.30, 4.6), (7.7, 2.9, 0.24, 5.0), (6.6, 4.6, 0.26, 5.0), (3.4, -7.7, 0.20, 5.6)]):
        anker = max(7.0, min(_lg.find_ceiling_anchor_z([q for q in schale if q.z > 4.5], a, b, fallback_z=8.2), 9.2)) + 0.8
        _lg.add_stalactite_natural(buf, fight(a, b, anker), r, anker - spitze, seed=3550 + i, col_fn=_h.rock_col_fn(0.42, 0.70, wall_ao=True), alpha=1.0, segs=9, rings=6, flare_mul=0.9)
    for i, (a, b, r, h) in enumerate([(0.9, -8.0, 0.34, 1.5), (1.5, -8.4, 0.22, 0.9), (8.6, 1.9, 0.34, 1.5), (8.3, 2.7, 0.22, 0.9)]):
        _lg.add_stalagmite(buf, fight(a, b, boden_z(a, b) - 0.1), r, h, seed=3570 + i, col_fn=fels(0.46, 0.76))

    # Pruefung: Kampfbahn hoechstens 12,5 mm ueber Null, ausser den Felsen nichts auf den Plaetzen
    oben_z = max(buf.V[v].z for fi, f in enumerate(buf.F) if buf.T[fi] in ("boden", "platte", "geroell") for v in f if abs(buf.V[v].x) < 5.2 and abs(buf.V[v].y) < 3.55)
    print("EINGANG Kampfbahn hoechstens %.1f mm" % (oben_z * 1000))
    assert oben_z <= 0.0125
    fremd = {buf.T[fi] for fi, f in enumerate(buf.F) for v in f if abs(buf.V[v].x) < 5.2 and abs(buf.V[v].y) < 3.7 and 0.03 < buf.V[v].z < 3.0} - {"hindernis"}
    assert not fremd, fremd

    bpy.ops.object.select_all(action="DESELECT")
    for b_ in (buf, aus):
        ob = b_.build_object(mats)
        ob.select_set(True)
        bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=os.path.join(out_dir, "kampfort-hoehle-eingang.glb"), export_format="GLB", use_selection=True,
                              export_vertex_color="ACTIVE", export_yup=True, export_image_format="AUTO")
    dreiecke = sum(len(f) - 2 for f in buf.F) + sum(len(f) - 2 for f in aus.F)
    ort = lambda v: [round(v.x, 3), round(v.z, 3), round(-v.y, 3)]
    ausgang = [round((R0 + 0.3) * TX, 3), 1.7, round((R0 + 0.3) * TY, 3)]
    flammen = [ort(q) for q in fackeln]
    info = dict(
        ort="eingang", dreiecke=dreiecke, stoffe=sorted(set(buf.M) | set(aus.M)),
        lampen=[dict(pos=[q[0], q[1] + 0.15, q[2]], farbe="FFA050", reichweite=9.0, staerke=1.6, art="fackel") for q in flammen] +
               [dict(pos=[0.5, 4.0, 0.0], farbe="FFF0E0", reichweite=8.5, staerke=0.55, art="kampf"), dict(pos=[ausgang[0], 1.0, ausgang[2]], farbe="F0F4E8", reichweite=13.0, staerke=1.2, art="tag")],
        merk=[dict(name="Ausgang", pos=ausgang)] + [dict(name="Fackel", pos=q) for q in flammen],
        hinweis="K1-132: Lampen im Kampf aus daten/hoehlenlicht.json")
    with open(os.path.join(out_dir, "hoehle-info-eingang.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(info, f, indent=1)
    print("HOEHLE eingang Dreiecke", dreiecke, "Stoffe", info["stoffe"], "Ausgang", ausgang, "Flammen", flammen)
