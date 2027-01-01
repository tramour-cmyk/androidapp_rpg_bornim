"""K1-132: Kampfort 'hoehle:gang' (Stollen mit Balkentor) in der Machart von Graks Halle und Kroggs Lager.

Aufruf ueber kampfort_hoehle.py (SPOT=gang). Die Bausteine (Platten, Felsen, Wandbloecke) kommen aus kampfort_hoehle_halle.py,
hier stehen nur die Masse des Gangs. Raum: a = zu den Gegnern, b = quer nach rechts, Ursprung = Mitte des Kampfs.
Bleibt wie vorher: beide Joche, der Mund und der Gang dahinter, beide Wandfackeln, die haengenden Steinspiesse, enge Waende, die
Ausgaenge (Mund, Rueckweg). Neu: Felsboden mit Platten, ausgeformte Waende rundum ohne Loch, drei Felsen als Deckung:
  hoch (2,0 m, versteck) links, zwei halbhohe (1,1 m) rechts und hinten links; gemessen von tests/kampfort_vermessen.gd.
"""
import json
import math
import os
import random

import bpy
from mathutils import Vector

import kampfort_hoehle_halle as _h
import kampfort_hoehle_lager as _lg

ss, fbm, ridged_fbm, mixc, fight = _lg.ss, _lg.fbm, _lg.ridged_fbm, _lg.mixc, _lg.fight

LAENGE, BREITE = 8.0, 5.45      # Wandellipse um die Kampfmitte (hinten, quer)
AUSSEN = 17.5                   # dunkle Hoehle hinter den Felsbaenken, damit keine Ansicht ins Leere sieht
HOCH = 9.0

# Felsen im Feld: Name, a, b, rx, ry, Hoehe, Keim, Drehung, Art
FELSEN = [
    ("hoch_links", -0.55, -2.75, 0.64, 0.54, 2.00, 5101, 0.35, "monolith"),
    ("halb_rechts", 1.05, 2.65, 0.62, 0.50, 1.12, 4103, -0.40, "boulder"),
    ("halb_hinten", 1.95, -3.25, 0.56, 0.46, 1.06, 4104, 0.70, "boulder"),
]
NASS = [(0.6, -1.9, 1.0, 0.7), (-3.4, 2.9, 1.1, 0.7), (4.2, 2.2, 1.0, 0.8), (-4.9, -2.3, 1.0, 0.8)]

# Joche (wie bisher): Pfosten unten (a, b) und Hoehe der Querhoelzer
JOCHE = [(((5.149, -3.703), (6.461, -1.229)), 2.65), (((4.039, -3.341), (5.538, -0.513)), 3.65)]
# Mund in der Rueckwand: Mitte an der Wand, Richtung in den Gang, quer nach rechts
MUND = (6.82, -3.005)
TIEF = (0.8785, -0.4777)
QUER = (0.4777, 0.8785)
MUND_HALB, MUND_HOCH = 1.25, 2.55
GANG_L = 7.0
WANDFACKELN = [(-68.0, 2.40), (-7.0, 2.30)]      # Grad, Hoehe

# Felsbaenke vorn: wo die Seitenwaende aufhoeren, damit die Kamera hineinsieht; zur Gruppe hin enger (Rueckweg bleibt so breit wie bisher)
BANK_LINKS = [(1.4, -5.75), (-0.6, -5.65), (-2.4, -5.45), (-4.2, -5.0), (-5.6, -3.9), (-6.5, -2.45), (-7.1, -1.75), (-8.2, -1.6), (-9.6, -1.75), (-11.5, -2.4)]
BANK_RECHTS = [(6.6, 3.6), (5.3, 4.75), (3.6, 5.25), (1.6, 5.45), (-0.6, 5.5), (-2.6, 5.3), (-4.4, 4.85), (-5.7, 3.75), (-6.5, 2.4), (-7.1, 1.7), (-8.2, 1.55), (-9.6, 1.75), (-11.5, 2.4)]


def _mund_lage(a, b):
    """(Tiefe in den Gang, quer nach rechts) eines Punkts, vom Mund aus"""
    da, db = a - MUND[0], b - MUND[1]
    return da * TIEF[0] + db * TIEF[1], da * QUER[0] + db * QUER[1]


