# 348.7 (Jerry): der Kampfort im Wald (Lichtung) für Godot, nach dem alten ForestCam.kt: Lichtung mit Weg (18° nach rechts,
# 1,7 m breit, leicht geschwungen), Waldrand etwa 7 m hinter den Gegnern (Eichen, Buchen, Fichten, Büsche, Farne), dahinter
# dichter Wald, vorn links eine nahe Eiche als Rahmen. Formen der Bäume wie tools/blender348/v3/dorf.py tree() (Tom),
# Texturen aus tex.py (rinde, laub, gras, erde). Ausgabe:
#   kampfort-wald.glb   Bäume, Büsche, Steine (Meter; Rahmen der Kampflinie: Blender +X = zu den Gegnern, -Y = quer nach rechts;
#                       Ursprung = Mitte des Kampfs; in Godot um 60° gedreht, siehe kampfort.gd _setup_world)
#   wald-maske.png      Bodenmaske wie boden-maske.png (R Erde/Weg, G Steine, B Schatten, A Sonnentupfen), 140 m, 10 px je m
#   wald-info.json      Maskengröße, Lage, Zahl der Dreiecke
#   493: mit SPOT=<ort> je Kampfort im Wald dieselben Dateien mit „-<ort>“ (siehe SPOT unten)
# Aufruf: OUT=<ordner> python -I kampfort_wald.py   (vorher tex.py mit demselben OUT)
import bpy, bmesh, math, os, json, random
import numpy as np
from mathutils import Vector
from PIL import Image, ImageFilter

OUT = os.environ.get('OUT', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'out'))
os.makedirs(OUT, exist_ok=True)
TEX = os.path.join(OUT, 'tex')
rnd = random.Random(348)

# Kamera wie kampfort.gd (FightCamera.kt): Blick aus etwa 15 m, Kampflinie 30° nach rechts; in diesem Rahmen steht sie bei
# (-0,866·d0, -0,5·d0) und blickt nach (0,866, 0,5). Sichtfeld etwa ±0,2 je Meter Entfernung, Boden ab etwa 10 m sichtbar.
D0 = 15.0
CAM = Vector((-0.866 * D0, -0.5 * D0, 0)); VIEW = Vector((0.866, 0.5, 0)); SIDE = Vector((0.5, -0.866, 0))
def view(p): d = Vector((p.x, p.y, 0)) - CAM; return d.dot(VIEW), d.dot(SIDE)     # Entfernung, seitlich (+ rechts)
def from_view(fwd, lat): return CAM + VIEW * fwd + SIDE * lat