def shell_r(ang):
    g = math.degrees(ang)
    eng = LAENGE * BREITE / math.hypot(BREITE * math.cos(ang), LAENGE * math.sin(ang))
    eng += 0.45 * (fbm(math.cos(ang) * 2.3 + 5.0, math.sin(ang) * 2.3, 211, 2) - 0.5) * (1.0 - _nah_mund_w(ang))
    weit = AUSSEN + 0.7 * (fbm(math.cos(ang) * 2.4 + 2.7, math.sin(ang) * 2.4, 212, 2) - 0.5)
    w = max(ss(-80.0, -112.0, g), ss(16.0, 46.0, g))
    return eng * (1.0 - w) + weit * w


def _nah_mund_w(ang):
    g = math.degrees(ang) - math.degrees(math.atan2(MUND[1], MUND[0]))
    return 1.0 - ss(13.0, 21.0, abs(g))


def wall_dist(a, b):
    return shell_r(math.atan2(b, a)) - math.hypot(a, b)


def wand_punkt(ang, u):
    g = math.degrees(ang)
    weit = max(ss(-80.0, -112.0, g), ss(16.0, 46.0, g))
    z = (HOCH + 3.2 * weit) * (1.0 - (1.0 - u) ** 1.5)
    zw = z + 0.5 * (fbm(math.cos(ang) * 3.4, math.sin(ang) * 3.4, 144, 3) - 0.5)
    ruhig = _nah_mund_w(ang) * (1.0 - ss(2.9, 4.0, z))      # um den Mund glatt, sonst klafft die Kante des Gangs
    grob = 1.0 + 2.6 * weit      # die ferne Wand braucht grobe Massen, sonst wirkt sie gemauert
    schicht = (0.24 * math.sin(zw * 1.5) + 0.13 * math.sin(zw * 3.1 + 0.6)) * (1.0 + 0.8 * weit)
    zacken = (ridged_fbm(math.cos(ang) * 5.2 + 1.4, z * 0.42 + math.sin(ang) * 2.6, 111, 3) - 0.44) * 0.62
    fein = (fbm(ang * 9.0, z * 0.9, 119, 2) - 0.5) * 0.16
    zacken *= grob
    fuss = (1.0 - ss(0.0, 0.16, u)) ** 1.5 * (0.35 + 0.45 * fbm(math.cos(ang) * 5.0, math.sin(ang) * 5.0, 177, 3))
    decke = ss(0.55, 1.0, u) ** 1.25
    rein = (schicht + zacken + fein + fuss) * (1.0 - ruhig) * (1.0 - decke)
    r = shell_r(ang) - rein
    p = fight(r * math.cos(ang), r * math.sin(ang), z if u > 0.02 else -0.35)
    return p.lerp(fight(-2.2, 0.0, HOCH + 4.2), decke * 0.95)


def _weg_abstand(a, b, weg):
    best = 99.0
    for (ax, ay), (bx, by) in zip(weg, weg[1:]):
        dx, dy = bx - ax, by - ay
        t = max(0.0, min(1.0, ((a - ax) * dx + (b - ay) * dy) / (dx * dx + dy * dy)))
        best = min(best, math.hypot(a - ax - t * dx, b - ay - t * dy))
    return best


def _flach(a, b):
    """0 in der Kampfbahn und auf allen Startplaetzen, 1 weit draussen"""
    return ss(0.0, 1.0, max((abs(a) - 6.6) / 1.6, (abs(b) - 4.5) / 1.3))