def lin(h):
    c = [((h >> s) & 255) / 255.0 for s in (16, 8, 0)]
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)
def mixc(a, b, t): t = min(1.0, max(0.0, t)); return tuple(x + (y - x) * t for x, y in zip(a, b))
def ss(a, b, x): t = min(1.0, max(0.0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
def h1(x, y, s=0):
    n = math.sin(x * 127.1 + y * 311.7 + s * 74.7) * 43758.5453; return n - math.floor(n)
def tone(c, p, s):
    """je Baum heller oder dunkler, kühler oder wärmer (Prüfer Runde 4: Wald oben flach, Streuung 15 gegen 25, gelbstichig)"""
    v = 0.65 + 0.6 * h1(p.x, p.y, s); b = 1.2 + 0.3 * h1(p.y, p.x, s + 1)
    return (c[0] * v, c[1] * v, c[2] * v * b)

# ---------------------------------------------------------------- der Weg: Mittellinie in Sichtkoordinaten, durch die Lichtung
# 18° nach rechts gegen die Blickrichtung, leicht geschwungen (ForestCam.kt); unter den Kämpfern hindurch
PATH = []
for k in range(0, 121):
    fwd = -5 + k * 0.75
    lat = (fwd - D0) * math.tan(math.radians(18)) * 0.55 + 1.1 * math.sin((fwd - D0) * 0.11) - 0.4 \
        + 0.45 * math.sin((fwd - D0) * 0.31 + 0.8) + 0.18 * math.sin((fwd - D0) * 0.83 + 2.1)     # Chef 19:05: „keine schnurgeraden Wege“
    PATH.append(from_view(fwd, lat))
def path_dist(p):
    return min((Vector((p.x, p.y, 0)) - q).length for q in PATH[::2])
PATH_W = 1.7

# ---------------------------------------------------------------- Netze: Eckfarbe (Tönung, wie dorf.py), UV je Textur
SCALE = dict(rinde=1.2, laub=1.6, feldstein=1.0)
class Part:
    def __init__(self): self.V = []; self.F = []; self.C = []; self.UV = []; self.M = []; self.S = []     # S: Fläche glatt
P = Part()
CUR = ['rinde']
def proj_uv(p, n, m):
    s = SCALE.get(m.replace('_fern', ''), 1.0)
    if abs(n.z) > 0.8: return (p.x / s, p.y / s)
    if abs(n.x) > abs(n.y): return (p.y / s, p.z / s)
    return (p.x / s, p.z / s)
def add_face(pts, col, uvs=None):
    n0 = len(P.V); P.V += pts; P.F.append(tuple(range(n0, n0 + len(pts))))
    nrm = (pts[1] - pts[0]).cross(pts[-1] - pts[0]); nrm = nrm.normalized() if nrm.length > 1e-9 else Vector((0, 0, 1))
    P.C += [col(p, nrm) if callable(col) else col for p in pts]
    P.UV.append(uvs or [proj_uv(p, nrm, CUR[0]) for p in pts]); P.M.append(CUR[0]); P.S.append(False)
def cylinder(base, r, h, n, col, r2=None, lean=Vector((0, 0, 0))):
    r2 = r if r2 is None else r2; s = SCALE.get(CUR[0].replace('_fern', ''), 1.0); circ = 2 * math.pi * r
    for k in range(n):
        a0 = 2 * math.pi * k / n; a1 = 2 * math.pi * (k + 1) / n
        p0 = base + Vector((math.cos(a0) * r, math.sin(a0) * r, 0)); p1 = base + Vector((math.cos(a1) * r, math.sin(a1) * r, 0))
        q0 = base + lean + Vector((math.cos(a0) * r2, math.sin(a0) * r2, h)); q1 = base + lean + Vector((math.cos(a1) * r2, math.sin(a1) * r2, h))
        u0, u1 = circ * k / n / s, circ * (k + 1) / n / s
        add_face([p0, p1, q1, q0], col, [(0, u0), (0, u1), (h / s, u1), (h / s, u0)])
def blob(c, r, col, sub=2, squash=1.0, seed=0, bump=0.22):
    """Ballen mit geteilten Ecken und glatter Schattierung (Prüfer Stand 9: Kronen „zerknülltes Papier“, flache Facetten)"""
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0)
    for v in bm.verts:
        k = 1 + bump * (h1(v.co.x * 2 + seed, v.co.y * 2 + v.co.z, seed) - 0.5)
        v.co = Vector((v.co.x * r * k, v.co.y * r * k, v.co.z * r * k * squash)) + c
    bm.normal_update()
    n0 = len(P.V)
    for v in bm.verts:
        P.V.append(v.co.copy()); P.C.append(col(v.co, v.normal) if callable(col) else col)
    for f in bm.faces:
        P.F.append(tuple(n0 + v.index for v in f.verts))
        P.UV.append([proj_uv(v.co, f.normal, CUR[0]) for v in f.verts]); P.M.append(CUR[0]); P.S.append(True)
    bm.free()

# Licht kommt wie im Spiel von oben rechts; Tönung nur als Grundhelligkeit, Licht und Tusche macht Godot
def leaf_col(dark, light, cz, r):
    def col(v, n):
        lit = max(0.0, n.x * 0.35 - n.y * 0.45 + n.z * 0.6) * 0.65 + 0.35 * ss(cz - r, cz + r, v.z)
        return mixc(dark, light, lit)
    return col
def bark_col(k):
    return lambda q, n: tuple(x * k * (0.7 + 0.3 * ss(0, 0.6, q.z)) for x in (1.0, 1.0, 1.0))

SHADE = []          # (x, y, r) Schatten unter Kronen für die Maske
def oak(p, size=1.0, far=False, beech=False):
    """Eiche oder Buche: Stamm mit Wurzelanlauf, Krone aus Blattballen (dorf.py tree(), größer: Waldbaum)"""
    h = (4.2 + rnd.uniform(-0.6, 0.8)) * size
    with use('rinde'):
        tint = 1.5 if beech else 1.2       # Prüfer Stand 9: Stämme unsichtbar (dunkel im Kronenschatten)
        cylinder(p, 0.42 * size, 0.5, 9, bark_col(tint), r2=0.3 * size)
        cylinder(p + Vector((0, 0, 0.5)), 0.3 * size, h - 0.5, 8, bark_col(tint), r2=0.18 * size,
                 lean=Vector((rnd.uniform(-0.3, 0.3), rnd.uniform(-0.3, 0.3), 0)))
        for k in range(2):                                         # zwei Äste in die Krone
            a = rnd.uniform(0, 2 * math.pi)
            # kurz und steil, ganz in der Krone (Prüfer Runde 5: schräge Stäbe ragten oben links ins Bild)
            cylinder(p + Vector((0, 0, h * 0.7)), 0.11 * size, 1.2 * size, 5, bark_col(tint), r2=0.05,
                     lean=Vector((math.cos(a) * 0.7, math.sin(a) * 0.7, 0)) * size)
    with use('laub'):
        cen = p + Vector((0, 0, h + 1.7 * size)); R = 2.1 * size
        # Prüfer Lauf 14: Wald oben dunkel (obere 600 px: 22 % fast schwarz, alt 9 %; Lichter 88 gegen 122): Laub heller
        # Unterseite heller (Prüfer Stand 9: schwarze Fläche unter der Krone)
        dark, light = (lin(0x34522A), lin(0xB4D878)) if not beech else (lin(0x3A4E28), lin(0xC4DA80))
        dark, light = tone(dark, p, 3), tone(light, p, 3)
        for k in range(7 if not far else 4):
            a = rnd.uniform(0, 2 * math.pi); d = rnd.uniform(0.8, 1.7) * size if k else 0
            q = cen + Vector((math.cos(a) * d, math.sin(a) * d, rnd.uniform(-0.9, 0.9) * size))
            rr = (rnd.uniform(1.0, 1.4) if k else 1.8) * size
            blob(q, rr, leaf_col(dark, light, cen.z, R), sub=1 if far else 2, squash=0.8, seed=k + int(p.x * 13 + p.y * 7), bump=0.12)
    SHADE.append((p.x + 0.8, p.y + 0.5, 2.6 * size))

def tier(base, rr, hh, n, col, seed):
    """eine Stufe der Fichte: Kegel mit Zweigspitzen (zackiger Rand, Spitzen hängen), damit die Tusche Stufen und Zweige zeichnet"""
    top = base + Vector((0, 0, hh))
    rim = []
    for k in range(2 * n):
        a = math.pi * k / n + seed
        tipk = k % 2 == 0
        r = rr * ((1.0 + 0.12 * (h1(k, seed) - 0.5)) if tipk else 0.62)
        rim.append(base + Vector((math.cos(a) * r, math.sin(a) * r, -0.18 * rr if tipk else 0.05 * rr)))
    for k in range(2 * n):
        add_face([rim[k], rim[(k + 1) % (2 * n)], top], col)
    under = base + Vector((0, 0, 0.25 * hh))      # Unterseite dunkel, sonst sieht man in den Kegel hinein
    for k in range(2 * n):
        add_face([rim[(k + 1) % (2 * n)], rim[k], under], lambda q, nn: mixc(lin(0x0E1A10), lin(0x1A2E1A), 0.5))

def spruce(p, size=1.0, far=False):
    """Fichte: Nadelstufen mit hängenden Zweigspitzen (dorf.py tree(), spruce), höher; Prüfer Lauf 14: „schwarze Kegel ohne
    Zeichnung“, darum heller, zackig und in deutlich abgesetzten Stufen"""
    h = (6.0 + rnd.uniform(-0.8, 1.5)) * size
    with use('rinde'): cylinder(p, 0.24 * size, h, 7, bark_col(0.7), r2=0.06)
    with use('laub'):
        n = 6 if not far else 4
        for k in range(n):
            z = 1.8 * size + k * (h - 2.2 * size) / n       # unterste Stufe höher: Stamm sichtbar
            rr = (1.85 - k * 1.45 / n) * size
            col = leaf_col(tone(lin(0x1A3420), p, 5), tone(lin(0x6E9C5A), p, 5), z + 0.5, 0.9)
            tier(p + Vector((0, 0, z)), rr, (h - z) * 0.55 + 0.6 * size, 7 if not far else 5, col, rnd.uniform(0, 1))
    SHADE.append((p.x + 0.5, p.y + 0.3, 1.9 * size))

def dead(p, size=1.0):
    """toter Baum: kahler Stamm mit drei Aststummeln"""
    h = 3.6 * size
    with use('rinde'):
        cylinder(p, 0.32 * size, h, 7, bark_col(0.95), r2=0.12 * size, lean=Vector((0.3, -0.2, 0)) * size)
        for k in range(3):
            a = rnd.uniform(0, 2 * math.pi); z = h * rnd.uniform(0.45, 0.85)
            cylinder(p + Vector((0, 0, z)), 0.08 * size, 1.2 * size, 5, bark_col(0.95), r2=0.03,
                     lean=Vector((math.cos(a), math.sin(a), 0.4)) * size)

def bush(p, size=1.0, fern=False):
    """Busch oder Farn am Waldrand"""
    with use('laub'):
        # Prüfer Stand 9: „schwarz umrandete Klumpen“: Schattenseite heller, glatt (blob)
        dark, light = (lin(0x4A6A34), lin(0x9CBC5C)) if fern else (lin(0x4A6C34), lin(0xA8C878))   # Runde 4: links fast schwarz (28/55/19, alt 82/117/57)
        # Prüfer Runde 4: Büsche links dick getuscht und klumpig: Ballen enger beieinander (eine Fläche statt Knicke), glatter
        for k in range(4 if not fern else 3):
            q = p + Vector((rnd.uniform(-0.5, 0.5) * 0.5, rnd.uniform(-0.5, 0.5) * 0.5, (0.45 if not fern else 0.25) * size))
            blob(q, rnd.uniform(0.45, 0.7) * size * (0.7 if fern else 1.0) * 1.1, leaf_col(dark, light, p.z + 0.5, 0.6),
                 sub=2, squash=0.7 if not fern else 0.45, seed=k + int(p.x * 5 + p.y * 3), bump=0.1)

def stone(p, size=1.0):
    with use('feldstein'):
        blob(p + Vector((0, 0, 0.08 * size)), 0.28 * size, lambda v, n: mixc(lin(0x4A4844), lin(0xCAC8BC), 0.4 + 0.5 * max(0.0, n.z)),
             sub=2, squash=0.4, seed=int(p.x * 11), bump=0.12)

def stump(p):
    with use('rinde'):
        cylinder(p, 0.36, 0.45, 9, bark_col(0.85), r2=0.3)
        add_face([p + Vector((math.cos(a) * 0.3, math.sin(a) * 0.3, 0.45)) for a in [2 * math.pi * k / 9 for k in range(9)]],
                 lin(0x8E7A60))

# ferne Bäume (über FERN m vor der Kamera) bekommen eigene Stoffe „…_fern“: in Godot ohne Tuschelinie (Schablone 1, wie Blüten),
# sonst wird das dichte ferne Laub zur schwarzen Masse (Prüfer Lauf 14: obere 600 px 22 % fast schwarz, alt 9 %)
FERN = 24.0       # Prüfer Stand 9: Büsche und Kronen am Waldrand schwarz umrandet
INKLESS = [False]
class use:
    def __init__(self, m): self.m = m
    def __enter__(self): self.prev = CUR[0]; CUR[0] = self.m + ('_fern' if INKLESS[0] else '')
    def __exit__(self, *a): CUR[0] = self.prev

# ---------------------------------------------------------------- Aufstellung
A_FAR = 14.0       # Prüfer Stand 9: Lichtung beginnt bei 26 % der Höhe (alt 20 %); Waldrand hinter den Gegnern 12 m
# 493 (Wochenziel 03.11.): Kampforte im Wald wie alt (BattleScene.Spot, ForestCam.kt 211.13): SPOT = lichtung (Vorgabe), waldrand
# (die Bäume stehen näher), teich, baum (umgestürzter Stamm), felsen, steinkreis; was den Ort ausmacht, steht hinter dem Kampf oder
# an seiner Seite, nie auf den Plätzen. Ausgabe je Ort kampfort-wald-<spot>.glb und wald-maske-<spot>.png (Lichtung ohne Zusatz)
SPOT = os.environ.get('SPOT', 'lichtung')
assert SPOT in ('lichtung', 'waldrand', 'teich', 'baum', 'felsen', 'steinkreis'), SPOT
NAME = '' if SPOT == 'lichtung' else '-' + SPOT
B_SEITE = 4.8      # Halbachse der Lichtung quer
if SPOT == 'waldrand':
    # ForestCam EDGE: der Wald steht näher (alt „among many trees the edge of the wood“, Wand 3,8 statt 7 m hinter dem fernsten
    # Gegner). Lauf 1: nur A_FAR 8,5 sah aus wie die Lichtung, weil in der Bildmitte die Querachse die Kante setzt; darum auch
    # quer enger (Kante in der Bildmitte etwa 1,5 m hinter dem hinteren Wolf statt 3 m) und eine dichte Reihe an der Kante
    A_FAR = 8.0; B_SEITE = 3.8
ZONEN = []         # (x, y, r): dort steht kein Baum, Busch oder Stein (der Ort selbst)
SCHATTEN = []      # (x, y, r, stärke): weicher Schatten der Dinge des Orts in der Maske
def fight(a, b): return Vector((a, -b, 0))     # Kampfrahmen: a zu den Gegnern, b quer nach rechts
def clearing(p):
    """innerhalb der Lichtung (Kampf von a = -4,5 bis 4,5, quer ±3), gewellt"""
    a, b = p.x, -p.y
    wob = 1.0 + 0.12 * math.sin(math.atan2(b, a) * 5 + 1.3)
    # hinter den Gegnern weiter (10 m statt 7): Prüfer Lauf 14, Wald oben zu dunkel; im alten Bild beginnt die Lichtung
    # bei 20 % der Höhe, hier erst bei 28 %
    return (a / (A_FAR if a > 0 else 7.0)) ** 2 + (b / B_SEITE) ** 2 < wob
def crown_over(p, r=2.8):
    """hinge eine Krone (Halbmesser r) über die Lichtung hinter den Gegnern?"""
    a, b = p.x, -p.y
    return a > 0 and (a / (A_FAR + r)) ** 2 + (b / (B_SEITE + r * 0.5)) ** 2 < 1.0
def in_view(fwd, lat, margin=2.0):
    return 7 < fwd < 90 and abs(lat) < 0.22 * fwd + margin
placed = []
def in_zone(p, rand=0.0):
    return any((Vector((p.x, p.y, 0)) - Vector((x, y, 0))).length < r + rand for (x, y, r) in ZONEN)
def free(p, d):
    return all((p - q).length > d for q in placed) and path_dist(p) > PATH_W * 0.5 + 0.6 and not in_zone(p, 1.6)
def put(fn, p, d, *a, **k):
    placed.append(p); INKLESS[0] = view(p)[0] > FERN; fn(p, *a, **k); INKLESS[0] = False

# vorn links die nahe Eiche als Rahmen (ForestCam.kt); eigenes Netz „Rahmen“ ohne Schlagschatten: ihre Krone liegt außerhalb
# des Schattenausschnitts der Sonne, ihr Schatten kam abgeschnitten mit geraden Kanten und rechtem Winkel unten links auf
# Weg und Wiese (Prüfer Boden 2, Chef 21:03 „Kante unten links“); den weichen Kronenschatten malt die Maske (SHADE)
put(oak, from_view(11.5, -3.6), 2.0, size=1.15)
RAHMEN_F, RAHMEN_V = len(P.F), len(P.V)

# 493: was den Ort ausmacht (ForestCam.kt 211.13, in Metern), mit eigenem Zufall: die Lichtung bleibt Baum für Baum wie bisher.
# ForestCam misst im Blick der Kamera (x quer, d Tiefe ab dem fernsten Gegner „far“), nicht entlang der Kampflinie: Lauf 1 hatte
# die alten Maße als (a, b) genommen, so lagen Stamm, Steine rechts und der halbe Steinkreis rechts außerhalb des Bildes, der
# Teich hinter dem hinteren Wolf. vor(tiefe, quer): Tiefe hinter dem fernsten Gegner (a 5,3, b −1 nach kampfort.gd, im Blick
# 5,1 m hinter der Kampfmitte), quer zur Bildmitte (+ rechts); quer etwas enger als alt, damit alles im Bild steht (sichtbar
# etwa ±0,19 m je Meter Entfernung)
FAR = 5.1
def vor(tiefe, quer):
    F = FAR + tiefe
    return 0.866 * F + 0.5 * quer, -0.5 * F + 0.866 * quer
PR = random.Random(493)
STAMM = [0, 0]      # Flächen des liegenden Stamms: trägt die ganze Farbe, die stehenden Stämme nur Tönung
FELS = set()        # Flächen der großen Felsen und stehenden Steine (Bestand): zählen für sich, sonst drücken die hellen Kiesel sie ins Schwarze
TEICH = None        # (Mitte a, b, Halbachse im Blick tief, quer) für die Maske
def stamm(a0, b0, a1, b1, r, s):
    """umgestürzter Stamm (ForestCam log): liegend, oben Moos, am abgebrochenen Ende Jahresringe, ein Aststummel"""
    p0, p1 = fight(a0, b0), fight(a1, b1)
    ax = (p1 - p0).normalized(); up = Vector((0, 0, 1)); qx = ax.cross(up).normalized()
    n = 10; ringe = []
    steps = 8
    for i in range(steps + 1):
        t = i / steps; rr = r * (1 - 0.25 * t) * (1 + 0.06 * math.sin(i * 1.7 + s))
        c = p0.lerp(p1, t) + Vector((0, 0, rr * 0.82))
        ringe.append([c + (qx * math.cos(2 * math.pi * k / n) + up * math.sin(2 * math.pi * k / n)) * rr for k in range(n)])
    moos, rinde_ = lin(0x5A7A34), lin(0x6A5440)
    def col(v, nn):
        return mixc(rinde_, moos, ss(0.35, 0.8, nn.z)) if nn.z > 0.35 else tuple(x * (0.75 + 0.25 * max(0.0, nn.z + 0.5)) for x in rinde_)
    STAMM[0] = len(P.F)
    with use('rinde'):
        for i in range(steps):
            for k in range(n):
                add_face([ringe[i][k], ringe[i][(k + 1) % n], ringe[i + 1][(k + 1) % n], ringe[i + 1][k]], col)
        add_face(list(reversed(ringe[0])), lin(0x5A4634))
        add_face(ringe[-1], lin(0xB89A6A))       # Bruchstelle hell, Ringe malt die Rinde-Textur
        STAMM[1] = len(P.F)
        mid = p0.lerp(p1, 0.4) + Vector((0, 0, r * 1.5))
        cylinder(mid, 0.07, 0.6, 5, bark_col(0.9), r2=0.03, lean=Vector((qx.x * 0.2, qx.y * 0.2, 0)))
    for i in range(5):
        q = p0.lerp(p1, i / 4)
        ZONEN.append((q.x, q.y, r + 0.4)); SCHATTEN.append((q.x + 0.15, q.y - 0.1, r * 1.6, 0.6))
def bestand_teil(name, p, r, dreh, farbe, hoch=0.0, neig=(0.0, 0.0)):
    """Bestand geprüft (LISTE-BESTAND.md, Stylized Nature MegaKit, CC0, Chef: „Felsen ja“; wie dorf.py fremd_teil): Teil aus dem
    Naturbausatz, waagerecht auf Halbmesser [r] m gebracht, um [dreh] gedreht, ein Fünftel im Boden; Eckfarbe aus [farbe]. Ohne
    Paket (CC0 fehlt): False. 1162: mit [hoch] senkrecht auf diese Höhe gestreckt (stehender Stein), ein Zehntel im Boden, um
    [neig] (rad um x, y) geneigt"""
    import glob
    from mathutils import Matrix
    d = glob.glob(glob.escape(os.path.expanduser(os.environ.get('CC0', '~/cc0'))) + '/stylized-nature-megakit/glTF')
    if not d or not os.path.exists(d[0] + '/' + name + '.gltf'): return False
    vor = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=d[0] + '/' + name + '.gltf')
    neu = [o for o in bpy.data.objects if o not in vor]
    pts_all = [o.matrix_world @ v.co for o in neu if o.type == 'MESH' for v in o.data.vertices]
    lo = Vector((min(q.x for q in pts_all), min(q.y for q in pts_all), min(q.z for q in pts_all)))
    hi = Vector((max(q.x for q in pts_all), max(q.y for q in pts_all), max(q.z for q in pts_all)))
    k = r / max((hi.x - lo.x) / 2, (hi.y - lo.y) / 2, 1e-6)
    kz = hoch / 0.9 / max(hi.z - lo.z, 1e-6) if hoch > 0 else k
    S = Matrix.Diagonal((k, k, kz, 1.0))
    M = Matrix.Translation(p + Vector((0, 0, -(hi.z - lo.z) * kz * (0.1 if hoch > 0 else 0.2)))) @ Matrix.Rotation(neig[0], 4, 'X') \
        @ Matrix.Rotation(neig[1], 4, 'Y') @ Matrix.Rotation(dreh, 4, 'Z') @ S @ Matrix.Translation(-Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z)))
    for o in neu:
        if o.type != 'MESH': continue
        me = o.data; W = M @ o.matrix_world
        for poly in me.polygons:
            pts = [W @ me.vertices[me.loops[li].vertex_index].co for li in poly.loop_indices]
            add_face(pts, farbe)
            P.S[-1] = poly.use_smooth; FELS.add(len(P.F) - 1)
    for o in neu: bpy.data.objects.remove(o, do_unlink=True)
    return True
def fels(a, b, r, s):
    """Felsblock (ForestCam boulder) aus dem Bestand (Rock_Medium 1–3), oben Moos; ohne Paket ein eigener Ballen"""
    p = fight(a, b)
    hoch = r * 1.6
    farbe = lambda v, n: mixc(mixc(lin(0x4A4A46), lin(0xC4C2B6), 0.25 + 0.6 * max(0.0, n.z)), lin(0x56723A),
                              0.55 * ss(0.55, 0.9, n.z) * ss(hoch * 0.35, hoch * 0.7, v.z))
    with use('feldstein'):
        if not bestand_teil('Rock_Medium_%d' % (1 + s % 3), p, r, PR.uniform(0, 2 * math.pi), farbe):
            blob(p + Vector((0, 0, r * 0.25)), r, farbe, sub=3, squash=0.78, seed=s, bump=0.2)
    ZONEN.append((p.x, p.y, r + 0.3)); SCHATTEN.append((p.x + 0.2, p.y - 0.15, r * 1.5, 0.7))
def menhir(a, b, h, r, s):
    """stehender Stein (ForestCam menhir): kantig, oben schmaler, leicht geneigt; manche abgebrochen.
    1162 (Chef 03.11., 15:59: „Steine wie gekappte Stämme, ohne Schatten“): aus dem Bestand (Rock_Medium 1–3, Naturbausatz CC0)
    hochkant gestreckt, unten Erde, oben Moos wie fels(); der Schatten fällt lang vom Fuß weg (wie bei den Felsen nach rechts
    hinten), nicht nur als Fleck unter dem Stein. Ohne Paket die alte Säule"""
    p = fight(a, b)
    if PR.random() < 0.3: h *= 0.55
    neig = (PR.uniform(-0.08, 0.08), PR.uniform(-0.08, 0.08))
    col = lambda v, n: mixc(mixc(lin(0x48484A), lin(0xB4B2AA), 0.3 + 0.5 * max(0.0, n.x * 0.3 - n.y * 0.4 + n.z * 0.5)), lin(0x56723A),
                            0.5 * ss(0.5, 0.9, n.z) * ss(h * 0.5, h * 0.85, v.z - p.z))
    with use('feldstein'):
        if not bestand_teil('Rock_Medium_%d' % (1 + s % 3), p, r, PR.uniform(0, 2 * math.pi), col, hoch=h, neig=neig):
            lean = Vector((neig[1], -neig[0], 0)) * h
            cylinder(p, r, h, 6, col, r2=r * 0.7, lean=lean)
            top = [p + lean + Vector((math.cos(2 * math.pi * k / 6) * r * 0.7, math.sin(2 * math.pi * k / 6) * r * 0.7, h)) for k in range(6)]
            add_face(top, col)
    ZONEN.append((p.x, p.y, r + 0.3)); SCHATTEN.append((p.x + 0.15, p.y - 0.12, r * 1.8, 0.8))
    for k in range(1, 5):     # 1162: lang vom Fuß weg, schmaler und schwächer (Länge etwa die Höhe des Steins)
        f = k / 4
        SCHATTEN.append((p.x + 0.15 + 0.62 * h * f, p.y - 0.12 - 0.5 * h * f, r * (1.6 - 0.7 * f), 0.75 - 0.3 * f))