def boden_z(a, b):
    st, rand, _ = _h.steine_ab(a, b)
    unter = 0.0
    for _n, fa, fb, rx, ry, *_r in FELSEN:
        rr = max(rx, ry) + 0.35
        unter = max(unter, 1.0 - ss(rr * 0.7, rr * 1.15, math.hypot(a - fa, b - fb)))
    ruhe = 1.0
    for sa, sb in ((-3.2, 0.35), (-3.2, -0.9), (-3.2, 0.9), (3.1, 0.0), (3.1, 1.2), (3.65, -1.65)):
        ruhe = min(ruhe, 1.0 - 0.55 * (1.0 - ss(0.30, 0.80, math.hypot(a - sa, b - sb))))
    z = (0.007 * (fbm(a * 0.8, b * 0.8, 121, 3) - 0.5) - 0.013 * (1.0 - ss(0.03, 0.14, rand)) + 0.008 * (st - 0.45)) * ruhe * (1.0 - 0.75 * unter)
    z = max(-0.022, min(-0.002, z - 0.008 * (1.0 - unter)))
    f = _flach(a, b)
    z += f * (0.20 * (fbm(a * 0.4, b * 0.4, 122, 3) - 0.46) + 0.10 * (fbm(a * 1.1, b * 1.1, 123, 3) - 0.5) + 0.03 * (st - 0.4))
    t, q = _mund_lage(a, b)
    if t > -2.0 and abs(q) < 2.6:      # im Mund fast eben, damit der Weg hineinfuehrt
        z *= 1.0 - ss(2.6, 1.5, abs(q)) * ss(-2.0, -0.8, t)
    return z


# Die Bausteine der Halle rechnen mit ihren eigenen Massen; hier gelten die des Gangs (je Ort ein eigener Lauf von Blender)
_h.shell_r, _h.boden_z, _h.wall_dist = shell_r, boden_z, wall_dist
_h.DAMP_SPOTS, _h.TACTICAL_ROCKS = NASS, FELSEN
_h.FIRE_POS_A, _h.FIRE_POS_B = 99.0, 99.0        # kein Feuer, kein Russ am Boden