def schilf(p, h, s):
    with use('laub'):
        for k in range(3):
            a = 2 * math.pi * (k / 3 + PR.random() * 0.2)
            q = p + Vector((math.cos(a) * 0.06, math.sin(a) * 0.06, 0))
            cylinder(q, 0.018, h * PR.uniform(0.75, 1.0), 3, lambda v, n: mixc(lin(0x3E5A2A), lin(0x8C9A5A), ss(0, h, v.z)), r2=0.006,
                     lean=Vector((PR.uniform(-0.12, 0.12), PR.uniform(-0.12, 0.12), 0)))
if SPOT == 'teich':
    # stilles Wasser mit schlammigem Rand hinter den Gegnern links (ForestCam: pondX = midX − 2,9, pondD = far + 2,6, 2,4 × 1,5 m);
    # hier quer −1,0 und 1,6 m tief, Halbachsen 1,9 quer und 1,4 tief: im Bild links der Mitte zwischen dem linken und dem
    # hinteren Wolf, noch auf der Lichtung (weiter links beginnt dort der Wald); Schilf am fernen Ufer
    TEICH = vor(1.6, -1.0) + (1.4, 1.9)     # Mitte a, b; Halbachse im Blick tief, quer
    ca, cb, ra, rb = TEICH
    def ufer(t, k=1.0):
        F, L = math.cos(t) * ra * k, math.sin(t) * rb * k     # im Blick: tief, quer
        return fight(ca + 0.866 * F + 0.5 * L, cb - 0.5 * F + 0.866 * L)
    rand = []
    for k in range(48):
        t = 2 * math.pi * k / 48
        w = 1 + 0.07 * math.sin(t * 3 + 1.1) + 0.04 * math.sin(t * 7)
        rand.append(ufer(t, w) + Vector((0, 0, 0.015)))
    with use('wasser'):
        mitte = fight(ca, cb) + Vector((0, 0, 0.015))
        for k in range(48):
            add_face([mitte, rand[k], rand[(k + 1) % 48]], lambda v, n: lin(0x3A5260))
    for k in range(46):
        t = math.pi * (PR.random() - 0.5)     # fernes Ufer: tiefer als die Mitte
        schilf(ufer(t, 1.04), PR.uniform(0.7, 1.3), k)
    ZONEN.append((fight(ca, cb).x, fight(ca, cb).y, max(ra, rb) + 0.6))