def felsbank(buf, weg, hoch, keim):
    """Gewachsene Felsbank am Rand: innen steil, oben gebrochen, nach aussen auslaufend"""
    pts = []
    for i in range(len(weg) - 1):
        n = max(2, int(math.dist(weg[i], weg[i + 1]) / 0.32))
        pts += [(weg[i][0] + (weg[i + 1][0] - weg[i][0]) * k / n, weg[i][1] + (weg[i + 1][1] - weg[i][1]) * k / n) for k in range(n)]
    pts.append(weg[-1])
    quer = [(-0.34, -0.25), (-0.20, 0.34), (-0.10, 0.72), (0.06, 1.0), (0.42, 0.93), (0.85, 1.05), (1.25, 0.62), (1.9, 0.34), (2.9, -0.35)]
    rows = [[] for _ in quer]
    for i, (a, b) in enumerate(pts):
        a0, b0 = pts[max(0, i - 2)]
        a1, b1 = pts[min(len(pts) - 1, i + 2)]
        l = math.hypot(a1 - a0, b1 - b0)
        na, nb = -(b1 - b0) / l, (a1 - a0) / l
        if na * a + nb * b < 0:
            na, nb = -na, -nb
        h = hoch * (0.62 + 0.75 * fbm(a * 0.75, b * 0.75, keim, 3))
        for k, (d, t) in enumerate(quer):
            zacke = 0.55 * (ridged_fbm(a * 0.9 + k * 0.37, b * 0.9 + t, keim + 3, 3) - 0.45)
            dd = d + zacke * (1.0 if 0 < k < len(quer) - 1 else 0.3)
            z = t * h * (1.0 + 0.35 * zacke) if t > 0 else t
            rows[k].append(fight(a + na * dd, b + nb * dd, z))
    innen_rechts = pts[len(pts) // 2][1] > 0
    buf.add_grid(rows, _h.rock_col_fn(0.40, 0.66, wall_ao=True, moss_base=True), smooth=False, alpha=1.0, mat="feldstein", tag="bank", flip=innen_rechts)


def gang_hinter_mund(buf):
    """Der Gang verliert sich im Dunkel und biegt nach rechts ab"""
    def punkt(d, th):
        k = max(0.0, d) / GANG_L
        w = 1.95 * (1.0 - 0.30 * k)
        h = 3.3 * (1.0 - 0.25 * k)
        rau = 1.0 + 0.16 * (ridged_fbm(d * 0.8 + 3.0, th * 1.7, 41, 3) - 0.45) * ss(0.0, 0.8, d)
        q = -math.cos(th) * w * rau + 2.6 * k * k
        return fight(MUND[0] + TIEF[0] * d + QUER[0] * q, MUND[1] + TIEF[1] * d + QUER[1] * q, -0.12 + math.sin(th) * h * rau)

    def dunkler(fn):
        def col(p, n):
            d, _q = _mund_lage(p.x, -p.y)
            k = 1.0 - 0.86 * ss(0.3, GANG_L * 0.85, d)
            c = fn(p, n)
            return (c[0] * k, c[1] * k, c[2] * k)
        return col
    tiefen = [-0.12 + (GANG_L + 0.12) * i / 16 for i in range(17)]
    bogen = [[punkt(d, math.pi * j / 20) for j in range(21)] for d in tiefen]
    buf.add_grid(bogen, dunkler(_h.rock_col_fn(0.38, 0.62, wall_ao=True)), smooth=True, alpha=1.0, mat="feldstein", tag="gang")
    ende = bogen[-1]
    buf.add_face([p + Vector((0, 0, -0.2 if j in (0, 20) else 0.0)) for j, p in enumerate(ende)], (0.01, 0.01, 0.01), mat="dunkel", tag="dunkel")
    boden = [[r[0].lerp(r[-1], t) + Vector((0, 0, 0.10 + 0.04 * (fbm(i * 0.7, t * 4.0, 43, 2) - 0.5))) for t in (0, 0.2, 0.4, 0.6, 0.8, 1.0)] for i, r in enumerate(bogen)]
    buf.add_grid(boden, dunkler(lambda p, n: (0.62, 0.58, 0.54)), smooth=True, alpha=1.0, mat="erde", tag="gang")


def holz(grund):
    def col(p, n):
        v = 0.72 + 0.28 * max(0.0, n.z) + 0.22 * (fbm(p.x * 5.0 + p.y * 3.0, p.z * 1.2, 61, 3) - 0.5)
        return tuple(min(1.0, c * v) for c in grund)
    return col


def joche(buf):
    for (links, rechts), hoch in JOCHE:
        l, r = Vector((links[0], -links[1], 0.0)), Vector((rechts[0], -rechts[1], 0.0))
        s = (r - l).normalized()
        for k, f in enumerate((l, r)):
            _lg.add_tube(buf, f + Vector((0, 0, -0.15)), f + Vector((0, 0, hoch)), 0.165, 0.14, 9, holz((0.98, 0.90, 0.80)), "balken", "joch",
                         rings=1, wobble=0.10, seed=int(hoch * 100) + k)      # ein Stueck: so misst kampfort_vermessen die ganze Hoehe
            innen = s if k == 0 else -s      # Strebe, wie gezimmert
            _lg.add_tube(buf, f + Vector((0, 0, hoch - 0.62)) + innen * 0.08, f + Vector((0, 0, hoch - 0.02)) + innen * 0.62, 0.065, 0.06, 7,
                         holz((0.86, 0.78, 0.68)), "balken", "joch", rings=2)
        _lg.add_tube(buf, l - s * 0.38 + Vector((0, 0, hoch + 0.12)), r + s * 0.38 + Vector((0, 0, hoch + 0.10)), 0.175, 0.165, 9,
                     holz((0.92, 0.84, 0.74)), "balken", "joch", rings=6, wobble=0.014, seed=int(hoch * 10))


def baue(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    tex = os.path.join(out_dir, "tex_gang")
    _h.generate_halle_textures(tex)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mats = _h.make_halle_materials(tex)
    dunkel = bpy.data.materials.new("dunkel")
    dunkel.use_nodes = True
    mats["dunkel"] = dunkel
    buf = _lg.MeshBuf("Hoehle")
    fels = lambda lo, hi: _h.rock_col_fn(lo, hi, wall_ao=True, moss_base=True)

    # 1. Waende rundum, fein am Mund; das Loch liegt vor dem etwas breiteren Gang
    grad, g = [], -180.0
    while g < 180.0:
        grad.append(g)
        g += 0.8 if -42.0 <= g < -6.0 else (2.0 if -100.0 <= g < 46.0 else 3.0)
    u_n = [0.0] + [0.035 + 0.965 * i / 43.0 for i in range(44)]
    rows = [[wand_punkt(math.radians(w), u) for w in grad] for u in u_n]
    schale = [p for r in rows for p in r]
    n0 = len(buf.F)
    hell = fels(0.36, 0.62)

    def wandfarbe(p, n):
        k = 1.0 - 0.45 * ss(8.5, 14.0, math.hypot(p.x, p.y))      # fern dunkler: Tiefe statt Wand
        return tuple(c * k for c in hell(p, n))
    buf.add_grid(rows, wandfarbe, smooth=True, alpha=1.0, mat="feldstein", tag="wand", closed_u=True)
    behalten = []
    for fi in range(n0, len(buf.F)):
        m = sum((buf.V[v] for v in buf.F[fi]), Vector()) / len(buf.F[fi])
        t, q = _mund_lage(m.x, -m.y)
        loch = (q / MUND_HALB) ** 2 + (max(0.0, m.z - 0.9) / (MUND_HOCH - 0.9)) ** 2 < 1.0 + 0.25 * (fbm(q * 2.0, m.z * 2.0, 31, 2) - 0.5)
        behalten.append(not (loch and t > -1.6 and m.z < MUND_HOCH + 0.4))
    for liste in (buf.F, buf.C, buf.UV, buf.M, buf.S, buf.T):
        liste[n0:] = [x for x, ja in zip(liste[n0:], behalten) if ja]
    print("GANG Loch fuer den Mund: %d Flaechen" % behalten.count(False))
    assert behalten.count(False) > 20
    oben = fight(-2.2, 0.0, HOCH + 4.3)
    for j in range(len(grad)):
        buf.add_face([rows[-1][j], rows[-1][(j + 1) % len(grad)], oben], _h.rock_col_fn(0.34, 0.5, wall_ao=False), smooth=True, mat="feldstein", tag="decke")
    gang_hinter_mund(buf)

    # 2. Boden
    def stuetzen(teile):
        return sorted({round(lo + (hi - lo) * i / n, 3) for lo, hi, n in teile for i in range(n + 1)})
    a_w = stuetzen([(-19.0, -7.5, 9), (-7.5, 7.5, 50), (7.5, 19.0, 8)])
    b_w = stuetzen([(-19.0, -6.0, 9), (-6.0, 6.0, 42), (6.0, 19.0, 9)])
    buf.add_grid([[fight(a, b, boden_z(a, b)) for b in b_w] for a in a_w], _h.floor_col_fn, smooth=True, alpha=1.0, mat="erde", tag="boden")

    # 3. Wandbloecke und Felsbaenke
    for w, zb, zt, br, aus, neig, keim in [
        (-79.0, -0.35, 3.4, 2.0, 0.55, 0.06, 1701), (-57.0, -0.35, 4.6, 2.1, 0.60, -0.05, 1702), (-46.0, 2.9, 6.4, 2.2, 0.55, 0.08, 1703),
        (-34.5, 3.9, 7.0, 2.6, 0.40, -0.06, 1704), (-19.0, 3.7, 6.6, 2.6, 0.45, 0.05, 1705), (2.0, -0.35, 3.0, 2.0, 0.55, -0.07, 1706),
        (11.0, 2.2, 6.0, 2.4, 0.60, 0.06, 1707), (22.0, -0.35, 4.2, 2.6, 0.70, 0.05, 1708), (38.0, -0.35, 4.6, 3.4, 0.9, -0.06, 1709)]:
        _h.add_wall_block(buf, math.radians(w), zb, zt, br, aus, tilt=neig, seed=keim, col_fn=fels(0.38, 0.66), alpha=1.0)
    felsbank(buf, BANK_LINKS, 1.25, 301)
    felsbank(buf, BANK_RECHTS, 1.05, 302)
    # draussen im Dunkel: Saeulen und Brocken, damit gedreht keine leere Ebene hinter den Baenken liegt
    for ca, cb, r, keim in [(-3.5, -10.8, 0.72, 2101), (2.6, -11.6, 0.66, 2102), (-8.6, -8.2, 0.60, 2103), (3.8, 11.2, 0.72, 2104), (-3.0, 11.8, 0.66, 2105), (-9.5, 8.2, 0.62, 2106)]:
        _h.add_halle_column(buf, ca, cb, r, HOCH * 1.45, seed=keim, col_fn=fels(0.44, 0.72))
    rl = random.Random(13207)
    for i in range(26):
        w, r = rl.uniform(0, 2 * math.pi), rl.uniform(8.5, 15.0)
        a, b = r * math.cos(w), r * math.sin(w)
        if wall_dist(a, b) < 0.8 or min(_weg_abstand(a, b, BANK_LINKS), _weg_abstand(a, b, BANK_RECHTS)) < 1.6 or (a < -7.0 and abs(b) < 2.6):
            continue
        g_ = rl.uniform(0.35, 0.95)
        _lg.add_faceted_rock(buf, fight(a, b, boden_z(a, b) + g_ * 0.25), g_, g_ * 0.8, g_ * 0.7, seed=3100 + i, rot_z=w, sub=2, col_fn=fels(0.38, 0.64), alpha=0.0)

    # 4. Platten
    def toene(i, dm, weich):
        ton = mixc((0.92, 0.87, 0.81), (0.99, 0.93, 0.86), (i % 7) / 6.0)
        if weich:
            return [_h.slab_col_fn(lo, hi, tint=ton, damp=dm * 0.72) for lo, hi in ((0.52, 0.76), (0.40, 0.58), (0.26, 0.42))]
        return [_h.slab_col_fn(lo, hi, tint=ton, damp=dm * 0.72) for lo, hi in ((0.56, 0.82), (0.28, 0.44), (0.22, 0.36))]
    for i, (a, b, rx, ry, h, rz, sp, n, sp_b, keim) in enumerate([
        (-3.55, 0.25, 1.40, 1.02, 0.0098, 0.25, 0.70, 3, 0.050, 2601), (-1.55, 1.25, 1.30, 0.92, 0.0106, -0.40, 1.15, 2, 0.055, 2602),
        (0.35, -0.55, 1.46, 1.02, 0.0100, 0.52, -0.50, 3, 0.052, 2603), (2.35, 0.75, 1.34, 0.98, 0.0098, -0.25, 1.25, 3, 0.046, 2604),
        (-2.45, -1.75, 1.22, 0.80, 0.0104, 0.60, -0.80, 2, 0.060, 2605), (4.35, -0.95, 1.22, 0.84, 0.0096, 0.30, 0.90, 2, 0.046, 2606),
        (-5.35, 0.75, 1.16, 0.86, 0.0092, -0.35, 0.45, 2, 0.046, 2607), (4.55, 1.95, 1.10, 0.80, 0.0094, 0.75, 0.30, 2, 0.048, 2608),
        (-3.95, 2.55, 1.05, 0.72, 0.0096, 0.15, 1.00, 2, 0.050, 2609), (-4.60, -2.35, 1.04, 0.74, 0.0096, -0.55, 0.60, 2, 0.050, 2610)]):
        cfn, rfn, kfn = toene(i, _h.damp_mask(a, b), i % 3 == 0)
        _h.add_cracked_slab(buf, a, b, rx, ry, h, sink_depth=0.048, rot_z=rz, split_ang=sp, pieces=n, gap=sp_b, seed=keim,
                            col_fn=cfn, rim_col_fn=rfn, crack_rim_fn=kfn, tag="platte", segs=11, bevel_ratio=0.86)
    klein = [(-0.15, 2.75, 0.62, 0.38), (2.30, -1.70, 0.72, 0.44), (0.75, 1.05, 0.44, 0.27), (-1.55, -0.45, 0.52, 0.30), (-0.45, 0.35, 0.34, 0.22),
             (3.35, 2.70, 0.60, 0.36), (1.55, 1.95, 0.40, 0.24), (-2.35, 0.95, 0.30, 0.20), (-4.55, -0.85, 0.50, 0.32), (-2.55, 3.75, 0.66, 0.40),
             (0.65, 3.95, 0.72, 0.42), (-2.05, -3.55, 0.70, 0.42), (0.75, -4.15, 0.62, 0.38), (3.05, -2.75, 0.44, 0.28), (5.75, 0.55, 0.58, 0.36),
             (5.55, -2.05, 0.66, 0.42), (6.35, -2.75, 0.58, 0.38), (-6.55, -0.45, 0.66, 0.44), (1.40, 0.15, 0.24, 0.16), (-3.15, -0.95, 0.30, 0.19),
             # Streifen am Rand: gedreht liegt er vorn im Bild
             (2.15, 4.25, 0.78, 0.46), (-0.75, 4.55, 0.74, 0.44), (-3.75, 3.85, 0.62, 0.40), (3.70, 3.95, 0.60, 0.38),
             (-0.55, -4.25, 0.72, 0.42), (2.35, -4.25, 0.64, 0.36), (-3.45, -3.65, 0.72, 0.44), (5.95, 2.10, 0.62, 0.38)]
    for i, (a, b, rx, ry) in enumerate(klein):
        cfn, rfn, _k = toene(i + 2, _h.damp_mask(a, b), i % 4 == 0)
        _h.add_flagstone_plate(buf, a, b, rx, ry, 0.0100, sink_depth=0.048, rot_z=rl.uniform(-1.5, 1.5), tilt_a=rl.uniform(-0.003, 0.003),
                               tilt_b=rl.uniform(-0.003, 0.003), seed=2700 + i, col_fn=cfn, rim_col_fn=rfn, tag="platte", segs=6 + i % 4, bevel_ratio=0.86)

    # 5. Deckung
    for _n, a, b, rx, ry, h, keim, rz, art in FELSEN:
        if art == "monolith":
            _h.add_tactical_monolith(buf, a, b, rx, ry, h, seed=keim, rot_z=rz, col_fn=_h.monolith_col_fn())
        else:
            _h.add_tactical_boulder(buf, a, b, rx, ry, h, seed=keim, rot_z=rz, col_fn=fels(0.50, 0.80))

    # 6. Splitt: um die Felsen, in den Fugen, am Fuss der Waende
    nester = [(a, b, 0.95, 22) for _n, a, b, *_r in FELSEN] + [(-4.0, 1.5, 0.9, 16), (-0.9, 0.4, 0.9, 16), (2.9, -0.6, 0.9, 16), (-2.6, 4.2, 1.0, 22),
              (2.6, 4.3, 1.0, 22), (-2.4, -4.3, 1.0, 24), (3.0, -4.3, 0.8, 20), (5.9, 1.6, 0.9, 20), (5.6, -2.4, 0.8, 16)]
    k = 0
    for na, nb, streu, zahl in nester:
        for _ in range(zahl):
            k += 1
            a, b = na + rl.gauss(0, streu * 0.5), nb + rl.gauss(0, streu * 0.5)
            if any(math.hypot(a - sa, b - sb) < 0.75 for sa, sb in ((-3.2, 0.35), (-3.2, -0.9), (-3.2, 0.9), (3.1, 0.0), (3.1, 1.2), (3.65, -1.65),
                                                                     (-4.5, -0.1), (-4.5, 1.3), (-5.1, 0.35), (4.9, -1.2), (4.9, 1.2), (5.3, 2.4))):
                continue
            if any(math.hypot(a - fa, b - fb) < max(rx, ry) * 0.75 for _n, fa, fb, rx, ry, *_r in FELSEN) or wall_dist(a, b) < 0.1:
                continue
            innen = abs(a) < 5.4 and abs(b) < 3.9
            rx = rl.uniform(0.045, 0.13) * (0.85 if innen else 1.25)
            rz = min(0.009, rx * 0.19) if innen else rx * rl.uniform(0.30, 0.55)
            buf._cur_m = "boden"
            n1 = len(buf.M)
            _lg.add_pebble_chip(buf, fight(a, b, boden_z(a, b) + rz * 0.17), rx, rx * rl.uniform(0.68, 0.96), rz, seed=2000 + k, rot_z=rl.uniform(0, 6.28),
                                col_fn=_h.rock_col_fn(0.46, 0.72, wall_ao=False), alpha=0.0, tag="geroell")
            buf.M[n1:] = ["boden"] * (len(buf.M) - n1)      # feldstein wird beim Drehen weggeschnitten
            buf._cur_m = "feldstein"

    # 7. Joche, Wandfackeln, haengende Steinspiesse
    joche(buf)
    fackeln = []
    for w, hoch in WANDFACKELN:
        ang = math.radians(w)
        u = min((i / 400.0 for i in range(8, 300)), key=lambda x: abs(wand_punkt(ang, x).z - hoch))
        p = wand_punkt(ang, u)
        q = _h.add_wall_torch(buf, p.x, -p.y, p.z, ang_in(p))
        fackeln.append([round(q.x, 3), round(q.z, 3), round(-q.y, 3)])
    for i, (a, b, r, spitze) in enumerate([      # Lage, Dicke, Hoehe der Spitze: haengen sichtbar ueber und neben dem Tor
        (4.9, -4.2, 0.27, 4.35), (4.2, -4.3, 0.19, 5.0), (5.7, -2.9, 0.20, 4.75), (5.9, -1.9, 0.15, 5.1), (6.0, -0.2, 0.28, 4.3), (6.3, 0.6, 0.21, 4.9),
        (5.5, 0.5, 0.16, 5.2), (3.2, -4.5, 0.24, 4.6), (2.2, -4.6, 0.17, 5.1), (0.6, -4.7, 0.26, 4.7), (-1.0, -4.8, 0.19, 5.2), (5.8, 2.0, 0.24, 4.7), (4.4, 3.4, 0.21, 5.0)]):
        anker = max(6.6, min(_lg.find_ceiling_anchor_z([p for p in schale if p.z > 4.5], a, b, fallback_z=7.4), 8.2)) + 0.8
        _lg.add_stalactite_natural(buf, fight(a, b, anker), r, anker - spitze, seed=3350 + i, col_fn=_h.rock_col_fn(0.42, 0.70, wall_ao=True),
                                   alpha=1.0, segs=9, rings=6, flare_mul=0.9)

    # Pruefung: Kampfbahn hoechstens 12,5 mm ueber Null, ausser den Felsen nichts auf den Plaetzen
    oben_z = max(buf.V[v].z for fi, f in enumerate(buf.F) if buf.T[fi] in ("boden", "platte", "geroell") for v in f if abs(buf.V[v].x) < 5.2 and abs(buf.V[v].y) < 3.55)
    print("GANG Kampfbahn hoechstens %.1f mm" % (oben_z * 1000))
    assert oben_z <= 0.0125
    fremd = {buf.T[fi] for fi, f in enumerate(buf.F) for v in f if abs(buf.V[v].x) < 3.9 and abs(buf.V[v].y) < 3.5 and 0.03 < buf.V[v].z < 3.0} - {"hindernis", "joch"}
    assert not fremd, fremd

    ob = buf.build_object(mats)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=os.path.join(out_dir, "kampfort-hoehle-gang.glb"), export_format="GLB", use_selection=True,
                              export_vertex_color="ACTIVE", export_yup=True, export_image_format="AUTO")
    dreiecke = sum(len(f) - 2 for f in buf.F)
    info = dict(
        ort="gang", dreiecke=dreiecke, stoffe=sorted(set(buf.M)),
        lampen=[dict(pos=[p[0], round(p[1] + 0.35, 3), p[2]], farbe="FFA050", reichweite=9.0, staerke=1.6, art="fackel") for p in fackeln] +
               [dict(pos=[0.5, 4.0, 0.0], farbe="FFB070", reichweite=8.5, staerke=0.55, art="kampf")],
        merk=[dict(name="Fackel", pos=p) for p in fackeln],
        hinweis="K1-132: Lampen im Kampf aus daten/hoehlenlicht.json")
    with open(os.path.join(out_dir, "hoehle-info-gang.json"), "w", encoding="utf-8") as f:
        json.dump(info, f, indent=1)
    print("HOEHLE gang Dreiecke", dreiecke, "Stoffe", info["stoffe"], "Wandfackeln", fackeln)


def ang_in(p):
    """Richtung von der Wand in den Gang"""
    return math.atan2(-p.y, -p.x)