elif SPOT == 'baum':
    # ForestCam log(midX + 2,4, far + 1,2, midX + 4,6, far + 4,4): rechts hinter dem Kampf, schräg in die Tiefe; hier quer 3,0 bis
    # 4,5 (rechts am hinteren Wolf vorbei), Tiefe 1,2 bis 4,6
    stamm(*vor(1.2, 3.0), *vor(4.6, 4.5), 0.34, 7)
elif SPOT == 'felsen':
    # ForestCam boulder (quer, Tiefe): (−2,8, 1,8) 0,75 · (−3,9, 2,9) 0,55 · (3,2, 2,4) 0,6 · (−3,3, 0,6) 0,35; quer enger
    # Raum und Flucht Schritt 3 (Chef 13.12., 11:51: „Hindernisse oder Objekte sich in der Arena“; Sokrates 14:42; Chef 16:01 zum
    # Film: „schon mal ein Anfang“): der große Block steht im Feld (1,2 | −2,6), hinter der Kampflinie und zwischen den Seiten,
    # auf keinem Startplatz; vorher (−2,4, 1,6) am Rand. Rand, Ausgänge und Hindernis liest tools/sim444/kampfort_daten.py ab
    fels(1.2, -2.6, 0.75, 81)
    for (q, t, r, s_) in ((-3.3, 2.8, 0.55, 82), (3.4, 2.2, 0.6, 83), (-2.6, 0.6, 0.35, 84)):
        fels(*vor(t, q), r, s_)
elif SPOT == 'steinkreis':
    # ForestCam: x = midX − 3,6·cos t, d = far + 1,3 + 2,6·sin t; hier Halbmesser quer 3,4, um 0,3 nach rechts, Tiefe 1,6 + 2,4·sin t
    for i in range(6):
        t = math.pi * (0.12 + 0.76 * i / 5)
        menhir(*vor(1.6 + 2.4 * math.sin(t), 0.3 - 3.4 * math.cos(t)), 1.3 + 0.6 * PR.random(), 0.3 + 0.08 * PR.random(), 90 + i)
print('ORT', SPOT, 'Zonen', len(ZONEN))

# Waldrand etwa 7 m hinter den Gegnern und an den Seiten der Lichtung: dicht, gewellt
for k in range(260):
    fwd = rnd.uniform(9, 85); lat = rnd.uniform(-0.24 * fwd - 3, 0.24 * fwd + 3)
    p = from_view(fwd, lat)
    if clearing(p) or not in_view(fwd, lat, 3): continue
    if fwd < D0 + 4 and abs(lat) < 0.2 * fwd - 0.6: continue           # nichts vor den Kämpfern
    if fwd < 17: continue                       # vorn nur die Eiche als Rahmen (Prüfer Stand 9: riesiger Stamm am rechten Rand)
    if crown_over(p): continue                  # keine Krone über der Lichtung (Prüfer: schwarze Fläche über den Wölfen)
    far = fwd > 40
    if not free(p, 2.2 if not far else 2.8): continue
    r = rnd.random()
    # mehr Laubbäume, weniger Fichten (Prüfer Stand 9: „Low-Poly-Kegel“, Stämme unsichtbar)
    if r < 0.58: put(oak, p, 0, size=rnd.uniform(0.85, 1.2), far=far, beech=rnd.random() < 0.35)
    elif r < 0.82: put(spruce, p, 0, size=rnd.uniform(0.85, 1.25), far=far)
    elif r < 0.88 and not far: put(dead, p, 0, size=rnd.uniform(0.8, 1.1))
    else: placed.append(p)
# 493 Waldrand (ForestCam: „a close row along the edge“): eine dichte Reihe knapp hinter der Kante, eigener Zufall; Kronen dürfen
# näher an die Lichtung (1 m statt 2,8), sonst bliebe die Reihe so weit weg wie auf der Lichtung
if SPOT == 'waldrand':
    for k in range(90):
        th = PR.uniform(-1.45, 1.45); kk = PR.uniform(1.08, 1.4)
        p = fight(A_FAR * math.cos(th) * kk, B_SEITE * math.sin(th) * kk)
        fwd, lat = view(p)
        if clearing(p) or not in_view(fwd, lat, 3) or fwd < 17: continue
        if fwd < D0 + 4 and abs(lat) < 0.2 * fwd - 0.6: continue
        if crown_over(p, 1.0) or not free(p, 1.9): continue
        if PR.random() < 0.62: put(oak, p, 0, size=PR.uniform(0.8, 1.1), beech=PR.random() < 0.35)
        else: put(spruce, p, 0, size=PR.uniform(0.85, 1.15))
# Unterholz am Rand der Lichtung, Steine, ein Stumpf
for k in range(140):
    fwd = rnd.uniform(9, 45); lat = rnd.uniform(-0.24 * fwd - 2, 0.24 * fwd + 2)
    p = from_view(fwd, lat)
    if clearing(p) or not in_view(fwd, lat, 2): continue
    if fwd < D0 + 3 and abs(lat) < 0.2 * fwd - 0.8: continue
    if path_dist(p) < PATH_W * 0.5 + 0.3: continue
    if fwd < 32 and lat < -0.12 * fwd: continue      # Prüfer Runde 5: links oben ein klumpiger Busch, alt dort Wiese
    if in_zone(p, 0.8): continue                     # 493: nicht im Teich, nicht auf Stamm und Steinen
    INKLESS[0] = view(p)[0] > FERN; bush(p, rnd.uniform(0.8, 1.3), fern=rnd.random() < 0.4); INKLESS[0] = False
for k in range(10):
    a = rnd.uniform(-5.5, 6.5); b = rnd.uniform(-4.5, 4.5)
    p = Vector((a, -b, 0))
    if path_dist(p) < PATH_W * 0.5 and rnd.random() < 0.7: continue
    if abs(a) < 4.0 and abs(b) < 2.2: continue                             # nicht unter den Füßen
    rnd.uniform(0.6, 1.4)      # Prüfer Runde 5 und 6: Steine lasen sich als umrandete Klumpen; keine auf der Lichtung
# Chef 21:03 „Steine ergänzen“ (Diogenes: fehlen): flach, halb im Boden, in Gruppen am Wegrand und am Rand der Lichtung,
# drei Formen (Feldstein, Platte, Brocken); nicht unter den Füßen, nicht mitten auf der Wiese (Prüfer Runde 5: Klumpen)
SROLL = random.Random(3487)
STEIN_ORTE = []      # (x, y, r) für die Maske G: keine Grasbüschel auf den Steinen (Prüfer Boden 5: Gras „durch den Stein“)
def stone_kind(p, size, kind):
    STEIN_ORTE.append((p.x, p.y, 0.3 * size))
    INKLESS[0] = True    # Prüfer Boden 5: Tuschelinie als „dicke schwarze Sichel“ oben; ohne Linie wie ferne Bäume (Schablone 1)
    with use('feldstein'):
        # Prüfer Boden 4: flach, braun und halb im Boden lasen sie sich als „Löcher, Maulwurfshügel“: höher, grau, oben hell
        sq, r, bump = {0: (0.62, 0.24, 0.16), 1: (0.42, 0.3, 0.08), 2: (0.8, 0.19, 0.22)}[kind]
        blob(p + Vector((0, 0, -0.02 * size)), r * size, lambda v, n: mixc(lin(0x4E4E4C), lin(0xD0D0C8), 0.2 + 0.75 * max(0.0, n.z)),
             sub=2, squash=sq, seed=int(abs(p.x) * 31 + abs(p.y) * 17) + kind, bump=bump)
    INKLESS[0] = False
stones = 0
for k in range(400):
    if stones >= 14: break
    fwd = SROLL.uniform(9.5, 30); lat = SROLL.uniform(-0.2 * fwd, 0.2 * fwd)
    p = from_view(fwd, lat)
    pd = path_dist(p)
    am_weg = PATH_W * 0.5 + 0.05 < pd < PATH_W * 0.5 + 0.7
    am_rand = not clearing(p) and clearing(p + (p - Vector((0, 0, 0))).normalized() * -1.2)
    if not (am_weg or am_rand): continue
    if abs(p.x) < 4.2 and abs(p.y) < 2.6: continue                            # nicht unter den Füßen
    if not all((p - q).length > 1.4 for q in placed) or in_zone(p, 0.5): continue
    placed.append(p)
    n = 1 + (SROLL.random() < 0.6) + (SROLL.random() < 0.3)                  # Gruppen von ein bis drei
    for j in range(n):
        q = p + Vector((SROLL.uniform(-0.35, 0.35), SROLL.uniform(-0.35, 0.35), 0)) * (j > 0)
        stone_kind(q, SROLL.uniform(0.6, 1.25) * (0.7 if j else 1.0), SROLL.randrange(3))
    stones += 1
print('STEINE', stones)
# kein Stumpf (Prüfer Runde 5: „Tonne mit Steinmuster“ mitten im Bild)

# ---------------------------------------------------------------- Netz und Ausgabe
def material(name):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; bsdf = nt.nodes['Principled BSDF']; bsdf.inputs['Roughness'].default_value = 1.0
    path = os.path.join(TEX, name.replace('_fern', '') + '.png')
    if os.path.exists(path):
        im = bpy.data.images.load(path); tn = nt.nodes.new('ShaderNodeTexImage'); tn.image = im
        nt.links.new(tn.outputs['Color'], bsdf.inputs['Base Color'])
    return m
# Wie kampfort_hoehle.py (Lauf 287): toon.gdshader rechnet Albedo = Bild mal Eckfarbe; Laub, Steine und liegender Stamm trugen die
# ganze Farbe, das Bild malte sie noch einmal (Stamm 0,2 %, Laub 1 % hell). Die Eckfarbe ist jetzt Tönung: gewünschte Farbe geteilt
# durch das Mittel des Bilds (dessen Farbton nach TON_WEG), je Stoff auf TON_ZIEL gedämpft (alle Kanäle gleich). Stehende Stämme
# (rinde) waren schon Tönung und bleiben, Wasser hat kein Bild
TON_ZIEL = dict(laub=0.21, feldstein=0.5, stamm=0.8, fels=0.55)
TON_WEG = dict(laub=0.5, feldstein=0.0, fels=0.0, stamm=1.0)
def stoff(k):
    return 'stamm' if STAMM[0] <= k < STAMM[1] else 'fels' if k in FELS else P.M[k].replace('_fern', '')
def bild_mittel(name):
    a = np.asarray(Image.open(os.path.join(TEX, name + '.png')).convert('RGB').resize((128, 128)), np.float32) / 255.0
    a = np.where(a <= 0.04045, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)
    return tuple(max(float(x), 0.02) for x in a.mean(axis=(0, 1)))
TEILER = {}
for m_ in TON_ZIEL:
    bm_ = bild_mittel({'stamm': 'rinde', 'fels': 'feldstein'}.get(m_, m_))
    gr_ = sum(bm_) / 3      # Farbton des Bilds: Stein behält ihn (sonst bläulich), Laub zur Hälfte (ganz: grell, gar nicht: graugrün)
    bm_ = tuple(gr_ * (b / gr_) ** TON_WEG[m_] for b in bm_)
    t_ = [P.C[j][ch] / bm_[ch] for k in range(len(P.F)) if stoff(k) == m_ for j in P.F[k] for ch in range(3)]
    if t_: TEILER[m_] = tuple(b * max(1.0, sum(t_) / len(t_) / TON_ZIEL[m_]) for b in bm_)
print('TEILER', TEILER)
def netz(name, f0, f1, v0, v1):
    """Flächen f0..f1 (Ecken v0..v1) als eigenes Objekt"""
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in P.V[v0:v1]], [], [tuple(i - v0 for i in f) for f in P.F[f0:f1]])
    names = sorted(set(P.M[f0:f1])); idx = {n: k for k, n in enumerate(names)}
    for n in names: me.materials.append(material(n))
    ca = me.color_attributes.new('albedo', 'FLOAT_COLOR', 'CORNER'); uv = me.uv_layers.new(name='UVMap')
    for k, poly in enumerate(me.polygons):
        poly.material_index = idx[P.M[f0 + k]]; poly.use_smooth = P.S[f0 + k]
        t_ = TEILER.get(stoff(f0 + k), (1.0, 1.0, 1.0))
        for j, li in enumerate(poly.loop_indices):
            vi = me.loops[li].vertex_index + v0; c = tuple(min(1.0, x / t) for x, t in zip(P.C[vi], t_))
            ca.data[li].color = (c[0], c[1], c[2], 1.0); uv.data[li].uv = P.UV[f0 + k][j]
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    print('NETZ', name, f1 - f0, 'Flaechen', sum(len(f) - 2 for f in P.F[f0:f1]), 'Dreiecke', names)
    return ob
tris = sum(len(f) - 2 for f in P.F)
obs = [netz('Rahmen', 0, RAHMEN_F, 0, RAHMEN_V), netz('Wald', RAHMEN_F, len(P.F), RAHMEN_V, len(P.V))]
bpy.ops.object.select_all(action='DESELECT')
for ob in obs: ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=OUT + '/kampfort-wald%s.glb' % NAME, export_format='GLB', use_selection=True,
                          export_vertex_color='ACTIVE', export_yup=True, export_image_format='AUTO')
print('GLB OK', SPOT, os.path.getsize(OUT + '/kampfort-wald%s.glb' % NAME))

# Bodenmaske: Pixel (u, v) <- Godot-örtlich x = Blender x, z = -Blender y; Mitte = Kampfmitte
S = 140.0; PX = 10; N = int(S * PX)     # Runde 2 Boden: 10 px je m (vorher 6), damit der ausgefranste Rand nicht verschwimmt
yy, xx = np.mgrid[0:N, 0:N].astype(np.float32)
X = (xx + 0.5) / PX - S / 2; Z = (yy + 0.5) / PX - S / 2; BY = -Z
d = np.full((N, N), 1e9, np.float32)
for q in PATH:
    d = np.minimum(d, (X - q.x) ** 2 + (BY - q.y) ** 2)
d = np.sqrt(d)
rng = np.random.default_rng(348)
def noise(cells, seed):
    g = np.random.default_rng(seed).random((cells + 2, cells + 2)).astype(np.float32)
    u, v = xx / N * cells, yy / N * cells; i, j = u.astype(int), v.astype(int); fu, fv = u - i, v - j
    fu = fu * fu * (3 - 2 * fu); fv = fv * fv * (3 - 2 * fv)
    a = g[j, i] * (1 - fu) + g[j, i + 1] * fu; b = g[j + 1, i] * (1 - fu) + g[j + 1, i + 1] * fu
    return a * (1 - fv) + b * fv
nz = noise(60, 1) * 0.6 + noise(160, 2) * 0.4
# Chef 19:05: „das ein bisschen ausfransen. Bisschen mehr richtige Wiese“: Breite schwankt längs (1,2–2,1 m), Rand mit feinem
# Rauschen (Gras wächst in den Weg, Erde läuft in Zungen ins Gras), Grasinseln und ein Grasstreifen in der Mitte (Trampelpfad)
fein = noise(420, 5) * 0.6 + noise(900, 6) * 0.4
breit = PATH_W * 0.5 * (0.72 + 0.5 * noise(25, 7) + 0.25 * nz)
grob = noise(200, 10)
R = np.clip(1.0 - (d - breit - 0.9 * (fein - 0.5) - 1.1 * (grob - 0.5) ** 3 * 4.0) / 0.16, 0, 1)     # Runde 2 Boden (Prüfer: „geschwungen, kaum ausgefranst“): Zungen bis 0,45 m
R *= np.clip(1.0 - np.clip((0.22 - d) / 0.22, 0, 1) * np.clip((noise(70, 8) - 0.3) * 2.2, 0, 1), 0, 1)     # Mittelstreifen
R *= 1.0 - 0.9 * np.clip((0.3 - noise(220, 9)) * 8.0, 0, 1)                                              # Grasinseln
# Waldboden außerhalb der Lichtung: kahle, dunkle Erde in Flecken (Laub), Schatten
A_ = X; B_ = -BY
wob = 1.0 + 0.12 * np.sin(np.arctan2(B_, A_) * 5 + 1.3)
inside = (A_ / np.where(A_ > 0, A_FAR, 7.0)) ** 2 + (B_ / B_SEITE) ** 2      # wie clearing(): Waldboden erst, wo der Wald steht
edge = np.clip((inside - wob) / 1.2, 0, 1)                                     # 0 Lichtung, 1 Wald
R = np.maximum(R, edge * np.clip((noise(40, 3) - 0.35) * 2.0, 0, 0.75))
B = edge * 0.78      # Chef 21:03 „dunklen Waldrand“ (Diogenes: fehlt): Waldboden unter den Bäumen dunkler (vorher 0,55)
# Prüfer Boden 4: Waldrand kaum dunkler: Saum an der Grenze der Lichtung (innen 1 m, außen 2 m) im Schatten der Bäume
saum = np.clip(1.0 - np.abs(inside - wob - 0.15) / 0.45, 0, 1)
B = np.maximum(B, saum * 0.85 * (0.8 + 0.4 * noise(50, 11)))     # Prüfer Boden 5: Rand oben rechts 72 gegen alt 58: 0,6 → 0,85
G = np.zeros_like(R)
for (sx, sy, sr) in STEIN_ORTE:
    G = np.maximum(G, (np.sqrt((X - sx) ** 2 + (BY - sy) ** 2) < sr + 0.12).astype(np.float32))
for (sx, sy, sr) in SHADE:
    B = np.maximum(B, np.clip(1.0 - np.sqrt((X - sx) ** 2 + (BY - sy) ** 2) / sr, 0, 1) * 0.75)
for (sx, sy, sr, st) in SCHATTEN:      # 493: Stamm, Felsen, stehende Steine
    B = np.maximum(B, np.clip(1.0 - np.sqrt((X - sx) ** 2 + (BY - sy) ** 2) / sr, 0, 1) ** 0.7 * st)
for (sx, sy, sr) in ZONEN:              # 493: kein Gras unter Stamm und Steinen
    if SPOT != 'teich': G = np.maximum(G, (np.sqrt((X - sx) ** 2 + (BY - sy) ** 2) < sr - 0.25).astype(np.float32))
if TEICH:   # 493: im Wasser kein Weg, kein Gras; am Ufer ein Saum aus Schlamm (Erde), 0,3–0,5 m breit
    ca, cb, ra, rb = TEICH
    dA, dB = X - ca, -BY - cb
    tief, quer = 0.866 * dA - 0.5 * dB, 0.5 * dA + 0.866 * dB     # im Blick der Kamera wie ufer()
    t = np.arctan2(quer / rb, tief / ra)
    w = 1 + 0.07 * np.sin(t * 3 + 1.1) + 0.04 * np.sin(t * 7)
    q = np.sqrt((tief / ra) ** 2 + (quer / rb) ** 2) / w
    nass = q < 1.0
    ufer = np.clip(1.0 - (q - 1.0) / (0.18 + 0.08 * noise(80, 12)), 0, 1) * (q >= 1.0)
    R = np.where(nass, 0.0, np.maximum(R, ufer)); G = np.maximum(G, (q < 1.12).astype(np.float32))
    B = np.maximum(B, ufer * 0.35)
B = np.clip(B * (0.85 + 0.3 * noise(90, 4)), 0, 1)
# Sonnentupfen: auf der Lichtung und Lücken im Wald (ForestCam: Lichtlücken #D8E4A0)
A = np.zeros((N, N), np.float32)
for k in range(70):
    cx, cy = rng.uniform(-8, 9), rng.uniform(-6, 6)
    if rng.random() < 0.35: cx, cy = rng.uniform(-20, 40), rng.uniform(-25, 25)
    r = rng.uniform(0.25, 0.9)
    A = np.maximum(A, np.clip(1.0 - np.sqrt(((X - cx) / 1.6) ** 2 + (Z - cy) ** 2) / r, 0, 1) ** 0.6)
A *= np.clip(1.0 - B * 1.2, 0, 1)
img = np.stack([R, G, B, A], 2)
Image.fromarray((img * 255 + 0.5).astype(np.uint8), 'RGBA').filter(ImageFilter.GaussianBlur(0.8)).save(OUT + '/wald-maske%s.png' % NAME)
json.dump(dict(groesse_m=S, px_je_m=PX, dreiecke=tris, baeume=len(SHADE),
               hinweis='Maske: u = (x + S/2) / S, v = (z + S/2) / S in Godot-örtlich (Wald-Knoten); R Weg, B Schatten, A Sonnentupfen'),
          open(OUT + '/wald-info%s.json' % NAME, 'w'), indent=1)
print('MASKE OK', N, 'px; Baeume', len(SHADE), 'Dreiecke', tris)
