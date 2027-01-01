# 348.5: Dorf Bornim fuer die Engine mit gemalten Texturen, ganze Karte "village" aus core/.../Story.kt,
# Haeuser wie MapTownIso.kt (Fachwerk, Putz, Bretter, Feldsteinsockel, Stroh, Schindel, Schiefer, Ziegel), Boden wie MapGround.kt.
# Netze: Dorf (Materialien je Textur aus tex.py, Eckfarbe 'albedo' = Toenung), Glas (nachts leuchtend), Wasser, Boden (eigene Maske).
# Ausgabe dorf.glb (Meter, Kachel 1,16 m; gebaut wird intern in Zentimetern), boden-maske.png (Erde, Pflaster, Schatten je Ort), dorf-info.json.
# Aufruf: OUT=<ordner> python -I dorf.py   (vorher tex.py mit demselben OUT)
import bpy, bmesh, math, os, re, json, random
import numpy as np
from mathutils import Vector, Matrix
from PIL import Image, ImageFilter

OUT = os.environ.get('OUT', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'out'))
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../..'))
os.makedirs(OUT, exist_ok=True)
TS = 116.0
# 348.6: Karte aus godot/daten/karten.json (früher Export aus core, MapExport.kt; seit 870.9 Godot-Quelle)
KARTEN = json.load(open(os.environ.get('KARTEN', ROOT + '/godot/daten/karten.json')))
K = KARTEN['karten'][os.environ.get('KARTE', 'village')]
KARTE = os.environ.get('KARTE', 'village')
# 490: jede Gebietskarte mit eigenem Namen (gebiet.gd datei, maske): das Dorf bleibt dorf.glb, dorf-info.json, boden-maske.png
AUSGABE = 'dorf' if KARTE == 'village' else KARTE
MASKE = OUT + ('/boden-maske.png' if KARTE == 'village' else '/%s-boden-maske.png' % KARTE)
ROWS = K['zeilen']
R0, R1, C0, C1 = 0, len(ROWS) - 1, 0, K['breite'] - 1
WALK = {c for c, t in KARTEN['kacheln'].items() if t['begehbar']} # begehbar wie World.kt (Tile(..., true))
def ch(c, r): return ROWS[r][c] if R0 <= r <= R1 and C0 <= c <= C1 else K['rand']
def tx(c): return (c - C0) * TS
def ty(r): return -(r - R0) * TS                 # Blender: Norden = +Y; Kachel (c, r) ab (tx, ty) nach +X / -Y

bpy.ops.wm.read_factory_settings(use_empty=True)
rnd = random.Random(348)
def hx(c): return ((c >> 16) & 255) / 255, ((c >> 8) & 255) / 255, (c & 255) / 255
def lin(c):
    return tuple(((x / 12.92) if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4) for x in hx(c))
def mixc(a, b, t): return tuple(x + (y - x) * t for x, y in zip(a, b))
def sc(a, k): return tuple(min(1.0, x * k) for x in a)
def mix_hex(a, b, t): return int(sum(round(((a >> k) & 255) + (((b >> k) & 255) - ((a >> k) & 255)) * t) << k for k in (16, 8, 0)))
def ratio(a, b): return tuple(min(2.0, x / max(1e-4, y)) for x, y in zip(lin(a), lin(b)))
def ss(a, b, x): t = min(1.0, max(0.0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
def look(x, y):
    """wie MapTownIso.look: Ansicht 0..2 eines Hofs (32-Bit-Hash wie in Kotlin; Runde 4 (3): Karren war leer, alt mit Heu)"""
    n = (x * 374761393 + y * 668265263 + 15 * 1442695041) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0x7FFFFFFF) % 3
def h1(x, y, s=0):
    n = (int(math.floor(x)) * 374761393 + int(math.floor(y)) * 668265263 + s * 1442695041) & 0xFFFFFFFF
    n = (n ^ (n >> 13)) * 1274126177 & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFFFF) / float(0xFFFFFF)
def vn(x, y, s=0):
    ix, iy = math.floor(x), math.floor(y); u, v = x - ix, y - iy
    u = u * u * (3 - 2 * u); v = v * v * (3 - 2 * v)
    a = h1(ix, iy, s) * (1 - u) + h1(ix + 1, iy, s) * u; b = h1(ix, iy + 1, s) * (1 - u) + h1(ix + 1, iy + 1, s) * u
    return a * (1 - v) + b * v
W1 = (1.0, 1.0, 1.0)

# ---------------------------------------------------------------- Materialien: Textur und Wiederholung (cm je Bild)
SCALE = dict(putz=200, bretter=200, feldstein=200, stroh=200, schindel=200, schiefer=200, ziegel=200, schindel2=200, schindel3=200, schiefer2=200, ziegel2=200, ziegelgrau=200, ziegelbraun=200, holz=100, balken=100,
             rinde=120, laub=160, laub_busch=160, laub_nadel=120, stoff=100, heu=120, weiss=100, erde=232)
GRAIN = {'holz', 'balken', 'rinde'}            # Maserung laengs der laengsten Kante
CUR = ['weiss']
class use:
    def __init__(self, m): self.m = m
    def __enter__(self): self.prev = CUR[0]; CUR[0] = self.m
    def __exit__(self, *a): CUR[0] = self.prev

class Part:
    def __init__(self): self.V = []; self.F = []; self.C = []; self.M = []; self.UV = []; self.S = set(); self.B = {}; self.O = None; self.ROT = 0.0   # S: rund schattierte Flaechen, B: Flaeche -> Standort ihres Baums (cm), O/ROT: Ursprung/Z-Drehung (K1-123)
DORF = Part(); GLAS = Part(); WASSER = Part(); BODEN = Part()
# Durchsicht wie alt (WorldScreen.hides): jedes hohe Ding ein eigenes Netz „Gruppe_<art>_<c>_<r>“, damit Godot es als Ganzes
# halb durchsichtig zeichnet, wenn es den Oberkoerper des Helden verdeckt (Helfer an Runde 11b: Held hinter Stand, Dach, Laterne)
GRUPPEN = []
# eigene Netze (Name, Part), die gebiet.gd einzeln braucht: Vorlage des Heilkrauts (490, wechselt taeglich), Balken des Schlagbaums
# zu und offen (530, wechselt mit barrier_open), Truhendeckel (K1-123)
EIGENE = []
def eigenes(name, fn, *a, origin=None, rot_z=0.0):
    global DORF
    alt = DORF; DORF = Part(); DORF.O = origin; DORF.ROT = rot_z
    try: fn(*a)
    finally: EIGENE.append((name, DORF)); DORF = alt
def gruppe(art, c, r, fn, *a, **kw):
    global DORF, GLAS
    alt = DORF, GLAS
    DORF, GLAS = Part(), Part()
    try: res = fn(*a, **kw)
    finally:
        GRUPPEN.append(('%s_%d_%d' % (art, c, r), DORF, GLAS))
        DORF, GLAS = alt
    return res
def proj_uv(p, nrm, m):
    s = SCALE.get(m, 100.0)
    if abs(nrm.z) > 0.8: return (p.x / s, p.y / s)
    if abs(nrm.x) > abs(nrm.y): return (p.y / s, p.z / s)
    return (p.x / s, p.z / s)
def add_face(P, pts, col, uvs=None, m=None):
    m = m or CUR[0]
    n0 = len(P.V); P.V += list(pts); P.F.append(tuple(range(n0, n0 + len(pts))))
    nrm = (pts[1] - pts[0]).cross(pts[-1] - pts[0])
    nrm = nrm.normalized() if nrm.length > 1e-9 else Vector((0, 0, 1))
    P.C += [col(p, nrm) if callable(col) else col for p in pts]
    P.UV.append(uvs if uvs else [proj_uv(p, nrm, m) for p in pts]); P.M.append(m)
def add_quad(P, a, b, c, d, col, uvs=None): add_face(P, [a, b, c, d], col, uvs)
def grid(P, o, U, V, nu, nv, col):
    for i in range(nu):
        for j in range(nv):
            a = o + U * (i / nu) + V * (j / nv); b = o + U * ((i + 1) / nu) + V * (j / nv)
            c = o + U * ((i + 1) / nu) + V * ((j + 1) / nv); d = o + U * (i / nu) + V * ((j + 1) / nv)
            add_quad(P, a, b, c, d, col)
def box(P, lo, hi, col, sub=(1, 1, 1), M=None):
    """Quader; UV aus den eigenen Achsen (Holz: Maserung laengs der laengsten Kante), dann erst gedreht"""
    lo = Vector(lo); hi = Vector(hi); s = hi - lo
    X, Y, Z = Vector((s.x, 0, 0)), Vector((0, s.y, 0)), Vector((0, 0, s.z))
    faces = [(lo, Y, X, sub[1], sub[0]), (lo + Z, X, Y, sub[0], sub[1]), (lo, X, Z, sub[0], sub[2]),
             (lo + Y, Z, X, sub[2], sub[0]), (lo, Z, Y, sub[2], sub[1]), (lo + X, Y, Z, sub[1], sub[2])]
    m = CUR[0]; sca = SCALE.get(m, 100.0); dims = [s.x, s.y, s.z]; L = max(range(3), key=lambda k: dims[k])
    for o, U, V, nu, nv in faces:
        ax = [k for k in range(3) if (U[k] != 0 or V[k] != 0)]
        if m in GRAIN and L in ax: au, av = L, [k for k in ax if k != L][0]
        else: au, av = (ax[0], ax[1]) if 2 in ax and ax[0] != 2 else (ax[0], ax[1])
        if 2 in ax and m not in GRAIN: au, av = [k for k in ax if k != 2][0], 2
        for i in range(nu):
            for j in range(nv):
                pts = [o + U * (i / nu) + V * (j / nv), o + U * ((i + 1) / nu) + V * (j / nv),
                       o + U * ((i + 1) / nu) + V * ((j + 1) / nv), o + U * (i / nu) + V * ((j + 1) / nv)]
                uvs = [(p[au] / sca, p[av] / sca) for p in pts]
                wp = [M @ p for p in pts] if M is not None else pts
                cols = [col(p, None) if callable(col) else col for p in wp]
                n0 = len(P.V); P.V += wp; P.F.append((n0, n0 + 1, n0 + 2, n0 + 3)); P.C += cols; P.UV.append(uvs); P.M.append(m)
def cylinder(P, base, r, h, n, col, cap=True, r2=None):
    r2 = r if r2 is None else r2; m = CUR[0]; sca = SCALE.get(m, 100.0); circ = 2 * math.pi * r
    for k in range(n):
        a0 = 2 * math.pi * k / n; a1 = 2 * math.pi * (k + 1) / n
        p0 = base + Vector((math.cos(a0) * r, math.sin(a0) * r, 0)); p1 = base + Vector((math.cos(a1) * r, math.sin(a1) * r, 0))
        q0 = base + Vector((math.cos(a0) * r2, math.sin(a0) * r2, h)); q1 = base + Vector((math.cos(a1) * r2, math.sin(a1) * r2, h))
        u0, u1 = circ * k / n / sca, circ * (k + 1) / n / sca
        if m in GRAIN: uvs = [(0, u0), (0, u1), (h / sca, u1), (h / sca, u0)]
        else: uvs = [(u0, 0), (u1, 0), (u1, h / sca), (u0, h / sca)]
        add_face(P, [p0, p1, q1, q0], col, uvs)
        if cap: add_face(P, [base + Vector((0, 0, h)), q0, q1], col)
def blob(P, c, r, col, sub=2, squash=1.0, seed=0, smooth=False, bump=0.22):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0)
    for v in bm.verts:
        k = 1 + bump * (vn(v.co.x * 2 + seed, v.co.y * 2 + v.co.z, seed) - 0.5)
        v.co = Vector((v.co.x * r * k, v.co.y * r * k, v.co.z * r * k * squash)) + c
    bm.normal_update()
    if smooth:                      # 348.6 (Befund 6, Kronen wuerfelig): gemeinsame Ecken, rund schattiert, Farbe nach der Eckennormale
        bm.verts.index_update(); n0 = len(P.V)
        P.V += [v.co.copy() for v in bm.verts]
        P.C += [col(v.co, v.normal) if callable(col) else col for v in bm.verts]
        for f in bm.faces:
            P.S.add(len(P.F)); P.F.append(tuple(n0 + v.index for v in f.verts))
            P.UV.append([proj_uv(v.co, f.normal, CUR[0]) for v in f.verts]); P.M.append(CUR[0])
        bm.free(); return
    for f in bm.faces:
        pts = [v.co.copy() for v in f.verts]
        n0 = len(P.V); P.V += pts; P.F.append(tuple(range(n0, n0 + len(pts))))
        P.C += [col(v.co, f.normal) if callable(col) else col for v in f.verts]
        P.UV.append([proj_uv(p, f.normal, CUR[0]) for p in pts]); P.M.append(CUR[0])
    bm.free()

# ---------------------------------------------------------------- Boden: Netz (Hoehe am Wasser) und Maske 16 px je Kachel
NC, NR = C1 - C0 + 1, R1 - R0 + 1

# ---------------------------------------------------------------- 505c Randwald und Ausgaenge (Chef 04.11., 14:01, 14:06, „Vorgang 505c“;
# Zu 505 (Rand), Zu 505 (Ausgaenge) bei Tom): hinter dem Kartenrand steht Wald bis RAND_WEIT Kacheln (dort ist es schwarz: nebel.gd
# RAND_SCHWARZ, die Kamera haelt davor: kamera.gd am_rand); jeder Weg ueber den Rand laeuft weiter, biegt zur Seite und verliert sich
# unter den Kronen (alt endete er an einer Baumreihe, 27m.1), Baeche laufen gerade ins Dunkel (alt), ueber dem Hoehlenmund steigt Fels an.
RAND_WEIT = 11                       # Baeume bis hier (Kacheln hinter dem Rand)
RAND_E = 12                          # Bodenmaske so weit hinter dem Rand (wie AUS)
# 1022 (Chef 13.11., 10:15 und 10:16, Fund t282.5: „warum endet der Weg jetzt und wird eine Feldwiese? Warum geht der Weg nicht
# grundsaetzlich weiter und endet dann im Dunkel?“; „Der Weg endet mit einem Wald … macht halt keinen Sinn, dass der Weg endet“):
# jeder Weg ueber den Rand laeuft gerade weiter durch den Wald bis ins Dunkel (RAND_WEIT), kein Baum auf ihm, er biegt nicht ab
BIEG = 0.0                           # vorher 2.4: der Weg bog bis Tiefe 7 zur Seite und verschwand hinter Kronen
MAEANDER = 0.34                      # 1022 (Chef 13.11., 20:08): Weg hinter dem Rand geschwungen, nicht als Lineal
def rand_tiefe(c, r): return max(C0 - c, c - C1, R0 - r, r - R1)
def ausgaenge_rand():
    """Wege ueber den Kartenrand: je Lauf benachbarter Wegkacheln auf einer Randzeile (Seite, u0, u1), u in Kacheln laengs des Rands"""
    out = []
    for seite in 'NSWO':
        if seite in 'NS': cells = [(c, R0 if seite == 'N' else R1) for c in range(C0, C1 + 1)]
        else: cells = [(C0 if seite == 'W' else C1, r) for r in range(R0, R1 + 1)]
        lauf = []
        for (c, r) in cells + [(None, None)]:
            if c is not None and ch(c, r) == '=': lauf.append(c - C0 if seite in 'NS' else r - R0)
            elif lauf: out.append((seite, min(lauf), max(lauf) + 1)); lauf = []
    return out
AUSG = ausgaenge_rand() if KARTE in ('village', 'forest', 'deep_forest') else []
print('AUSGAENGE', KARTE, AUSG)
def rand_lage(seite, X, Y):
    """(u laengs des Rands, d Tiefe hinter dem Rand) in Kacheln aus X, Y (Kacheln ab C0, R0; Zahlen oder numpy)"""
    if seite == 'N': return X, -Y
    if seite == 'S': return X, Y - NR
    if seite == 'W': return Y, -X
    return Y, X - NC
def ss_np(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def bahn(seite, u0, u1, d):
    """Mitte und halbe Breite des Wegs hinter dem Rand bei Tiefe d (Zahl oder numpy): ab Tiefe 1 zur Kartenmitte hin gebogen,
    schmaler; Staerke bleibt bis ins Dunkel (1022: vorher verging sie ab Tiefe 6,5 unter den Kronen)"""
    laenge = NC if seite in 'NS' else NR
    m = (u0 + u1) / 2.0
    sg = 1.0 if m < laenge / 2.0 else -1.0
    # 1022 (Chef 13.11., 20:08: „die gerade Linie ist gottlos. Also ein bisschen verwurstelter … mit ein bisschen franzigeren Rand“;
    # 20:11 Tiefer Wald West „noch gerader“): ab einer halben Kachel hinter dem Rand schwingt der Weg sanft hin und her (bis 0,45
    # Kacheln, Welle rund 5 Kacheln, je Ausgang eigene Lage), am Rand selbst liegt er genau auf dem Weg der Karte
    ph = 6.283 * ((u0 * 0.618 + (0.37 if seite in 'NS' else 0.71)) % 1.0)
    mitte = m + sg * BIEG * ss_np(1.0, 7.0, d) + MAEANDER * ss_np(0.5, 2.5, d) * (np.sin(d * 1.15 + ph) + 0.35 * np.sin(d * 2.7 + 2.0 * ph))
    hb = ((u1 - u0) - 1) / 2.0 + 0.52
    return mitte, hb * (1 - 0.25 * ss_np(2.0, 8.0, d)), 1 - ss_np(RAND_WEIT - 0.5, RAND_E, d)
def im_gang(c, r, frei=0.9):
    """Kachel (c, r) hinter dem Rand liegt auf oder neben einem weiterlaufenden Weg (kein Baum)"""
    X, Y = c - C0 + 0.5, r - R0 + 0.5
    for seite, u0, u1 in AUSG:
        u, d = rand_lage(seite, X, Y)
        if d <= 0 or d > RAND_E: continue                              # 1022: frei bis ins Dunkel (vorher 9,5)
        mi, hb, _ = bahn(seite, u0, u1, d)
        if abs(u - float(mi)) < float(hb) + frei: return True
    return False
WATER = set('~h')                    # unter der Bruecke fliesst der Fluss weiter
# 1564: das Wasserfeld steht fuer alle Bauskripte in wasser.py (hoehle.py baut den Teich daraus), hier unveraendert
import sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import wasser
from wasser import hv, vnn
WIND = np.array([[1.0 if ROWS[min(max(r, R0), R1)][min(max(c, C0), C1)] in WATER else 0.0 for c in range(C0, C1 + 1)] for r in range(R0, R1 + 1)])
FELD = wasser.Feld(WIND)
wfield = FELD
def vh(X, Y):
    """Hoehe des Bodens: Boeschung zum Flussbett (-34 cm), Wasserspiegel -10 cm liegt bei w = 0,5"""
    return -34.0 * ss(0.4, 0.66, float(wfield(X, Y)))
# 348.6 Runde 10 (Helfer an Lauf 35: Baum an der Kirche stand im Fluss, Schilf lief ueber das Ufer ins Wasser): das Ufer folgt dem
# Rauschen bis 0,3 Kachel ueber die Kachelgrenze; Dinge entlang des Wasserfelds zum Land schieben, bis w unter der Grenze liegt
def kx(p): return (p.x - tx(C0)) / TS, -(p.y - ty(R0)) / TS        # Blender (cm) -> Kacheln
# 1564: Fusspunkte und Stegenden fuer pruef_wasser.py (<karte>-wasser.json; aendert nichts am Bau)
PRUEF_WASSER = dict(fuesse=[], enden=[])
def trocken(p, grenze=0.36, rad=0.0):
    q = trocken_(p, grenze, rad); PRUEF_WASSER['fuesse'].append(('ding', q.x, q.y)); return q
def trocken_(p, grenze=0.36, rad=0.0):
    """Punkt vom Wasser weg, bis der Boden flach ist (Boeschung ab w = 0,4), auch im Umkreis rad (Kacheln)"""
    q = p.copy()
    ring = [(0.0, 0.0)] + [(rad * math.cos(k * math.pi / 3), rad * math.sin(k * math.pi / 3)) for k in range(6)] if rad else [(0.0, 0.0)]
    for _ in range(40):
        X, Y = kx(q)
        if max(float(wfield(X + i, Y + j)) for i, j in ring) < grenze: break
        e = 0.05; gx = float(wfield(X + e, Y) - wfield(X - e, Y)); gy = float(wfield(X, Y + e) - wfield(X, Y - e))
        g = math.hypot(gx, gy) or 1.0
        q += Vector((-gx / g * 0.06 * TS, gy / g * 0.06 * TS, 0))          # Kachel-Y nach Sueden = Blender -y
    else:
        # Helfer an Runde 12 (Baum im Fluss bei kirche, nah): direkt am Fluss findet sich kein Umkreis von 1 Kachel ohne Wasser, der Punkt
        # pendelte am Ufer; dann mit halbem Umkreis weiter, bis der Stamm selbst trocken steht
        if rad > 0.2: return trocken_(q, grenze, rad * 0.5)
        if rad > 0: return trocken_(q, grenze, 0.0)
    return q
def ufer(p):
    """Fuss am Wasserrand, Hoehe auf Boden oder Wasserspiegel"""
    q = trocken_(p, 0.48); X, Y = kx(q)
    # 1564 (c): w < 0,48 trocken am Feld, das Bodennetz (Viertelkacheln, dazwischen linear) lag dort bis 10 cm unter dem Spiegel
    X, Y = FELD.auf_netz_trocken(vh, X, Y, 4, -10.0); q = Vector((tx(C0) + X * TS, ty(R0) - Y * TS, q.z))
    PRUEF_WASSER['fuesse'].append(('schilf', q.x, q.y))          # Wasserspiegel (-10 cm) bei w = 0,49: Fuss am Rand, nicht im Wasser (Helfer an Runde 10)
    return Vector((q.x, q.y, max(vh(X, Y), -10.0) - 3.0))
# am Wasser feiner (Viertelkacheln, Ufer folgt dem Rauschen), sonst halbe Kacheln; flach, wo es grob wird: keine Risse
# 348.6 (Runde 2a: Wasser am Ostrand lag als Platte auf der Wiese): Boden und Wasser 12 Kacheln ueber den Rand; bei 4 stand die
# Kante zur tieferen Wiese als schwarze Stufe im Bild (Kamera sieht weiter als der Waldring)
def chk(c, r): return ROWS[min(max(r, R0), R1)][min(max(c, C0), C1)]     # am Rand fortgesetzt wie wfield
AUS = 12
near = {(c, r) for r in range(R0 - AUS, R1 + AUS + 1) for c in range(C0 - AUS, C1 + AUS + 1)
        if any(chk(c + dc, r + dr) in WATER for dc in (-2, -1, 0, 1, 2) for dr in (-2, -1, 0, 1, 2))}
for r in range(R0 - AUS, R1 + AUS + 1):
    for c in range(C0 - AUS, C1 + AUS + 1):
        n = 4 if (c, r) in near else 2
        for j in range(n):
            for i in range(n):
                pts = []
                for (ex, ey) in ((i, j + 1), (i + 1, j + 1), (i + 1, j), (i, j)):
                    X, Y = c - C0 + ex / n, r - R0 + ey / n
                    pts.append(Vector((tx(C0) + X * TS, ty(R0) - Y * TS, vh(X, Y) if n == 4 else 0.0)))
                add_face(BODEN, pts, W1, [(p.x / (NC * TS), -p.y / (NR * TS)) for p in pts], m='boden')
# Maske
PX = 16; MW, MH = NC * PX, NR * PX
yy, xx = np.mgrid[0:MH, 0:MW].astype(np.float32); X = (xx + 0.5) / PX; Y = (yy + 0.5) / PX          # in Kacheln
def npn(cells, seed):
    rng = np.random.default_rng(seed); g = rng.random((int(NR * cells) + 3, int(NC * cells) + 3)).astype(np.float32)
    u, v = X * cells, Y * cells; i, j = np.floor(u).astype(int), np.floor(v).astype(int); fu, fv = u - i, v - j
    fu = fu * fu * (3 - 2 * fu); fv = fv * fv * (3 - 2 * fv)
    return (g[j, i] * (1 - fu) + g[j, i + 1] * fu) * (1 - fv) + (g[j + 1, i] * (1 - fu) + g[j + 1, i + 1] * fu) * fv
def fbm2(cells, seed): return 0.5 * npn(cells, seed) + 0.3 * npn(cells * 2, seed + 1) + 0.2 * npn(cells * 4, seed + 2)
# 348.6 Runde 6 (Chef 25.10., 09:06: Wege und Wiese zu rechtwinklig; 08:46 keine Kachelgrenzen): Kachelmasken an verzogenen
# Koordinaten gelesen (bis etwa 0,4 Kachel), so laufen Wege, Hoefe, Pflaster und Felder krumm; Haeuser und Wasser bleiben, wo sie stehen
XW = X + (fbm2(0.9, 21) - 0.5) * 1.1 + (fbm2(2.6, 23) - 0.5) * 0.35
YW = Y + (fbm2(0.9, 22) - 0.5) * 1.1 + (fbm2(2.6, 24) - 0.5) * 0.35
def tilemask(chars):
    m = np.zeros((NR, NC), np.float32)
    for r in range(NR):
        for c in range(NC):
            if ch(C0 + c, R0 + r) in chars: m[r, c] = 1
    return m
def up(m, blur):
    im = Image.fromarray((m * 255).astype(np.uint8)).resize((MW, MH), Image.NEAREST)
    if blur: im = im.filter(ImageFilter.GaussianBlur(blur))
    return np.asarray(im).astype(np.float32) / 255
def sst(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def wup(m, blur):
    a = up(m, blur)
    u = np.clip(XW * PX - 0.5, 0, MW - 1.001); v = np.clip(YW * PX - 0.5, 0, MH - 1.001)
    i, j = u.astype(int), v.astype(int); fu, fv = u - i, v - j
    return (a[j, i] * (1 - fu) + a[j, i + 1] * fu) * (1 - fv) + (a[j + 1, i] * (1 - fu) + a[j + 1, i + 1] * fu) * fv
# Weg: Mittelpunkte benachbarter Wegkacheln verbunden, Band halbe Breite 0,52 Kachel, gewellt (MapGround.kt:435)
pathc = [(c + 0.5, r + 0.5) for r in range(NR) for c in range(NC) if ch(C0 + c, R0 + r) in '=hDS!']
pset = set((int(a), int(b)) for a, b in pathc)
dist = np.full((MH, MW), 99.0, np.float32)
dd = np.full((MH, MW), 99.0, np.float32)
for r_ in range(NR):
    for c_ in range(NC):
        if ch(C0 + c_, R0 + r_) == 'D': dd = np.minimum(dd, np.hypot(X - c_ - 0.5, Y - r_ - 0.5))
kw = 0.4 + 1.0 * sst(0.6, 2.5, dd)                                     # Wege voll verzogen, an den Tueren kaum: enden dort
XP, YP = X + (XW - X) * kw, Y + (YW - Y) * kw
for (a, b) in pathc:
    for (dc, dr) in ((1, 0), (0, 1), (0, 0)):
        if dc == dr == 0 or (int(a) + dc, int(b) + dr) in pset:
            ax_, ay_, bx_, by_ = a, b, a + dc, b + dr
            vx, vy = bx_ - ax_, by_ - ay_; L2 = max(vx * vx + vy * vy, 1e-6)
            t = np.clip(((XP - ax_) * vx + (YP - ay_) * vy) / L2, 0, 1)
            dist = np.minimum(dist, np.hypot(XP - (ax_ + t * vx), YP - (ay_ + t * vy)))
# Tueren bekommen den Weg nicht: D ist Tuer (in der Hauswand); nur der Weg vor der Tuer
wob = (fbm2(1.3, 7) - 0.5) * 0.28 + (fbm2(0.45, 26) - 0.5) * 0.3       # Runde 6: Breite schwankt (Trampelpfad, Ausweichstellen)
path = 1 - sst(0.46 + wob, 0.56 + wob, dist)
path = sst(0.3, 0.6, np.asarray(Image.fromarray((path * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(PX * 0.3))).astype(np.float32) / 255)   # Ecken rund
cob = sst(0.45, 0.6, wup(tilemask('owmnl'), 6) + (fbm2(3.5, 8) - 0.5) * 0.35)
house = up(tilemask('^#DWM'), 0)
yard = sst(0.25, 0.5, wup(tilemask('^#DWMpby'), 10) + (fbm2(2.5, 9) - 0.5) * 0.4) * (1 - house)
bare = sst(0.66, 0.78, fbm2(0.7, 10)) * 0.8
field = sst(0.4, 0.6, wup(tilemask('cv'), 4) + (fbm2(3.0, 25) - 0.5) * 0.3)
WF = wfield(X, Y).astype(np.float32)                     # Wasser je Bildpunkt (Alpha der Maske: Tiefe fuer wasser.gdshader)
bank = sst(0.22, 0.4, WF)                                 # alt: Schlamm ab 0,36 (MUD), am Ufer dunkle Erde (Helfer: Gras stiess hart ans Wasser)
earth = np.clip(np.maximum.reduce([path, yard * 0.85, bare, field, bank]), 0, 1) * (1 - cob)
shade = wup(tilemask('T'), 14) * 0.6 + 0.25 * sst(0.55, 0.8, fbm2(1.5, 11))
shade = np.maximum(shade, sst(0.3, 0.5, WF) * 0.95)
if KARTE != 'village': shade = np.maximum(shade, wup(tilemask(','), 8) * 0.3)   # 490: hohes Gras dunkler (MapGround TALL_GRASS)
mask = np.stack([earth, cob, np.clip(shade, 0, 1), np.clip(WF, 0, 1)], 2)
Image.fromarray((mask * 255).astype(np.uint8)).save(MASKE)

# Wasser: Flaeche knapp unter dem Ufer, auch eine Kachel um den Fluss (das Ufer folgt dem Rauschen, der Boden deckt den Rest)
for r in range(R0 - AUS, R1 + AUS + 1):         # Helfer: Fluss lief am Kartenrand spitz aus; jetzt unter dem Waldring weiter
    for c in range(C0 - AUS, C1 + AUS + 1):
        if not any(chk(c + dc, r + dr) in WATER for dc in (-1, 0, 1) for dr in (-1, 0, 1)): continue
        x0, y0 = tx(c) - 2, ty(r) - TS - 2
        add_face(WASSER, [Vector((x0, y0, -10)), Vector((x0 + TS + 4, y0, -10)), Vector((x0 + TS + 4, y0 + TS + 4, -10)), Vector((x0, y0 + TS + 4, -10))],
                 W1, [((x0) / 200, y0 / 200), ((x0 + TS) / 200, y0 / 200), ((x0 + TS) / 200, (y0 + TS) / 200), (x0 / 200, (y0 + TS) / 200)], m='wasser')
# Schilf wie MapWoodIso.reeds/objects (D6.3, 27.5): am fernen Ufer (Land im Westen oder Norden), drei von vier Kacheln, nicht an der Bruecke;
# Halme dunkel unten, oliv, Spitzen strohfarben, Art 1 mit Rohrkolben; Material 'bluete_…': ohne Tusche wie die Blueten (sonst schwarze Striche)
REED_G = (lin(0x5A6E3A), lin(0x6A7440)); REED_STRAW = lin(0xA89A62); REED_DARK = lin(0x2A3420)
def reeds(c, r):
    west, north = ch(c - 1, r) != '~', ch(c, r - 1) != '~'
    v = int(h1(c, r, 40) * 6); kind = v % 3; rr = random.Random(1020 + v * 37 + c * 7 + r)
    ci = -0.82 if west else -0.3 - h1(c, r, 41) * 0.4; cj = -0.82 if north else -0.3 - h1(c, r, 42) * 0.4
    base = ufer(Vector((tx(c) + (1 + ci) * TS, ty(r) - (1 + cj) * TS, -10)))
    if float(wfield(*kx(base))) >= 0.48: PRUEF_WASSER["fuesse"].pop(); return   # 1564 (c): kein Ufer in Reichweite (Fluss am Kartenrand fortgesetzt): kein Schilf mitten im Fluss
    with use('bluete_schilf'):
        for b in range(26 + (v // 3) * 10 + kind * 4):
            rad = math.sqrt(rr.random()) * 0.14 * TS; a = rr.random() * 2 * math.pi
            p0 = ufer(base + Vector((math.cos(a) * rad, -math.sin(a) * rad * 0.8, 0)))     # Runde 10: jeder Halm am Ufer
            hgt = 80 + rr.random() * 70; lean = (0.03 + rr.random() * 0.12) * TS; la = a + (rr.random() - 0.5) * 0.8
            d = Vector((math.cos(la), -math.sin(la), 0)); side = Vector((-d.y, d.x, 0)) * 1.0
            pts = [p0 + d * lean * f * f + Vector((0, 0, f * hgt)) for f in (0.0, 0.35, 0.7, 1.0)]
            ws = (1.0, 0.8, 0.55, 0.0)
            for k in range(3):
                f0, f1 = k / 3, (k + 1) / 3
                c0 = mixc(mixc(REED_DARK, REED_G[kind == 2], min(1.0, f0 * 2.2)), REED_STRAW, min(0.8, max(0.0, (f0 - 0.6) * 2)))
                c1 = mixc(mixc(REED_DARK, REED_G[kind == 2], min(1.0, f1 * 2.2)), REED_STRAW, min(0.8, max(0.0, (f1 - 0.6) * 2)))
                q = [pts[k] - side * ws[k], pts[k] + side * ws[k], pts[k + 1] + side * ws[k + 1], pts[k + 1] - side * ws[k + 1]]
                n0 = len(DORF.V); DORF.V += q; DORF.F.append((n0, n0 + 1, n0 + 2, n0 + 3)); DORF.C += [c0, c0, c1, c1]
                DORF.UV.append([(0, 0)] * 4); DORF.M.append(CUR[0])
            if kind == 1 and b % 4 == 0:                                       # Rohrkolben: brauner Kolben unter der Spitze
                cylinder(DORF, p0 + d * lean * 0.5 + Vector((0, 0, hgt * 0.7)), 1.6, 12, 5, lin(0x5A3A22))
for r in range(R0, R1 + 1):
    for c in range(C0, C1 + 1):
        if ch(c, r) != '~' or h1(c, r, 39) < 0.25: continue
        if not (ch(c - 1, r) != '~' or ch(c, r - 1) != '~'): continue
        if any(ch(c + d, r) == 'h' or ch(c, r + d) == 'h' for d in (-1, 0, 1)): continue
        reeds(c, r)

# ---------------------------------------------------------------- Haeuser (MapTownIso.kt)
LOOKS = [dict(plaster=0x8C8270, timber=0x3E2E22, thatch=0x7A6C4E, moss=0.55, stoneTo=0.0),
         dict(plaster=0x82745A, timber=0x2C2018, thatch=0x6A5C42, moss=0.3, stoneTo=0.0),
         dict(plaster=0x86807A, timber=0x3A2C22, thatch=0x5E5644, moss=0.75, stoneTo=120.0)]
STYLE = {}
for k_, h_ in enumerate(K['haeuser']):
    STYLE[(h_['x'], h_['y'])] = (h_['dach'], h_['wand'], k_ % 3, h_.get('merkmal', 'NONE'))
def comps():
    seen = set(); out = []
    for r in range(R0, R1 + 1):
        for c in range(C0, C1 + 1):
            if ch(c, r) not in '^#DWM' or (c, r) in seen: continue
            st = [(c, r)]; seen.add((c, r)); cells = []
            while st:
                q = st.pop(); cells.append(q)
                for d in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    n = (q[0] + d[0], q[1] + d[1])
                    if n not in seen and ch(*n) in '^#DWM': seen.add(n); st.append(n)
            out.append(cells)
    return out
LIGHTS = []
def stone_tint(p, n, k=1.0):
    """Feldstein: am Fuss Moos und Feuchte"""
    g = ss(35, 0, p.z) * (0.4 + 0.6 * vn(p.x / 40 + p.y / 40, p.z / 20, 10))
    return sc(mixc(W1, (0.75, 0.95, 0.55), g * 0.8), k * (0.8 + 0.2 * ss(0, 60, p.z)))
def arch_pts(cx, hw, z0, spring, rise, n=12):
    """Rundbogen (Rechteck, oben Halbellipse) in (x, z), gegen den Uhrzeigersinn von Sueden gesehen; konvex"""
    return [(cx - hw, z0), (cx + hw, z0)] + [(cx + hw * math.cos(math.pi * k / n), spring + rise * math.sin(math.pi * k / n)) for k in range(n + 1)]
def clip(poly, cp):
    """Vieleck an einem konvexen Vieleck beschneiden (Sutherland-Hodgman), beide in (x, z)"""
    out = list(poly)
    for i in range(len(cp)):
        if not out: break
        a, b = cp[i], cp[(i + 1) % len(cp)]
        def sd(p): return (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
        inp, out = out, []
        for j in range(len(inp)):
            p, q = inp[j], inp[(j + 1) % len(inp)]
            dp, dq = sd(p), sd(q)
            if (dp >= 0) != (dq >= 0):
                t = dp / (dp - dq); out.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
            if dq >= 0: out.append(q)
    return out
def front_face(P, pts, y, col):
    """Flaeche in der Ebene y (Front nach Sueden), pts in (x, z) gegen den Uhrzeigersinn"""
    if len(pts) >= 3: add_face(P, [Vector((x, y, z)) for x, z in pts], col)
U = 1.733                                                   # cm je Hoeheneinheit in MapTownIso.kt (Traufe 150 = 2,6 m)
def arch_window(cx, yf, c):
    """Kirchenfenster wie MapTownIso.archWindow: tiefe Laibung unter Rundbogen, Bleiglas in Rauten (nachts Kerzenlicht)"""
    hw, z0, spring, rise = 0.16 * TS, 46 * U, 104 * U, 22 * U
    inner = arch_pts(cx, hw - 0.04 * TS, 51 * U, spring, rise - 5 * U)
    with use('weiss'): front_face(DORF, arch_pts(cx, hw, z0, spring, rise), yf - 1, lin(0x18161A))     # Laibung, dahinter Blei
    with use('feldstein'): box(DORF, (cx - hw - 6, yf - 10, z0 - 9), (cx + hw + 6, yf, z0), lambda p, n: sc(W1, 0.9))  # Sohlbank
    with use('weiss'):
        for i in range(-4, 8):
            for j in range(-6, 6):
                e = 0.09                                                                # Bleisteg (alt 0,05: am Handy Krümel)
                uv = [(i + e, j + e), (i + e, j + 1 - e), (i + 1 - e, j + 1 - e), (i + 1 - e, j + e)]   # (u, v) -> (a, b) spiegelt
                pts = [(cx + (u + v) / 2 * TS / 9, (90 + 22 * (u - v) / 2) * U) for u, v in uv]
                pane = clip(pts, inner)
                if len(pane) < 3: continue
                k = 0.9 + 0.2 * h1(i, j, 71)
                front_face(GLAS, pane, yf - 3, lambda p, n, k=k: sc(mixc(lin(0x1A2028), lin(0x4A5666), min(1.0, max(0.0, (p.z / U - 51) / 90)) * 0.7), k))
    LIGHTS.append(dict(art='fenster', pos=[cx, yf - 30, spring - 20]))
def facing(pts, want):
    """Flaeche so herum, dass ihre Normale zu want zeigt (Licht im Toon-Shader)"""
    n = (pts[1] - pts[0]).cross(pts[-1] - pts[0])
    return pts if n.dot(want) >= 0 else pts[::-1]
def arch_door(cx, yf, c):
    """Kirchentuer wie MapTownIso.archDoor: zwei Fluegel aus dunkler Eiche unter einem Rundbogen aus Stein, zwei Eisenbaender;
    der Bogen steht 10 cm vor der Wand (Laibung), damit die Tusche ihn umreisst"""
    hw, spring, rise, dy = 0.3 * TS, 92 * U, 34 * U, 10.0
    outer = arch_pts(cx, hw, 0, spring, rise); inner = arch_pts(cx, hw - 0.05 * TS, 0, spring, rise - 8 * U)
    po = [outer[1]] + outer[2:] + [outer[0]]; pi = [inner[1]] + inner[2:] + [inner[0]]   # rechts unten, Bogen, links unten
    def V(q, y): return Vector((q[0], y, q[1]))
    def ctr(q): return Vector((q[0] - cx, 0, q[1] - spring * 0.6))
    def stein(k, f): return lambda p, n: sc(lin(0x6A665E), f * (0.8 + 0.3 * h1(k, 3, 81)))      # Bogensteine wie alt 0x4A4640, je Stein heller/dunkler
    with use('weiss'):
        for k in range(len(po) - 1):
            add_face(DORF, facing([V(po[k], yf - dy), V(po[k + 1], yf - dy), V(pi[k + 1], yf - dy), V(pi[k], yf - dy)], Vector((0, -1, 0))), stein(k, 1.0))
            add_face(DORF, facing([V(po[k], yf), V(po[k + 1], yf), V(po[k + 1], yf - dy), V(po[k], yf - dy)], ctr(po[k])), stein(k, 0.85))
            add_face(DORF, facing([V(pi[k], yf), V(pi[k + 1], yf), V(pi[k + 1], yf - dy), V(pi[k], yf - dy)], -ctr(pi[k])), stein(k, 0.6))
    with use('weiss'): front_face(DORF, inner, yf - 1, lin(0x0E0A08))                                  # Fugen und Spalt (alt 0x0E0A08)
    # 348.6 (Helfer 25.10.: Tuer fast schwarz): Farbe auf weisser Flaeche wie alt mix(0x120C08, 0x4A3426), etwas heller
    # fuers Handy; je Fluegel 5 Bretter, Spalt in der Mitte
    with use('weiss'):
        hi = hw - 0.05 * TS; nb = 5; w = hi / nb
        for s_ in (-1, 1):
            for k in range(nb):
                a, b = cx + s_ * (1.4 + k * w), cx + s_ * (1.4 + (k + 1) * w - 0.9)
                pl = clip([(min(a, b), 0), (max(a, b), 0), (max(a, b), 400), (min(a, b), 400)], inner)
                v = 0.55 + (h1(k * s_, 0, 5) - 0.5) * 0.4
                front_face(DORF, pl, yf - 2, mixc(lin(0x3A2A1E), lin(0x7A5E46), v))
    with use('weiss'):
        for zz in (34 * U, 92 * U):
            band = clip([(cx - hw, zz - 2.5 * U), (cx + hw, zz - 2.5 * U), (cx + hw, zz + 2.5 * U), (cx - hw, zz + 2.5 * U)], inner)
            front_face(DORF, band, yf - 4, lin(0x24201C))
    with use('feldstein'): box(DORF, (cx - hw - 4, yf - 30, 0), (cx + hw + 4, yf, 9), lambda p, n: sc(W1, 0.95))         # Schwelle
    LIGHTS.append(dict(art='tuer', pos=[cx, yf - 60, 0]))
FASSADEN = {(f['x'], f['y']): f for f in K.get('fassaden', [])}
ROOFUSE = {}
BOXN = iter(range(10 ** 6))                                                     # Blumenkasten-Art reihum (Kachelzahlen fielen mod 3 zusammen)
def turned(M, fn, *a):
    """baut fn an der Front (Ursprung, Blick nach -Y) und setzt das Neue mit M an seinen Platz (Ostseite)"""
    n = (len(DORF.V), len(GLAS.V), len(LIGHTS))
    fn(*a)
    for P, k in ((DORF, n[0]), (GLAS, n[1])):
        for i in range(k, len(P.V)): P.V[i] = M @ P.V[i]
    for l in LIGHTS[n[2]:]: l['pos'] = list(M @ Vector(l['pos']))
def glockenturm(x1, ym, ridge, eave):
    # Glockenturm wie MapTownIso.kt: quadratisch aus Feldstein, 1,125 Kacheln vom Ostende auf dem First,
    # oben Schallloecher, Gesims, spitze Haube aus Schiefer (Turm 1,6 m ueber dem First, Haube 0,9 m)
    tcx = x1 + 6 - 1.125 * TS; hw = 0.525 * TS; top = ridge + 160
    with use('feldstein'):
        box(DORF, (tcx - hw, ym - hw, eave - 20), (tcx + hw, ym + hw, top), lambda p, n: sc(stone_tint(p, n), 1.05), sub=(2, 2, 6))
        box(DORF, (tcx - hw - 7, ym - hw - 7, top - 7), (tcx + hw + 7, ym + hw + 7, top + 3), lambda p, n: sc(W1, 0.7))
        # Kragen am Turmfuss: Stufe ueber dem First, damit die Tusche dort eine Kante findet (Helfer 25.10.: Linie fehlte)
        # Lauf 3: reicht bis ins Dach (Schiefer 54 Grad: an der Seite 1,4 x so tief wie breit), sonst schwebt die Stufe
        box(DORF, (tcx - hw - 4, ym - hw - 4, ridge - 1.45 * (hw + 4)), (tcx + hw + 4, ym + hw + 4, ridge + 14), lambda p, n: sc(stone_tint(p, n), 0.85))
    with use('weiss'):
        for (ax_, sgn) in ((0, -1), (0, 1), (1, -1), (1, 1)):
            lo, hi = [tcx - 0.24 * 2 * hw, ym - 0.24 * 2 * hw, top - 100], [tcx + 0.24 * 2 * hw, ym + 0.24 * 2 * hw, top - 38]
            f = (ym if ax_ == 0 else tcx) + sgn * hw
            lo[1 - ax_], hi[1 - ax_] = (f - 2, f + 2)
            box(DORF, tuple(lo), tuple(hi), lin(0x0C0A0A))
            # Schalllaeden: vier Holzlatten vor dem Dunkel, Sohlbank aus Stein darunter (Helfer 25.10.: nur schwarze Quadrate)
            for j in range(4):
                z0 = lo[2] + 6 + j * 14
                sl, sh_ = list(lo), list(hi); sl[2], sh_[2] = z0, z0 + 7
                sl[1 - ax_], sh_[1 - ax_] = sorted((f, f + sgn * 4))
                box(DORF, tuple(sl), tuple(sh_), lin(0x3A2C20))
            bl, bh = list(lo), list(hi); bl[2], bh[2] = lo[2] - 7, lo[2]
            bl[ax_] -= 4; bh[ax_] += 4
            bl[1 - ax_], bh[1 - ax_] = sorted((f, f + sgn * 6))
            box(DORF, tuple(bl), tuple(bh), lin(0x5E5A52))   # Sohlbank grau (weisses Material: sonst grell)
    with use('schiefer'):
        cs_ = [Vector((tcx - hw - 7, ym - hw - 7, top + 3)), Vector((tcx + hw + 7, ym - hw - 7, top + 3)),
               Vector((tcx + hw + 7, ym + hw + 7, top + 3)), Vector((tcx - hw - 7, ym + hw + 7, top + 3))]
        ap = Vector((tcx, ym, top + 130))   # spitzer als alt (50 Einheiten): die Kamera staucht Hoehen
        for k in range(4): add_face(DORF, [cs_[k], cs_[(k + 1) % 4], ap], lambda p, n: sc(lin(0x585C62), 2.4))
def markise(x0, x1, yf, dz=0.0, aus=0.7):
    # Markise des Ladens wie MapTownIso.kt: gestreiftes Tuch (0,15 Kachel von den Ecken) 0,7 Kacheln vor der Front,
    # vorn 45 cm tiefer, ausgefranster Saum, zwei Stangen (Masse alt * 1,73 cm)
    a0, a1, out = x0 + 0.15 * TS, x1 - 0.15 * TS, aus * TS
    ns = max(4, int((a1 - a0) / TS * 4))
    with use('stoff'):
        for k in range(ns):
            xa = a0 + (a1 - a0) * k / ns; xb = a0 + (a1 - a0) * (k + 1) / ns
            col = sc(lin(0x5A3A2A if k % 2 == 0 else 0x7A6E58), 2.2)
            add_face(DORF, [Vector((xa, yf, 222 + dz)), Vector((xa, yf - out, 177 + dz)), Vector((xb, yf - out, 177 + dz)), Vector((xb, yf, 222 + dz))], col)
            for j in range(3):                                                        # Saum
                xm = xa + (xb - xa) * j / 3; xn = xa + (xb - xa) * (j + 1) / 3; dl = 10 + 8 * h1(k * 3 + j, 4, 62)
                add_face(DORF, [Vector((xm, yf - out, 177 + dz)), Vector((xm, yf - out, 177 + dz - dl)), Vector((xn, yf - out, 177 + dz - dl)), Vector((xn, yf - out, 177 + dz))], sc(col, 0.8))
    # 348.6 Lauf 3 (Helfer 01:51: Stangenspitzen ragten in den Stoff): Stange 6 cm hinter dem Saum, endet am Tuch
    zt = 177 + dz + 45 * 6 / out
    with use('holz'):
        for xs in (a0 + 6, a1 - 6): box(DORF, (xs - 3, yf - out + 3, 0), (xs + 3, yf - out + 9, zt - 2), lin(0x2E2218))
def wirtsschild(sx, yf, dz=0.0):
    # Wirtshausschild wie MapTownIso.kt: Eisenarm aus der Front 1,15 Kacheln rechts der Tuer, Brett mit Krug darunter
    with use('weiss'):
        box(DORF, (sx - 2, yf - 0.62 * TS, 220 + dz), (sx + 2, yf, 226 + dz), lin(0x1E1C1A))
        for yy_ in (yf - 0.16 * TS, yf - 0.5 * TS): box(DORF, (sx - 1, yy_ - 1, 214 + dz), (sx + 1, yy_ + 1, 220 + dz), lin(0x1E1C1A))
    with use('bretter'):
        box(DORF, (sx - 2.5, yf - 0.54 * TS, 173 + dz), (sx + 2.5, yf - 0.12 * TS, 214 + dz), sc(lin(0x5A4430), 2.0))
    with use('weiss'):
        for sgn in (-1, 1):                                   # Krug auf beiden Seiten, hell auf dunklem Brett (Helfer 25.10.: Krug nicht zu sehen)
            xa, xb = sorted((sx + sgn * 2.5, sx + sgn * 4.5))
            box(DORF, (xa, yf - 0.40 * TS, 181 + dz), (xb, yf - 0.25 * TS, 205 + dz), lin(0xC8B07A))
            box(DORF, (xa, yf - 0.25 * TS, 186 + dz), (xb, yf - 0.20 * TS, 200 + dz), lin(0xC8B07A))
            box(DORF, (xa, yf - 0.42 * TS, 203 + dz), (xb, yf - 0.23 * TS, 207 + dz), lin(0xE8E0C8))
def kraeuter(x0, x1, yf, eave, vorn, c0):
    """664 (Chef 03.11., 16:04 zu Morwens Huette: „keine Erkennbarkeit bezüglich Kräuterbündel“): unter der Traufe eine Stange quer
    ueber die Front, daran kopfueber gebundene Kraeuterbuendel (Stiele oben, Schnur, Blattbuschel unten, gruen, graugruen,
    lavendel, gelb); ueber der Tuer frei. Masse in cm"""
    zs = eave - 22; ys = yf - 22
    with use('holz'):
        box(DORF, (x0 + 6, ys - 3, zs - 3), (x1 - 6, ys + 3, zs + 3), lin(0x4A3828))                                    # Stange
        for xs in (x0 + 10, x1 - 10): box(DORF, (xs - 2, ys - 2, zs), (xs + 2, yf, zs + 4), lin(0x3A2C20))           # Halter
    FARBE = [(0.42, 0.55, 0.30), (0.52, 0.58, 0.46), (0.50, 0.42, 0.62), (0.70, 0.62, 0.30), (0.36, 0.48, 0.28)]
    k = 0; x = x0 + 22
    while x < x1 - 20:
        c = c0 + int((x - x0) // TS)
        if 0 <= c - c0 < len(vorn) and vorn[c - c0] == 'D' and abs(x - (tx(c) + TS / 2)) < 50: x += 12; continue
        l = 26 + 14 * h1(k, c0, 71); top = zs - 3
        with use('weiss'): box(DORF, (x - 0.8, ys - 0.8, top - 8), (x + 0.8, ys + 0.8, top), lin(0x2A2420))           # Schnur
        with use('holz'): box(DORF, (x - 2.5, ys - 2.5, top - 18), (x + 2.5, ys + 2.5, top - 8), lin(0x6A5A3A))      # Stiele, gebunden
        with use('laub'):
            col = FARBE[k % len(FARBE)]
            for j in range(3):                                                                                     # Buschel nach unten breiter
                r_ = 4 + 2.2 * j
                blob(DORF, Vector((x + 1.5 * (h1(k, j, 72) - 0.5), ys, top - 18 - (j + 0.5) * l / 3)), r_, sc(col, 0.9 + 0.2 * h1(k, j, 73)), sub=1, squash=1.3, seed=k * 3 + j)
        k += 1; x += 17 + 6 * h1(k, c0, 74)
def house(cells, style):
    roof, walls, li, feat = style; lk = LOOKS[li]
    temple = feat == 'BELL_TOWER'                               # Kirche (MapTownIso.kt 5g): hoehere Traufe, Glockenturm
    cs = [c for c, _ in cells]; rs = [r for _, r in cells]
    c0, c1, r0, r1 = min(cs), max(cs), min(rs), max(rs)
    x0, x1 = tx(c0) + 6, tx(c1) + TS - 6
    yf = ty(r1) - TS + 18; yb = ty(r0) - 6                     # Vorderseite (Sued) mit Tueren und Fenstern
    W, D = x1 - x0, yb - yf; eave = 305.0 if temple else 260.0; ridge = eave + D / 2 * (1.25 if roof == 'STRAW' else 1.0)
    ptint = ratio(lk['plaster'], 0x8C8270); ttint = ratio(lk['timber'], 0x3E2E22)
    sto = max(lk['stoneTo'], 40.0)
    def wall_mat(): return 'feldstein' if walls == 'STONE' else ('bretter' if walls == 'PLANKS' else 'putz')
    def wall_tint(p, n):
        ao = 0.72 + 0.28 * ss(0, 90, p.z)                       # Feuchte am Fuss
        top = 1 - 0.18 * ss(eave - 40, eave, p.z)               # Schatten unter der Traufe
        if walls == 'STONE': return sc(stone_tint(p, n), top)
        if walls == 'PLANKS': return sc(mixc(W1, (0.8, 0.85, 0.7), ss(40, 0, p.z) * 0.6), ao * top)
        return sc(ptint, ao * top * (0.94 + 0.12 * vn(p.x / 80 + p.y / 80, p.z / 80, 13)))
    def window(cx, yf, box_ok, kind):
        """Fenster mit offenen Laeden (Front nach -Y bei yf); kind waehlt den Blumenkasten (Runde 6: drei Arten)"""
        zz = 100
        with use('balken'):
            box(DORF, (cx - 36, yf - 9, zz - 8), (cx + 36, yf + 2, zz + 80), ttint)
            box(DORF, (cx - 40, yf - 16, zz - 12), (cx + 40, yf - 5, zz - 6), ttint)                                   # Fensterbank
        with use('weiss'): box(GLAS, (cx - 28, yf - 10, zz), (cx + 28, yf - 6, zz + 72), lin(0x1A2028))
        with use('balken'):
            box(DORF, (cx - 2.5, yf - 13, zz), (cx + 2.5, yf - 9, zz + 72), ttint)
            box(DORF, (cx - 28, yf - 13, zz + 34), (cx + 28, yf - 9, zz + 38), ttint)
        with use('bretter'):                                                                                           # offene Laeden
            for s in (-1, 1):
                box(DORF, (cx + s * 38 - (0 if s > 0 else 30), yf - 12, zz - 2), (cx + s * 38 + (30 if s > 0 else 0), yf - 9, zz + 74), lambda p, n: sc(lin(0x5A4636), 2.6))
        if box_ok:                       # Blumenkasten, drei Arten (Chef 25.10., 08:42 und 09:06: nie alle gleich), je Haus gestreut
            kind = next(BOXN); art = kind % 3; FL = [0xC83A3A, 0xE8D8B0, 0xD8A030, 0xB04A8A, 0x8A6AC8, 0xE89A4A]
            if BRENNT[0]: art = -1      # ausgebranntes Haus (ausgebrannt()): kein Kasten, die Zählung der anderen Häuser bleibt
            if art == 0:                 # Holzkasten, Polster aus Laub, rot, weiss, gelb
                with use('holz'): box(DORF, (cx - 32, yf - 26, zz - 22), (cx + 32, yf - 9, zz - 8), W1)
                with use('laub'):
                    for k in range(5):
                        blob(DORF, Vector((cx - 24 + k * 12, yf - 18, zz - 4)), 7, (0.7, 1.0, 0.6), sub=1, seed=k + kind)
                with use('weiss'):
                    for k in range(6):
                        blob(DORF, Vector((cx - 26 + k * 10.5, yf - 22 + (k % 2) * 6, zz + 2)), 3.2, lin(FL[(k + kind) % 3]), sub=1, seed=k)
            elif art == 1:               # gestrichener Kasten, Efeu haengt ueber den Rand, rosa und lila
                with use('holz'): box(DORF, (cx - 34, yf - 24, zz - 20), (cx + 34, yf - 9, zz - 8), sc(lin(0x4E7A80), 2.6))     # blaugruen gestrichen
                with use('laub'):
                    for k in range(6):
                        blob(DORF, Vector((cx - 28 + k * 11.2, yf - 18, zz - 5)), 6, (0.5, 0.7, 0.45), sub=1, seed=k + 3 * kind)
                    for k in range(4):   # Ranken vor dem Kasten herab
                        x_ = cx - 26 + k * 17 + 4 * h1(k, kind, 31); l_ = 14 + 16 * h1(k, kind, 32)
                        blob(DORF, Vector((x_, yf - 26, zz - 14 - l_ / 2)), 3.5, (0.4, 0.58, 0.36), sub=1, squash=l_ / 7, seed=k + kind)   # Ranken dunkler, schmaler
                with use('weiss'):
                    for k in range(9):   # Blueten oben und an den Ranken
                        blob(DORF, Vector((cx - 27 + k * 6.8 + 2 * h1(k, kind, 33), yf - 22 - 4 * (k % 2), zz + 1 - 9 * (k % 3 == 2))), 3.4, lin(FL[3 + (k + kind) % 2]), sub=1, seed=k)
            elif art == 2:               # drei Tontoepfe mit Kraeutern, weisse Bluetchen
                for k in range(3):
                    px_ = cx - 22 + k * 22; hk = 12 + 4 * h1(k, kind, 34)
                    with use('weiss'):
                        cylinder(DORF, Vector((px_, yf - 18, zz - 6)), 6.5, hk, 8, lin(0xA0583A), r2=8)
                    with use('laub'):
                        blob(DORF, Vector((px_, yf - 18, zz - 6 + hk + 5)), 7.5, (0.65, 0.95, 0.55), sub=1, squash=1.3, seed=k + 5 * kind)
                    with use('weiss'):
                        for j in range(2):
                            blob(DORF, Vector((px_ - 4 + 8 * j, yf - 22, zz - 6 + hk + 10 + 3 * j)), 2.4, lin(0xF0EAD8), sub=1, seed=j)
        LIGHTS.append(dict(art='fenster', pos=[cx, yf - 30, zz + 40]))
    def wall(o, U, nu):
        # Sockel aus Feldstein, darueber die Wand
        with use('feldstein'): grid(DORF, o, U, Vector((0, 0, sto)), nu, 2, stone_tint)
        with use(wall_mat()): grid(DORF, o + Vector((0, 0, sto)), U, Vector((0, 0, eave - sto)), nu, 4, wall_tint)
    nx = max(2, int(W / 60))
    wall(Vector((x0, yf, 0)), Vector((W, 0, 0)), nx)
    wall(Vector((x1, yb, 0)), Vector((-W, 0, 0)), nx)
    for xs, sgn in ((x0, -1), (x1, 1)):                                                                       # Giebel
        a = Vector((xs, yf if sgn > 0 else yb, 0)); U = Vector((0, D * sgn, 0))
        wall(a, U, max(2, int(D / 60)))
        g0 = Vector((xs, yf, eave)); g1 = Vector((xs, yb, eave)); g2 = Vector((xs, (yf + yb) / 2, ridge))
        tri = [g0, g1, g2] if sgn > 0 else [g1, g0, g2]
        with use('bretter' if walls != 'STONE' else 'feldstein'): add_face(DORF, tri, wall_tint if walls == 'STONE' else sc(ttint, 1.6))
    # Fachwerk: Balken vor der Wand
    if walls == 'TIMBER':
        with use('balken'):
            nb = max(1, int(round(W / 110)))
            for xs in [x0 + k * (W / nb) for k in range(nb + 1)]:
                box(DORF, (xs - 7, yf - 5, sto), (xs + 7, yf + 1, eave), ttint)
            for zz in (sto + 4, 150, eave - 8):
                box(DORF, (x0 - 4, yf - 5, zz - 6), (x1 + 4, yf + 1, zz + 6), ttint)
            for k in range(nb):
                if k % 3 == 2: continue
                a = x0 + k * (W / nb); b = a + W / nb
                ln = math.hypot(b - a - 14, eave - 158)
                M = Matrix.Translation(((a + b) / 2, yf - 2, (150 + eave) / 2 + 2)) @ Matrix.Rotation(math.atan2(eave - 158, b - a - 14) * (1 if k % 2 else -1), 4, 'Y')
                box(DORF, (-ln / 2, -2.5, -5), (ln / 2, 2.5, 5), ttint, M=M)
            for xs in (x0, x1):                                             # Eckpfosten hinten
                box(DORF, (xs - 7, yb - 1, sto), (xs + 7, yb + 5, eave), ttint)
    # Tueren und Fenster wie das alte Bild (MapTownIso.facades im Export): vorn aus dem Innenraum, wo es einen gibt
    fa = FASSADEN.get((c0, r1))
    vorn = fa['vorn'] if fa and len(fa['vorn']) == c1 - c0 + 1 else ''.join(ch(c, r1) if ch(c, r1) in 'DW' else '#' for c in range(c0, c1 + 1))
    seite = fa['seite'] if fa else ''
    # 664 (Chef 03.11., 16:04: bei zwei Kacheln Breite „nicht ein Block Tür, ein Block Holz, sondern die Tür dann mittig rein“;
    # 08.11., 15:28 „immer noch so ein halbes Haus“): die einzige Tuer eines schmalen Hauses steht in der Mitte der Front
    mitte = len(vorn) == 2 and sorted(vorn) == ['#', 'D'] and not temple
    for c in range(c0, c1 + 1):
        t = vorn[c - c0]; cx = tx(c) + TS / 2
        if mitte:
            if t != 'D': continue
            cx = (x0 + x1) / 2
        if temple and t in 'DW':
            (arch_door if t == 'D' else arch_window)(cx, yf, c)
        elif t == 'D':
            with use('balken'): box(DORF, (cx - 44, yf - 9, 0), (cx + 44, yf + 2, 212), ttint)                               # Rahmen
            with use('bretter'):
                box(DORF, (cx - 35, yf - 11, 0), (cx + 35, yf - 7, 200), lambda p, n: sc(lin(0x7A5A42), 2.2))
            with use('weiss'):
                for zz in (50, 150):
                    box(DORF, (cx - 33, yf - 13, zz - 4), (cx + 22, yf - 10, zz + 4), lin(0x2A2622))                     # Eisenbaender
                box(DORF, (cx + 22, yf - 15, 100), (cx + 28, yf - 10, 110), lin(0x6A6050))                                # Riegel
            with use('feldstein'): box(DORF, (cx - 48, yf - 30, 0), (cx + 48, yf, 9), lambda p, n: sc(W1, 0.95))           # Schwelle
            LIGHTS.append(dict(art='tuer', pos=[cx, yf - 60, 0]))
        elif t == 'W':
            window(cx, yf, (c * 7 + r1) % 3 == 0, 0)
    if feat == 'HUT': kraeuter(x0, x1, yf, eave, vorn, c0)
    # 348.6 Runde 6 (Chef 25.10., 09:06: Fenster an der Ostseite fehlen): Ostseite wie MapTownIso (side, von hinten nach vorn)
    for k, t in enumerate(seite):
        if t != 'W': continue
        ys = yb - (k + 0.5) * D / len(seite)
        ys = min(yb - 76, max(yf + 92, ys)) if D > 300 else (yf + yb) / 2   # Laeden (je 68 cm) bleiben auf der Wand; schmale Giebel: mittig
        M = Matrix.Translation((x1, ys, 0)) @ Matrix.Rotation(math.radians(90), 4, 'Z')
        if temple: turned(M, arch_window, 0, 0, c1)
        else: turned(M, window, 0, 0, (c1 * 5 + k) % 2 == 0, 0)
    # Dach (Satteldach, Traufe vorn und hinten, Ueberstand 32 cm)
    o = 32.0; th = 34.0 if roof == 'STRAW' else 10.0
    rm = dict(STRAW='stroh', SHINGLE='schindel', SLATE='schiefer', BLUE='schiefer', RED='ziegel')[roof]
    nvar = dict(schindel=3, schiefer=2, ziegel=2).get(rm, 1); vk = ROOFUSE.get(rm, 0) % nvar; ROOFUSE[rm] = vk + 1   # Runde 6: nie zwei Daecher gleich
    if vk: rm = rm + str(vk + 1)
    def roof_tint(p, n):
        lowh = ss(ridge - 30, eave, p.z)                          # unten feuchter (Moos)
        mo = lk['moss'] * lowh * ss(0.45, 0.7, vn(p.x / 70, p.y / 50 + p.z / 40, 22))
        if roof == 'STRAW':
            base = ratio(lk['thatch'], 0x6A5C42)
            base = mixc(base, (0.95, 0.95, 0.92), ss(eave + 40, ridge, p.z) * 0.35)          # zum First grau
            return mixc(base, (0.6, 0.85, 0.4), mo * 0.7)
        if roof == 'BLUE': return mixc((0.93, 0.96, 1.02), (0.8, 0.95, 0.6), mo * 0.5)
        return mixc(W1, (0.75, 0.95, 0.55), mo * 0.5)
    ym = (yf + yb) / 2; dz = (eave - (ridge - eave) * o / (D / 2))
    with use(rm):
        for y_e, sgn in ((yf - o, 1), (yb + o, -1)):
            e = Vector((x0 - o, y_e, dz)); rv = Vector((x0 - o, ym, ridge + th * 0.3))
            U = Vector((W + 2 * o, 0, 0)); V = rv - e
            nu, nv = max(4, int((W + 2 * o) / 40)), max(4, int(V.length / 30))
            # UV laengs der Dachschraege (Reihen parallel zur Traufe)
            for i in range(nu):
                for j in range(nv):
                    a = e + U * (i / nu) + V * (j / nv) + Vector((0, 0, th)); b = e + U * ((i + 1) / nu) + V * (j / nv) + Vector((0, 0, th))
                    c_ = e + U * ((i + 1) / nu) + V * ((j + 1) / nv) + Vector((0, 0, th)); d = e + U * (i / nu) + V * ((j + 1) / nv) + Vector((0, 0, th))
                    q = [a, b, c_, d] if sgn > 0 else [b, a, d, c_]
                    uvs = [((p.x) / 200, ((p - e - Vector((0, 0, th))).project(V).length) / 200) for p in q]
                    add_face(DORF, q, roof_tint, uvs)
            # Traufkante (Dicke), zerzaust beim Stroh
            q = [e, e + U, e + U + Vector((0, 0, th)), e + Vector((0, 0, th))]
            if sgn < 0: q = [e + U, e, e + Vector((0, 0, th)), e + U + Vector((0, 0, th))]
            add_face(DORF, q, lambda p, n: sc(roof_tint(p, n), 0.55), [(p.x / 200, p.z / 60) for p in q])
        for xs, sgn in ((x0 - o, -1), (x1 + o, 1)):   # Ortgang: Dachdicke an den Giebeln
            for y_e in (yf - o, yb + o):
                a = Vector((xs, y_e, dz)); b = Vector((xs, ym, ridge + th * 0.3))
                q = [a, b, b + Vector((0, 0, th)), a + Vector((0, 0, th))]
                if (sgn > 0) == (y_e < ym): q = q[::-1]
                add_face(DORF, q, lambda p, n: sc(roof_tint(p, n), 0.5))
        box(DORF, (x0 - o, ym - 12, ridge + th * 0.3 - 4), (x1 + o, ym + 12, ridge + th * 0.3 + 14), lambda p, n: sc(roof_tint(p, n), 0.75))
    if roof != 'STRAW' and not temple:  # Schornstein (Kirche ohne, MapTownIso.kt) (Feldstein, oben verrusst)
        cx = x0 + W * 0.72
        with use('feldstein'):
            box(DORF, (cx - 22, ym + 10, ridge - 60), (cx + 22, ym + 54, ridge + 72), lambda p, n: sc(W1, 1 - 0.55 * ss(ridge, ridge + 72, p.z)), sub=(1, 1, 3))
        with use('weiss'): box(DORF, (cx - 14, ym + 18, ridge + 72), (cx + 14, ym + 46, ridge + 74), lin(0x0A0806))
        LIGHTS.append(dict(art='rauch', pos=[cx, ym + 32, ridge + 76]))
    if temple: glockenturm(x1, ym, ridge, eave)
    if feat == 'AWNING': markise(x0, x1, yf)
    if feat == 'INN_SIGN':
        dc = next((c for c in range(c0, c1 + 1) if ch(c, r1) == 'D'), c0)
        sx = tx(dc) + 1.15 * TS
        wirtsschild(sx, yf)
    # Holzstoss an der Giebelseite
    if not temple and (c0 + r0) % 2 == 0:
        with use('holz'):
            for k in range(14):
                yy_ = yf + 20 + (k % 7) * 15; zz_ = 8 + (k // 7) * 15
                cylinder(DORF, Vector((x1 + 10, yy_, zz_)), 7, 0.1, 6, lambda p, n: sc(lin(0x8A6A48), 2.0), cap=False)
                M = Matrix.Translation((x1 + 30, yy_, zz_)) @ Matrix.Rotation(math.radians(90), 4, 'Y')
                box(DORF, (-24, -7, -7), (24, 7, 7), lambda p, n: sc(W1, 0.8 + 0.3 * h1(k, 3, 9)), M=M)
    return (c0, c1, r0, r1)
HOUSES = []
# 376 (Chef 27.10., 12:42, Archiv): Häuser 3 bis 8 Grad gedreht, auf ihren Kacheln, Tür zum Weg: gedreht um die Schwelle der Tür
# (Mitte der Türkachel an der Front), so bleibt die Tür am Weg; Richtung nach Lage, HAUS_DREH=0 wie bisher
DREH = float(os.environ.get('HAUS_DREH', '1'))
def house_gedreht(cells, st, bau=None):
    n = len(LIGHTS)
    res = (bau or house)(cells, st)
    c0, c1, r0, r1 = res
    if DREH and st[3] != 'BELL_TOWER':                          # Kirche bleibt gerade (Glockenturm am Platz)
        dc = next((c for c in range(c0, c1 + 1) if ch(c, r1) == 'D'), (c0 + c1) // 2)
        piv = Vector((tx(dc) + TS / 2, ty(r1) - TS + 18, 0))
        a = (3.0 + 5.0 * h1(c0, r0, 41)) * (1 if (c0 * 7 + r0 * 3) % 2 else -1) * DREH
        M = Matrix.Translation(piv) @ Matrix.Rotation(math.radians(a), 4, 'Z') @ Matrix.Translation(-piv)
        for P in (DORF, GLAS):
            for i in range(len(P.V)): P.V[i] = M @ P.V[i]
        for l in LIGHTS[n:]: l['pos'] = list(M @ Vector(l['pos']))
        print('HAUS %d,%d gedreht %.1f Grad' % (c0, r0, a))
    return res
# 376 (Chef 27.10., 12:42, Archiv): Probehaus aus dem freien Dorfbausatz von Quaternius (medieval-village-megakit, CC0; laden mit
# PAKETE=medieval-village-megakit cc0_laden.sh) mit unseren Texturen und Toenungen statt der Bausatz-Texturen, auf den Kacheln
# eines unserer Haeuser: PROBEHAUS=<spalte>,<zeile> (Haus aus karten.json), CC0=<ordner>. Raster 2 m: 3 Teile breit, 2 tief,
# Masstab so, dass die Front die Kacheln fuellt (bei 4 Kacheln 0,77: Geschoss 2,4 m wie unsere Traufe 2,6 m)
PROBE = tuple(int(v) for v in os.environ.get('PROBEHAUS', '3,12').split(',')) if os.environ.get('PROBEHAUS', '3,12') else None   # Chef 22:14: bleibt Gwennas Haus; PROBEHAUS= ohne
KIT_MAT = dict(MI_Plaster='putz', MI_WoodTrim='balken', MI_WoodTrim_Wear='balken', MI_MetalOrnaments='balken', MI_Brick='feldstein',
               MI_RedBrick='feldstein', MI_UnevenBrick='feldstein', MI_RockTrim='feldstein', MI_RoundTiles='ziegel', MI_WindowGlass='glas')
def kit_teil(name, M, tint, mat=None):
    """liest ein Teil des Bausatzes (Meter, Blick nach -Y), setzt es mit M (cm) ein; Flaechen mit unserem Material und Toenung"""
    import glob
    d = glob.glob(glob.escape(os.path.expanduser(os.environ.get('CC0', '~/cc0'))) + '/medieval-village-megakit/*/glTF')[0]
    vor = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=d + '/' + name + '.gltf')
    neu = [o for o in bpy.data.objects if o not in vor]
    for o in neu:
        if o.type != 'MESH': continue
        me = o.data; W = M @ Matrix.Scale(100.0, 4) @ o.matrix_world
        for poly in me.polygons:
            km = me.materials[poly.material_index].name.split('.')[0] if me.materials else ''
            m = (mat or KIT_MAT).get(km, KIT_MAT.get(km, 'putz'))
            pts = [W @ me.vertices[me.loops[li].vertex_index].co for li in poly.loop_indices]
            if m == 'glas':
                with use('weiss'): add_face(GLAS, pts, lin(0x1A2028))
            else:
                with use(m): add_face(DORF, pts, tint[m])
                if poly.use_smooth: DORF.S.add(len(DORF.F) - 1)
    for o in neu: bpy.data.objects.remove(o, do_unlink=True)
def probehaus(cells, style):
    roof, walls, li, feat = style; lk = LOOKS[li]
    cs = [c for c, _ in cells]; rs = [r for _, r in cells]
    c0, c1, r0, r1 = min(cs), max(cs), min(rs), max(rs)
    x0, x1 = tx(c0) + 6, tx(c1) + TS - 6
    yf = ty(r1) - TS + 18; yb = ty(r0) - 6
    s = (x1 - x0) / 600.0                                       # 3 Teile zu 2 m
    cx, cy = (x0 + x1) / 2, yf + 200 * s                        # Front an der Front unserer Haeuser, 2 Teile tief
    ptint = ratio(lk['plaster'], 0x8C8270); ttint = ratio(lk['timber'], 0x3E2E22)
    def putz(p, n): return sc(ptint, (0.72 + 0.28 * ss(0, 90, p.z)) * (0.94 + 0.12 * vn(p.x / 80 + p.y / 80, p.z / 80, 13)))
    def ziegel(p, n): return mixc(W1, (0.8, 0.95, 0.6), 0.3 * vn(p.x / 120, p.y / 120, 21))
    tint = dict(putz=putz, balken=ttint, feldstein=lambda p, n: stone_tint(p, n), ziegel=ziegel)
    def at(x, y, z, a, sz=1.0): return (Matrix.Translation((cx + x * 100 * s, cy + y * 100 * s, z * 100 * s)) @ Matrix.Rotation(math.radians(a), 4, 'Z')
                                        @ Matrix.Scale(s, 4) @ Matrix.Diagonal((1, 1, sz, 1)))
    # Fehlerrunde 376 (Helfer 19:02): auf 3,0 m haengt die Traufe 0,52 m tiefer und 0,76 m vor der Wand und verdeckt in unserer
    # Draufsicht Tuerbogen und Fensteroberkanten. PROBE_KNIE=<m> hebt Dach und Giebel ueber einen Kniestock aus Putz und macht das Dach
    # flacher (PROBE_NEIGUNG, Hoehe des Dachs), damit der First nicht waechst; 0 = Bausatz wie gedacht
    knie = float(os.environ.get('PROBE_KNIE', '0')); neig = float(os.environ.get('PROBE_NEIGUNG', '1'))
    zd = 3.0 + knie
    front = ['Wall_Plaster_Window_Wide_Flat', 'Wall_Plaster_Door_Round', 'Wall_Plaster_Window_Wide_Flat']
    for i, w in enumerate(front):                               # Sued (Front, Blick -Y)
        kit_teil(w, at(-2 + 2 * i, -2, 0, 0), tint)
        if 'Window' in w: kit_teil('Window_Wide_Flat1', at(-2 + 2 * i, -2, 0, 0), tint)
    kit_teil('Door_1_Round', at(-0.51, -2, 0, 0), tint)
    if os.environ.get('PROBE_HINTEN', '1') == '1':              # Chef 22:16 A2: Rueckseite mit Fenstern wie vorn, Mitte glatt
        for i in range(3):
            kit_teil('Wall_Plaster_Straight_Base' if i == 1 else 'Wall_Plaster_Window_Wide_Flat', at(2 - 2 * i, 2, 0, 180), tint)
            if i != 1: kit_teil('Window_Wide_Flat1', at(2 - 2 * i, 2, 0, 180), tint)
    else:
        for i in range(3): kit_teil('Wall_Plaster_Straight_Base' if i != 1 else 'Wall_Plaster_Window_Thin_Round', at(2 - 2 * i, 2, 0, 180), tint)   # Nord
        kit_teil('Window_Thin_Round1', at(0, 2, 0, 180), tint)
    mitte = os.environ.get('PROBE_MITTE', '1') == '1'           # Chef 22:16 „376 A2“ (Frage 19:38): Giebelfenster mittig (Fensterteil in der Mitte, halbe Wand je Seite)
    for sgn in (-1, 1):                                         # Ost, West: Giebelseiten
        if mitte:
            kit_teil('Wall_Plaster_Window_Thin_Round', at(3 * sgn, 0, 0, 90 * sgn), tint)
            for e in (-1, 1): kit_teil('Wall_Plaster_Straight_Base', at(3 * sgn, 1.5 * e, 0, 90 * sgn) @ Matrix.Diagonal((0.5, 1, 1, 1)), tint)
            kit_teil('Window_Thin_Round1', at(3 * sgn, 0, 0, 90 * sgn), tint)
        else:
            for j, w in enumerate(['Wall_Plaster_Window_Thin_Round', 'Wall_Plaster_Straight_Base']):
                kit_teil(w, at(3 * sgn, (-1 + 2 * j) * sgn, 0, 90 * sgn), tint)
            kit_teil('Window_Thin_Round1', at(3 * sgn, -1 * sgn, 0, 90 * sgn), tint)
        kit_teil('Roof_Front_Brick4', at(3 * sgn, 0, zd, 90 * sgn, neig), tint)
        for e in (-1, 1):
            kit_teil('Corner_Exterior_Wood', at(3 * sgn, 2 * e, 0, 0), tint)
            if knie > 0: kit_teil('Corner_Exterior_Wood', at(3 * sgn, 2 * e, 3.0, 0, knie / 3.0), tint)
    if knie > 0:                                                # Kniestock: glatte Wand, Unterkante in der Wandkrone
        for i in range(3):
            for y, a in ((-2, 0), (2, 180)): kit_teil('Wall_Plaster_Straight', at(-2 + 2 * i, y, 3.0, a, (knie + 0.12) / 3.12), tint)
        for sgn in (-1, 1):
            for j in range(2): kit_teil('Wall_Plaster_Straight', at(3 * sgn, (-1 + 2 * j) * sgn, 3.0, 90 * sgn, (knie + 0.12) / 3.12), tint)
    kit_teil('Roof_RoundTiles_4x6', at(0, 0, zd, 90, neig), tint)
    # Schornstein (Helfer 19:02: steckte bis auf 0,35 m im Dach): Kopf 1 m ueber der Dachflaeche an seiner Stelle (Dach 4x6: First 3,72 m
    # ueber dem Fuss, Traufe 0,52 m darunter, halbe Tiefe 2,76 m)
    dach = zd + neig * (3.72 - (3.72 + 0.52) * 0.7 / 2.76); kz = dach + 1.0 - 3.0
    kit_teil('Prop_Chimney2', at(1.8, 0.7, kz, 0), tint)
    LIGHTS.append(dict(art='rauch', pos=[cx + 180 * s, cy + 70 * s, (kz + 3.0) * 100 * s]))
    LIGHTS.append(dict(art='tuer', pos=[cx, yf - 60, 0]))
    for x in (-2, 2): LIGHTS.append(dict(art='fenster', pos=[cx + x * 100 * s, yf - 30, 170 * s]))
    print('PROBEHAUS %d,%d Masstab %.3f Kniestock %.2f Neigung %.2f Schornstein %.2f' % (c0, r0, s, knie, neig, kz))
    return (c0, c1, r0, r1)
# 348.6 (Chef 27.10., 22:14 an Sokrates): „Die anderen Häuser mit Innenraum am bisherigen Raumdesign mit Fenstern ausrichten“:
# Gasthaus, Laden, Aeltester, Tempel aus dem Bausatz wie Gwennas Haus (gleicher Masstab, Wandhoehe 2,26 m), Fenster je Wand aus
# ihrem Raum (Zeilen in karten.json): Suedwand aus der untersten Zeile, Nordwand aus der obersten, Ost/West aus den Spalten, je an
# derselben Stelle der Wandlaenge (wie MapTownIso.windowsFromRoom, jetzt alle vier Seiten); die Tuer mitten auf der Tuerkachel
# (dort fuehrt der Ausgang hinein), Kamin ueber der Feuerstelle des Raums ('Z' in der Rueckwand). Glatte Wandstuecke fuellen die
# Luecken (beliebig breit), Fenster und Tuer bleiben 2 m breit. Gedreht wie die anderen (376). KITHAUS=0: wie bisher
KITHAUS = os.environ.get('KITHAUS', '1') == '1'
S_KIT = (4 * TS - 12) / 600.0                                   # wie Gwennas Haus (4 Kacheln, 3 Teile)
RAUM = {}                                                       # Tuerkachel im Dorf -> Raum
for a_ in K.get('ausgaenge', []):
    z_ = KARTEN['karten'].get(a_['ziel']['karte'])
    if z_ and z_.get('art') == 'INTERIOR': RAUM[(a_['x'], a_['y'])] = z_
def wand_plan(L, oeffnungen, tuer=None):
    """Teile einer Wand der Laenge L (Bausatz-m, Mitte 0): Tuer an ihrer Stelle, Fenster an ihrer Stelle (Anteil 0..1),
    ueberlappende Fenster zusammen, vor die Tuer geschoben; dazwischen glatte Stuecke. Liste (mitte, breite, art)"""
    B = 2.0; rand = 0.0                                         # Fenster an den Enden bis an die Ecke wie bei Gwenna (Helfer 23:09: Putzstreifen)
    teile = []
    if tuer is not None: teile.append([tuer, B, 'D'])
    for t in sorted(oeffnungen):
        u = -L / 2 + t * L
        u = max(-L / 2 + B / 2 + rand, min(L / 2 - B / 2 - rand, u))
        if tuer is not None and abs(u - tuer) < B:               # nicht in die Tuer: auf die Seite des Fensters
            u = tuer + (B if u >= tuer else -B)
            if abs(u) > L / 2 - B / 2 - rand + 1e-6: continue    # passt neben der Tuer nicht mehr hin
        w = next((q for q in teile if q[2] == 'W' and abs(q[0] - u) < B), None)
        if w: w[0] = (w[0] + u) / 2; continue                   # zwei Fenster dicht beieinander: eines dazwischen
        teile.append([u, B, 'W'])
    teile.sort()
    out = []; x = -L / 2
    for m_, b_, k_ in teile + [[L / 2 + B / 2, B, None]]:
        g = (m_ - b_ / 2) - x
        if g > 0.3:
            n = max(1, round(g / B))
            for i in range(n): out.append((x + g * (i + 0.5) / n, g / n, '#'))
        elif g > 0.005 and out:                                 # schmale Luecke: das Teil davor wird breiter
            c_, b0, k0 = out[-1]; out[-1] = (c_ + g / 2, b0 + g, k0)
        elif g > 0.005: m_, b_ = m_ - g / 2, b_ + g              # am Wandanfang: dieses Teil wird breiter
        if k_: out.append((m_, b_, k_)); x = m_ + b_ / 2
    return out
def schieferdach(M, yl):
    """348.6 Lauf 3 (Helfer 01:51: Blech am Turmfuss schwarz wie ein Loch, unten gezackt): der Tempel traegt Schiefer wie im alten
    Spiel (Story.kt: SLATE) als glattes Dach in der Form des Bausatzdachs (Roof_RoundTiles: Traufe +-2,757 m auf -0,1 m, Reihenkanten
    54 Grad, First 3,7 m; gemessen), so schneidet der Turm eine gerade Linie. Masse in Metern des Bausatzes, M wie fuer das Teil"""
    xe, k, th = 2.757, 1.365, 0.12
    def z(x): return 3.70 - k * abs(x)
    def W(x, y, dz=0.0): return M @ Vector((x * 100, y * 100, (z(x) + dz) * 100))
    hang = math.hypot(1.0, k)
    def tint(p, n): return mixc(W1, (0.75, 0.95, 0.55), 0.3 * ss(0.5, 0.75, vn(p.x / 70, p.y / 50 + p.z / 40, 22)))
    nu, nv = 16, 6
    with use('schiefer'):
        su, sv = M.to_scale()[1], M.to_scale()[0]               # Laenge gestreckt (L / lang), quer s
        for sg in (-1, 1):
            nach_aussen = M.to_3x3() @ Vector((sg * k, 0, 1))
            for i in range(nu):
                for j in range(nv):
                    y0, y1 = -yl + 2 * yl * i / nu, -yl + 2 * yl * (i + 1) / nu
                    x0, x1 = sg * xe * (1 - j / nv), sg * xe * (1 - (j + 1) / nv)
                    kq = [(x0, y0), (x0, y1), (x1, y1), (x1, y0)]
                    q = [W(x, y) for x, y in kq]
                    if (q[1] - q[0]).cross(q[-1] - q[0]).dot(nach_aussen) < 0: kq = kq[::-1]; q = q[::-1]
                    uvs = [(y * 100 * su / 200, (xe - abs(x)) * hang * 100 * sv / 200) for x, y in kq]   # Reihen parallel zur Traufe
                    add_face(DORF, q, tint, uvs)
            # Traufkante und Unterseite (Dicke 12 cm)
            for (ya, yb) in ((-yl + 2 * yl * i / nu, -yl + 2 * yl * (i + 1) / nu) for i in range(nu)):
                e = [W(sg * xe, ya), W(sg * xe, yb), W(sg * xe, yb, -th), W(sg * xe, ya, -th)]
                add_face(DORF, facing(e, M.to_3x3() @ Vector((sg, 0, 0))), lambda p, n: sc(tint(p, n), 0.55))
            for y_, sy in ((-yl, -1), (yl, 1)):                 # Ortgang an den Giebeln
                e = [W(sg * xe, y_), W(0, y_), W(0, y_, -th), W(sg * xe, y_, -th)]
                add_face(DORF, facing(e, M.to_3x3() @ Vector((0, sy, 0))), lambda p, n: sc(tint(p, n), 0.5))
            u = [W(sg * xe, -yl, -th), W(sg * xe, yl, -th), W(0, yl, -th), W(0, -yl, -th)]
            add_face(DORF, facing(u, Vector((0, 0, -1))), lambda p, n: sc(tint(p, n), 0.35))
        # Firstleiste
        box(DORF, (-12, -yl * 100, 362), (12, yl * 100, 378), lambda p, n: sc(tint(p, n), 0.75), sub=(1, 8, 1), M=M)
def kithaus(cells, style):
    roof, walls, li, feat = style; lk = LOOKS[li]
    temple = feat == 'BELL_TOWER'
    cs = [c for c, _ in cells]; rs = [r for _, r in cells]
    c0, c1, r0, r1 = min(cs), max(cs), min(rs), max(rs)
    dc = next(c for c in range(c0, c1 + 1) if ch(c, r1) == 'D')
    zeilen = RAUM[(dc, r1)]['zeilen']; w, h = len(zeilen[0]), len(zeilen)
    x0, x1 = tx(c0) + 6, tx(c1) + TS - 6
    yf = ty(r1) - TS + 18
    s = S_KIT; L = (x1 - x0) / (100 * s)
    cx, cy = (x0 + x1) / 2, yf + 200 * s
    stein = walls == 'STONE'
    pre = 'Wall_UnevenBrick_' if stein else 'Wall_Plaster_'
    glatt = pre + ('Straight' if stein else 'Straight_Base')
    # Rundziegel wie Gwenna, Farbe nach Dachart getoent (Helfer 23:09: Schiefer, Schindel auf der Rundziegelform ergaben Treppen;
    # 23:24: eigene graue und braune Rundziegel zeigten abends Rippen wie Wellblech, Gwennas Ziegel nicht)
    # 23:35: rot getoent wurde braun statt grau; jetzt dieselbe Ziegeltextur wie Gwennas, nur in Grau und Braun
    rm = dict(RED='ziegel2', SHINGLE='ziegelbraun', SLATE='ziegelgrau', BLUE='ziegelgrau').get(roof, 'ziegel2')
    farbe = W1
    mat = dict(KIT_MAT, MI_RoundTiles=rm)
    ptint = ratio(lk['plaster'], 0x8C8270); ttint = ratio(lk['timber'], 0x3E2E22)
    def putz(p, n): return sc(ptint, (0.72 + 0.28 * ss(0, 90, p.z)) * (0.94 + 0.12 * vn(p.x / 80 + p.y / 80, p.z / 80, 13)))
    def dach(p, n): return tuple(a * b for a, b in zip(mixc(W1, (0.8, 0.95, 0.6), 0.3 * vn(p.x / 120, p.y / 120, 21)), farbe))
    tint = dict(putz=putz, balken=ttint, feldstein=lambda p, n: stone_tint(p, n), ziegel2=dach, ziegelgrau=dach, ziegelbraun=dach)
    def at(x, y, z, a, sx=1.0, sy=1.0, sz=1.0):
        return (Matrix.Translation((cx + x * 100 * s, cy + y * 100 * s, z * 100 * s)) @ Matrix.Rotation(math.radians(a), 4, 'Z')
                @ Matrix.Scale(s, 4) @ Matrix.Diagonal((sx, sy, sz, 1)))
    knie = 0.8 if temple else 0.0                               # Kirche hoeher (alt: Traufe 305 statt 260)
    zd = 3.0 + knie
    fenster = 'Window_Thin_Round' if temple else 'Window_Wide_Flat'
    def wand(plan, y, a, giebel=False):
        """plan entlang der Wand von links nach rechts (von aussen gesehen); y Abstand der Wand von der Mitte"""
        art = 'Window_Thin_Round' if giebel or temple else fenster
        for u, b, k in plan:
            if a == 0: p = (u, -y)
            elif a == 180: p = (-u, y)
            elif a == 90: p = (y, u)
            else: p = (-y, -u)
            if k == 'D':
                kit_teil(pre + 'Door_Round', at(*p, 0, a), tint, mat)
                kit_teil('Door_1_Round', at(*p, 0, a) @ Matrix.Translation((-51, 0, 0)), tint, mat)
            elif k == 'W':
                kit_teil(pre + art, at(*p, 0, a, b / 2.0), tint, mat)
                kit_teil(art + '1', at(*p, 0, a, b / 2.0), tint, mat)
            else:
                kit_teil(glatt, at(*p, 0, a, b / 2.0), tint, mat)
            if knie > 0: kit_teil(pre + 'Straight', at(*p, 3.0, a, b / 2.0, 1, (knie + 0.12) / 3.12), tint, mat)
    def anteile(seq): return [(i - 0.5) / (len(seq) - 2) for i in range(1, len(seq) - 1) if seq[i] == 'W']
    sued, nord = zeilen[h - 1], zeilen[0]
    ost = ''.join(r[w - 1] for r in zeilen); west = ''.join(r[0] for r in zeilen)
    ud = (tx(dc) + TS / 2 - cx) / (100 * s)
    vorn = wand_plan(L, anteile(sued), ud)
    wand(vorn, 2, 0)
    wand(wand_plan(L, [1 - t for t in anteile(nord)]), 2, 180)             # von aussen gesehen: Ost links
    wand(wand_plan(4.0, [1 - t for t in anteile(ost)]), L / 2, 90, True)    # von aussen: Sued links (Zeilen von Nord)
    wand(wand_plan(4.0, anteile(west)), L / 2, -90, True)
    for sgn in (-1, 1):
        kit_teil('Roof_Front_Brick4', at(L / 2 * sgn, 0, zd, 90 * sgn), tint, mat)
        # 348.6 Häuser (Helfer 23:5x: Holzecken am Tempel wie ein Wohnhaus): Steinhaus mit Steinecken
        ecke = 'Corner_Exterior_Brick' if stein else 'Corner_Exterior_Wood'
        for e in (-1, 1):
            kit_teil(ecke, at(L / 2 * sgn, 2 * e, 0, 0), tint, mat)
            if knie > 0: kit_teil(ecke, at(L / 2 * sgn, 2 * e, 3.0, 0, 1, 1, knie / 3.0), tint, mat)
    lang = float(os.environ.get('KIT_DACH', '6' if L < 7.0 else '8'))   # KIT_DACH=6: immer das Dach 4x6 wie Gwenna, gestreckt
    basis = 'Roof_RoundTiles_4x%d' % lang
    if temple: schieferdach(at(0, 0, zd, 90, 1, L / lang), 4.84 if lang == 8 else 3.79)
    else: kit_teil(basis, at(0, 0, zd, 90, 1, L / lang), tint, mat)
    first = (zd + 3.72) * 100 * s
    herd = [(i - 0.5) / (w - 2) for i in range(1, w - 1) if nord[i] == 'Z']
    if herd and not temple:                                     # Kamin ueber der Feuerstelle, hinten am Dach
        u = -L / 2 + sum(herd) / len(herd) * L; yc = 0.7   # wie Gwenna (Helfer 23:09: bei 1,3 nur ein Stummel hinter dem First)
        kz = zd + (3.72 - (3.72 + 0.52) * yc / 2.76) + 1.0 - 3.0
        kit_teil('Prop_Chimney2', at(u, yc, kz, 0), tint, mat)
        LIGHTS.append(dict(art='rauch', pos=[cx + u * 100 * s, cy + yc * 100 * s, (kz + 3.0) * 100 * s]))
    if temple: glockenturm(cx + L / 2 * 100 * s, cy, first, zd * 100 * s)
    if feat == 'AWNING':                                        # Bausatzdach reicht 0,57 m vor bis 1,87 m: Tuch kuerzer statt tiefer (Helfer 23:09: auf Kopfhoehe)
        # 348.6 Häuser (Helfer 23:5x: die Markise verdeckt die Tuer oben, hoeher stoesst sie ans Dach): je ein Tuch links und rechts
        # der Tuer, die Tuer bleibt frei (Tuerteil 1,2 m breit; markise zieht 0,15 Kacheln Rand ab). Lauf 1 (Helfer 01:3x: Stange und Saum
        # standen in der Schraegsicht vor der Tuer): die Vorderkante liegt 0,5 Kacheln vor der Wand und wandert schraeg gesehen so weit
        # zur Seite; frei = halbe Tuer plus Auskragung
        # Lauf 3 (Helfer 01:51: von Westen stand eine Stange vor der linken Tuerkante): die Haeuser stehen 3 bis 8 Grad gedreht, die
        # Ansicht von Suedwesten trifft die Front bis 53 Grad schraeg; frei = halbe Tuer plus 1,6 Auskragungen plus Stange
        xt = cx + ud * 100 * s; frei = 0.6 * 100 * s + 1.6 * 0.5 * TS + 9
        if xt - frei - x0 > 0.6 * TS: markise(x0, xt - frei + 0.15 * TS, yf, 0, 0.5)
        if x1 - xt - frei > 0.6 * TS: markise(xt + frei - 0.15 * TS, x1, yf, 0, 0.5)
    if feat == 'INN_SIGN':                                      # Bausatzdach: Arm unter der Traufe; links der Tuer auf der glatten Wand
        u = next((u for u, b, k in vorn[::-1] if k == '#' and u < ud), ud - 1.5)   # (Helfer 23:09: rechts verdeckte es von Suedost die Tuer)
        wirtsschild(cx + u * 100 * s, yf, -42)
    LIGHTS.append(dict(art='tuer', pos=[tx(dc) + TS / 2, yf - 60, 0]))
    for u, b, k in vorn:
        if k == 'W': LIGHTS.append(dict(art='fenster', pos=[cx + u * 100 * s, yf - 30, 170 * s]))
    print('KITHAUS %d,%d %s Laenge %.2f vorn %s' % (c0, r0, RAUM[(dc, r1)]['id'], L, ' '.join('%s%.2f/%.2f' % (k, u, b) for u, b, k in vorn)))
    return (c0, c1, r0, r1)
# Ausgebranntes Haus (Borins Schmiede 30/13, Chef 09.12., 22:22 und 10.12., 10:48: „natürlich muss … das Dorf in der Gebietskarte
# ausgebrannt aussehen“; Zacharias): Feld „zustand“: „ausgebrannt“ am Haus in karten.json (Kapitel 2 baut es wieder auf). Das Haus wird
# wie sonst gebaut, dann verkohlt: Wände nach oben schwärzer (Ruß über Tür und Fenstern), das Dach in der Mitte eingestürzt mit
# verkohlten Sparren, drinnen Asche; Glas schwarz und ohne Schein, kein Licht an Tür und Fenstern, kein Rauch aus dem Kamin.
ZUSTAND = {(h_['x'], h_['y']): h_.get('zustand', '') for h_ in K['haeuser']}
DACHSTOFF = {'stroh', 'schindel', 'schindel2', 'schindel3', 'schiefer', 'schiefer2', 'ziegel', 'ziegel2', 'ziegelgrau', 'ziegelbraun'}
def verdichten(P, behalten):
    """nur die Flächen [behalten] (Indizes) bleiben, Punkte und Farben mit"""
    V, C, F, UV, M, S, B = [], [], [], [], [], set(), {}
    for i in behalten:
        n0 = len(V); f = P.F[i]
        V += [P.V[k] for k in f]; C += [P.C[k] for k in f]; F.append(tuple(range(n0, n0 + len(f))))
        UV.append(P.UV[i]); M.append(P.M[i])
        if i in P.S: S.add(len(F) - 1)
        if i in P.B: B[len(F) - 1] = P.B[i]
    P.V, P.C, P.F, P.UV, P.M, P.S, P.B = V, C, F, UV, M, S, B
BRENNT = [False]
def ausgebrannt(cells, st, *bau):
    n = len(LIGHTS)
    BRENNT[0] = True
    try: res = house_gedreht(cells, st, *bau)
    finally: BRENNT[0] = False
    del LIGHTS[n:]                                              # niemand wohnt hier: kein Schein an Tür und Fenstern, kein Kaminrauch
    xs = [v.x for v in DORF.V]; ys = [v.y for v in DORF.V]; zs = [v.z for v in DORF.V]
    mx, my = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2; rx, ry = (max(xs) - min(xs)) / 2, (max(ys) - min(ys)) / 2
    dach_z = min(v.z for f, m in zip(DORF.F, DORF.M) if m in DACHSTOFF for v in (DORF.V[k] for k in f)) if any(m in DACHSTOFF for m in DORF.M) else max(zs) * 0.7
    asche = lin(0x6A625A); russ = lin(0x3A332D); holzkohle = lin(0x2E2620)
    def kohle(c, v):
        h = ss(40, dach_z, v.z)                                 # unten Feldstein mit Ruß, nach oben verkohlt (Stein bleibt lesbar)
        f = 0.70 - 0.25 * h + 0.18 * (vn(v.x / 60, v.y / 60 + v.z / 45, 77) - 0.5)
        return mixc(sc(c, max(0.2, f)), russ, 0.10 + 0.30 * h)
    behalten = []
    for i, (f, m) in enumerate(zip(DORF.F, DORF.M)):
        mitte = sum((DORF.V[k] for k in f), Vector()) / len(f)
        loch = (((mitte.x - mx) / (rx * 0.62)) ** 2 + ((mitte.y - my) / (ry * 0.85)) ** 2) < 1.0 + 0.35 * (vn(mitte.x / 70, mitte.y / 70, 78) - 0.5)
        if m in DACHSTOFF and loch: continue                    # eingestürzt
        behalten.append(i)
        for k in f: DORF.C[k] = kohle(DORF.C[k], DORF.V[k])
    verdichten(DORF, behalten)
    for f, uv, m in zip(GLAS.F, GLAS.UV, GLAS.M):               # Fenster: Glas zersprungen, dahinter schwarz, kein Nachtschein
        with use('weiss'): add_face(DORF, [GLAS.V[k] for k in f], lin(0x0E0C0B), uv)
    GLAS.V, GLAS.C, GLAS.F, GLAS.UV, GLAS.M, GLAS.S = [], [], [], [], [], set()
    with use('erde'):                                           # Asche auf dem Boden drinnen (durch das Dachloch zu sehen)
        add_face(DORF, [Vector((mx - rx * 0.9, my - ry * 0.85, 4)), Vector((mx + rx * 0.9, my - ry * 0.85, 4)),
                        Vector((mx + rx * 0.9, my + ry * 0.85, 4)), Vector((mx - rx * 0.9, my + ry * 0.85, 4))], asche)
    with use('balken'):                                         # verkohlte Sparren und Firstbalken über dem Loch, zwei abgebrochen
        for j, u in enumerate((-0.45, -0.15, 0.15, 0.45)):
            x = mx + u * rx; lang = 0.9 if j % 3 else 0.45
            box(DORF, (x - 7, my - ry * lang, dach_z - 6), (x + 7, my + ry * 0.9, dach_z + 8), holzkohle)
        # K1-134 (Chef 01.01.: „da schwebt ein Dachbalken bei Borins Schmiede im Nirgendwo“): er lag nach max(zs) auf Höhe des Schornsteins.
        # Jetzt unter dem First des stehenden Dachs und in ihm verankert
        dach = [DORF.V[k] for f, m in zip(DORF.F, DORF.M) if m in DACHSTOFF for k in f]
        first = max(v.z for v in dach)
        li = [v.x for v in dach if v.z > first - 30 and v.x < mx]; re_ = [v.x for v in dach if v.z > first - 30 and v.x > mx]
        print('FIRST %.0f, Schornstein %.0f, links bis %s, rechts ab %s, mx %.0f rx %.0f' % (first, max(zs), max(li) if li else None, min(re_) if re_ else None, mx, rx))
        box(DORF, (max(li) - 60, my - 8, first - 34), (min(re_) + 60, my + 8, first - 20), holzkohle)
    print('AUSGEBRANNT %d,%d Dach ab %.0f cm, %d Flächen' % (res[0], res[2], dach_z, len(DORF.F)))
    return res
for cells in comps():
    st = next((v for (sx, sy), v in STYLE.items() if (sx, sy) in cells), None) or ('STRAW', 'TIMBER', 0, 'NONE')
    if PROBE in cells: fn, a_ = probehaus, (cells, st)
    elif KITHAUS and any((c, r) in RAUM for c, r in cells): fn, a_ = house_gedreht, (cells, st, kithaus)
    else: fn, a_ = house_gedreht, (cells, st)
    if any(ZUSTAND.get(q) == 'ausgebrannt' for q in cells): fn, a_ = ausgebrannt, (cells, st) + tuple(a_[2:])
    HOUSES.append(gruppe('haus', min(cells)[0], min(cells, key=lambda q: (q[1], q[0]))[1], fn, *a_))

# ---------------------------------------------------------------- Dinge auf dem Platz
def tile_c(c, r): return Vector((tx(c) + TS / 2, ty(r) - TS / 2, 0))
def well(c, r):
    """Chef 25.10., 18:06 (Lauf 46): „Brunnendach verkehrt, Brunnen nicht offen in der Mitte“: der Schacht ist offen (Ring mit
    Innenwand, unten dunkles Wasser), das Satteldach faellt vom First nach aussen ab wie alt (MapTownIso.well)"""
    p = tile_c(c, r)
    n = 20
    with use('feldstein'):
        cylinder(DORF, p, 62, 74, n, lambda q, n_: stone_tint(q, n_), cap=False)
        cylinder(DORF, p + Vector((0, 0, 74)), 66, 9, n, lambda q, n_: sc(W1, 1.1), cap=False)
        for k in range(n):                                            # Kranz oben: Ring zwischen Innenwand und Aussenkante
            a0 = 2 * math.pi * k / n; a1 = 2 * math.pi * (k + 1) / n
            add_face(DORF, [p + Vector((math.cos(a) * rr, math.sin(a) * rr, 83)) for a, rr in ((a0, 48), (a0, 66), (a1, 66), (a1, 48))], sc(W1, 1.1))
    with use('weiss'):
        for k in range(n):                                            # Innenwand nach innen gewandt, nach unten dunkler
            a0 = 2 * math.pi * k / n; a1 = 2 * math.pi * (k + 1) / n
            add_face(DORF, [p + Vector((math.cos(a) * 48, math.sin(a) * 48, z)) for a, z in ((a1, 10), (a0, 10), (a0, 83), (a1, 83))],
                     lambda q, n_: mixc(lin(0x050607), lin(0x3A3630), ss(10, 83, q.z) ** 1.5))
        cylinder(DORF, p + Vector((0, 0, 28)), 48, 0.1, n, lin(0x0A1214), cap=True)   # Wasser tief im Schacht
    # Runde 5 (Helfer Runde 3: von NW „Balken ragt vor dem Giebel heraus“): die Giebel hingen 13 cm vor den Pfosten, darunter
    # stand der First 2 cm ueber; jetzt sitzt der Giebel aussen auf den Pfosten (x ±65), First endet darin, nur das Dach steht ueber
    with use('balken'):
        for s in (-1, 1): box(DORF, (p.x + s * 58 - 7, p.y - 7, 70), (p.x + s * 58 + 7, p.y + 7, 240), W1)
        box(DORF, (p.x - 64, p.y - 5, 167), (p.x + 64, p.y + 5, 177), W1)                    # Welle zwischen den Pfosten
        box(DORF, (p.x - 64, p.y - 6, 234), (p.x + 64, p.y + 6, 246), W1)                    # First auf den Pfosten
        box(DORF, (p.x + 65, p.y - 3, 168), (p.x + 72, p.y + 3, 176), lin(0x2A2622))         # Kurbel aus Eisen: Zapfen, Arm, Griff
        box(DORF, (p.x + 72, p.y - 2.5, 138), (p.x + 76, p.y + 2.5, 176), lin(0x2A2622))     # (Runde 5b, Helfer: Kurbel nicht lesbar)
        with use('holz'): box(DORF, (p.x + 72, p.y - 24, 136), (p.x + 78, p.y + 2.5, 142), sc(W1, 1.2))
    with use('schindel'):
        for s in (-1, 1):                                             # Innenkante am First (z 248), Traufe aussen (z 206)
            M = Matrix.Translation((p.x, p.y + s * 34, 227)) @ Matrix.Rotation(math.radians(-32 * s), 4, 'X')
            box(DORF, (-76, -40, -3), (76, 40, 4), W1, M=M)
    with use('bretter'):                                              # Giebel zu wie alt (Helfer: offener Giebel las sich als Pultdach mit Stock)
        for gx in (-65, 65):
            add_face(DORF, [Vector((p.x + gx, p.y + yy, zz)) for yy, zz in ((-56, 210), (56, 210), (0, 243))], sc(W1, 0.8))
    # Helfer Runde 3: „Eimer am Stab statt Seil“: Seil duenn und dunkel, auf der Welle aufgewickelt, Eimer am Buegel
    SEIL = lin(0x4A3C28)
    with use('weiss'):
        box(DORF, (p.x - 14, p.y - 7, 165), (p.x + 14, p.y + 7, 179), SEIL)                  # Wicklung auf der Welle
        box(DORF, (p.x - 0.8, p.y - 0.8, 121), (p.x + 0.8, p.y + 0.8, 166), SEIL)
        for s in (-1, 1): box(DORF, (p.x + s * 12.5 - 0.8, p.y - 0.8, 106), (p.x + s * 12.5 + 0.8, p.y + 0.8, 116), lin(0x2A2622))
        for s in (-1, 1):                                             # Buegel aus Eisen: zwei Schraegen zum Seil
            M = Matrix.Translation((p.x + s * 6.5, p.y, 118.5)) @ Matrix.Rotation(math.radians(-58 * s), 4, 'Y')
            box(DORF, (-0.8, -0.8, -6), (0.8, 0.8, 6), lin(0x2A2622), M=M)
    with use('holz'): cylinder(DORF, p + Vector((0, 0, 92)), 12, 22, 10, lambda q, n: sc(W1, 0.9 if abs(q.z - 100) > 3 else 0.4))
    # Testbitte t78 (Helfer: Brunnendach schneidet in den linken Marktstand, beide zu dicht): der Brunnen war 1,3 m breit, breiter als
    # eine Kachel; alt (MapTownIso.well) Ring 0,36 Kachel, Dach 0,96 lang: im Grundriss auf 0,7 wie alt, Hoehen bleiben
    for i, v in enumerate(DORF.V): DORF.V[i] = Vector((p.x + (v.x - p.x) * 0.7, p.y + (v.y - p.y) * 0.7, v.z))
    LIGHTS.append(dict(art='brunnen', pos=[p.x, p.y, 0]))
CLOTH = [(0x5A3A2A, 0x7A6E58), (0x3E4A3A, 0x6E6A52), (0x4A3A4E, 0x7A7060)]
def stall(c, r, k):
    p = tile_c(c, r) + Vector((TS / 2, 0, 0))
    w, d = 100, 45
    with use('bretter'):
        box(DORF, (p.x - w, p.y - d, 74), (p.x + w, p.y + d, 82), W1)
        box(DORF, (p.x - w + 5, p.y - d + 5, 0), (p.x + w - 5, p.y + d - 5, 74), (0.8, 0.8, 0.8))
    # Chef 25.10., 18:06 (Lauf 46): Dach „nicht auf Stand, sondern schwebt auf einer Seite“: das Tuch fiel nach Norden, die hohen
    # Pfosten standen aber im Norden; jetzt wie alt (MapTownIso.stall) hinten hoch, vorn (Sueden) tief, jeder Pfosten reicht genau ans Tuch
    neig = 14
    with use('holz'):
        for sx in (-1, 1):
            for sy in (-1, 1):
                box(DORF, (p.x + sx * (w - 4) - 4, p.y + sy * (d + 10) - 4, 0),
                    (p.x + sx * (w - 4) + 4, p.y + sy * (d + 10) + 4, 222 + sy * (d + 10) * math.tan(math.radians(neig))), W1)
    a, b = CLOTH[k % 3]
    M = Matrix.Translation((p.x, p.y, 222)) @ Matrix.Rotation(math.radians(neig), 4, 'X')
    ns = 9; sw_ = (2 * w + 30) / ns
    with use('stoff'):
        for k_ in range(ns):
            col = sc(lin(a if k_ % 2 else b), 3.0)
            box(DORF, (-w - 15 + k_ * sw_, -d - 25, 0), (-w - 15 + (k_ + 1) * sw_, d + 25, 3), col, M=M)
            box(DORF, (-w - 15 + k_ * sw_ + 2, -d - 25, -14 - 6 * h1(k_, k, 3)), (-w - 15 + (k_ + 1) * sw_ - 2, -d - 23, 0), col, M=M)
    ware = k % 3
    with use('weiss'):
        for i in range(8):
            x = p.x - w + 20 + i * 24
            if ware == 0:
                for j in range(5): blob(DORF, Vector((x + (j % 3) * 7 - 7, p.y - 18 + (j // 3) * 12, 90 + 5 * (j // 3))), 6.5, lin(0x9A2A1A) if (i + j) % 3 else lin(0x7A9A3A), sub=1, seed=i * 7 + j)
            elif ware == 1:
                blob(DORF, Vector((x, p.y - 8, 92)), 11, lin(0xB08A50), sub=1, squash=0.6, seed=i)
            else:
                cylinder(DORF, Vector((x, p.y - 10, 82)), 9, 16, 8, lin(0x8A4A2E), r2=7)
    # Saecke; Helfer an Lauf 80: im Schatten des Dachs las sich die Kugel als graue Scheibe, „halb durchsichtig“: hoeher, heller,
    # oben Hals mit Schnur und Zipfel, damit der Umriss ein Sack ist
    # Helfer an Lauf 84 (wie Ei mit Zipfel, noch graubeige): unten breiter und sackt ab, waermer
    # Helfer an Lauf 88 (zwei gestapelte Klumpen wie Glocke oder Kuerbis, ohne Bodenschatten, Knoten am Pfosten wie aufgehaengt):
    # ein Stueck gedreht (Fuss flach, Bauch, Hals, oben aufgestellter Zipfel), Fuss dunkler, Schattenfleck darunter, weg vom Pfosten
    # Helfer an Lauf 89 (Glocke oder Zwiebel mit Kugelknauf, senfgelb wie Kaese, das Hellste auf dem Platz; Schattenfleck las sich als
    # dickere Umrisslinie): Schultern statt Kuppel, ueber der Schnur ein ausgefranster Stoffschopf statt Kugel, Jute graubraun,
    # Schatten breiter und zum Rand hin heller
    # Helfer an Lauf 91 (blind besser als 89; Schatten harte Ellipse nach rechts unten gegen die Sonne, Hals klein und eckig,
    # beide gleich, abends grau): Schatten nur als Fuss am Boden (den Wurf macht die Sonne), Hals und Schopf voller, runder,
    # zwei Groessen und Neigungen, Jute waermer
    # Helfer an Lauf 93 (blind klar besser als 91; beide Saecke gleich, kaum Bodenschatten, wie aufgeklebt): der kleine niedriger,
    # breiter abgesackt und dunkler, Fussschatten weiter und zur Mitte dunkler
    with use('stoff'):
        for s, h, c in ((-1, 0.72, 0x96784E), (1, 1.0, 0xA88A60)):
            sack(DORF, Vector((p.x + s * (w + 36), p.y + d - 14, 0)), lin(c), s, h)
# 4.3 Marktplatz (Chef 06.12., 22:43: geklonte Staende, uniform, langweilig; 07.12.: frei gestellt, jeder Stand in eigener
# Richtung, Wege frei): Staende aus dem Fantasy Props MegaKit (Quaternius, CC0, ~/cc0 wie raum.py); Aufbau, Plane, Toenung und
# Ware je Haendler in markt.json. Farben je Ecke aus Bild und Eckfarbe des Bausatzes, entsaettigt und abgedunkelt, Plane eigen.
MARKT = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'markt.json'), encoding='utf-8'))
MARKT_STAND = {tuple(int(v) for v in k.split(',')): s for k, s in MARKT['staende'].items()}
MARKT_NEBEN = {tuple(k) for s in MARKT['staende'].values() for k in s.get('kacheln', [])}
PROPS = {}
PROPS_PIX = {}
PROPS_Q = os.path.join(os.environ.get('KAUF', '/home/user/bornim-kaufmodelle'), 'anhang/stufe1/Fantasy.Props.MegaKit.Source/Exports/glTF')
def srgb_lin(x): return x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4
def props_netz(name, grenze=None):
    """Flaechen eines Teils des Fantasy Props MegaKit (cm, Fussmitte im Ursprung, Front nach -Y): [(Ecken, Farben, Bausatzstoff,
    rund)]; ueber MARKT['grenze_dreiecke'] vereinfacht; einmal je Lauf"""
    grenze = grenze or MARKT['grenze_dreiecke']
    if (name, grenze) in PROPS: return PROPS[(name, grenze)]
    import glob
    # 4.3 Nachtstücke: Teile nur in der [Source]-Fassung (CampfireTripod) aus dem Kaufrepo (privat, CC0), sonst die freie Fassung
    ds = glob.glob(glob.escape(os.path.expanduser(os.environ.get('CC0', '~/cc0'))) + '/fantasy-props-megakit/*/glTF') + [PROPS_Q]
    d = next((x for x in ds if os.path.exists(os.path.join(x, name + '.gltf'))), None)
    if d is None: return None
    vor = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(d, name + '.gltf'))
    neu = [o for o in bpy.data.objects if o not in vor and o.type == 'MESH']
    for o in neu:
        tris = sum(len(p.vertices) - 2 for p in o.data.polygons)
        if tris > grenze:
            mo = o.modifiers.new('weniger', 'DECIMATE'); mo.ratio = grenze / tris
    dg = bpy.context.evaluated_depsgraph_get(); dg.update()
    roh = []
    for o in neu:
        oe = o.evaluated_get(dg); me = oe.to_mesh()
        W = Matrix.Scale(100.0, 4) @ o.matrix_world
        uvl = me.uv_layers.active.data if me.uv_layers.active else None
        ca = me.color_attributes.active_color if len(me.color_attributes) else None
        for poly in me.polygons:
            mat = me.materials[poly.material_index] if me.materials else None
            mn = mat.name.split('.')[0] if mat else ''
            bild = None; ecke = False
            if mat and mat.use_nodes:
                for nd in mat.node_tree.nodes:
                    if nd.type == 'TEX_IMAGE' and nd.image and 'BaseColor' in nd.image.name: bild = nd.image
                    if nd.type in ('VERTEX_COLOR', 'ATTRIBUTE'): ecke = True
            pts, cols = [], []
            for li in poly.loop_indices:
                vi = me.loops[li].vertex_index
                pts.append(W @ me.vertices[vi].co)
                c = (0.6, 0.6, 0.6)
                if bild is not None and uvl is not None:
                    if bild.name not in PROPS_PIX:
                        PROPS_PIX[bild.name] = np.array(bild.pixels[:]).reshape(bild.size[1], bild.size[0], bild.channels)
                    px = PROPS_PIX[bild.name]; u, v = uvl[li].uv
                    c = tuple(srgb_lin(x) for x in px[int((v % 1.0) * (px.shape[0] - 1)), int((u % 1.0) * (px.shape[1] - 1)), :3])
                if ca is not None and (ecke or bild is None):
                    e = ca.data[li if ca.domain == 'CORNER' else vi].color
                    c = tuple(a * b for a, b in zip(c if bild is not None else (1, 1, 1), e[:3]))
                cols.append(c)
            roh.append((pts, cols, mn, poly.use_smooth))
        oe.to_mesh_clear()
    for o in [o for o in bpy.data.objects if o not in vor]: bpy.data.objects.remove(o, do_unlink=True)
    alle = [q for pts, *_ in roh for q in pts]
    lo = Vector([min(q[k] for q in alle) for k in range(3)]); hi = Vector([max(q[k] for q in alle) for k in range(3)])
    fuss = Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z))
    PROPS[(name, grenze)] = [([q - fuss for q in pts], cols, mn, sm) for pts, cols, mn, sm in roh]
    print('MARKT43 TEIL', name, len(roh), 'Flaechen', [round(x) for x in hi - lo], 'cm')
    return PROPS[(name, grenze)]
def m_flaeche(M, pts, col, mat, rund=True):
    with use(mat):
        add_face(DORF, [M @ q for q in pts], col)
        if rund: DORF.S.add(len(DORF.F) - 1)
def m_zyl(M, r, h, n, col, mat='weiss', r2=None, deckel=True, z0=0.0):
    """Zylinder oder Kegelstumpf laengs der lokalen z-Achse (von z0 bis z0 + h); col Farbe oder Funktion (lokaler Punkt) -> Farbe"""
    r2 = r if r2 is None else r2
    f = col if callable(col) else (lambda q: col)
    for k in range(n):
        a0, a1 = 2 * math.pi * k / n, 2 * math.pi * (k + 1) / n
        p0, p1 = Vector((math.cos(a0) * r, math.sin(a0) * r, z0)), Vector((math.cos(a1) * r, math.sin(a1) * r, z0))
        q0, q1 = Vector((math.cos(a0) * r2, math.sin(a0) * r2, z0 + h)), Vector((math.cos(a1) * r2, math.sin(a1) * r2, z0 + h))
        pts = [p0, p1, q1, q0]
        with use(mat):
            add_face(DORF, [M @ q for q in pts], W1); DORF.C[-4:] = [f(q) for q in pts]; DORF.S.add(len(DORF.F) - 1)
        if deckel:
            for qa, qb, zz in ((q0, q1, z0 + h), (p1, p0, z0)):
                with use(mat):
                    c_ = Vector((0, 0, zz)); add_face(DORF, [M @ c_, M @ qa, M @ qb], W1); DORF.C[-3:] = [f(c_), f(qa), f(qb)]
def m_kugel(M, r, col, n=7, m=4, platt=1.0, mat='weiss'):
    """Kugel (lokal, Mitte im Ursprung), unten und oben Pol; platt staucht z"""
    f = col if callable(col) else (lambda q: col)
    pt = lambda i, k: Vector((math.sin(math.pi * i / m) * math.cos(2 * math.pi * k / n) * r, math.sin(math.pi * i / m) * math.sin(2 * math.pi * k / n) * r,
                              -math.cos(math.pi * i / m) * r * platt))
    for i in range(m):
        for k in range(n):
            pts = [pt(i, k), pt(i, k + 1), pt(i + 1, k + 1), pt(i + 1, k)]
            if i == 0: pts = [pts[0], pts[2], pts[3]]
            elif i == m - 1: pts = pts[:3]
            with use(mat):
                add_face(DORF, [M @ q for q in pts], W1); DORF.C[-len(pts):] = [f(q) for q in pts]; DORF.S.add(len(DORF.F) - 1)
def m_hash(M, k): return h1(int(M.translation.x * 7 + k * 13), int(M.translation.y * 5 + k * 3), 431)
def eigen_teil(art, M, t):
    """4.3: Dinge, die kein Bausatz hat (Kraeuter, Wolle, Stoff, Rueben, Lauch, Pilze), klein und mit wenig Dreiecken"""
    farbe = lin(int(t.get('farbe', 'FFFFFF'), 16))
    T = lambda x, y, z, a=0.0, kx=0.0: M @ Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(a), 4, 'Z') @ Matrix.Rotation(math.radians(kx), 4, 'X')
    if art == 'ruebe':        # Ruebe: oben violett, unten weiss, drei Blattstiele
        oben, unten = lin(0x7A3060), lin(0xD8CFBE)
        m_kugel(M @ Matrix.Translation((0, 0, 5)), 5.5, lambda q: mixc(unten, oben, ss(-3, 3, q.z)), platt=0.85)
        for k in range(3): m_zyl(T(0, 0, 9, k * 120, 25), 0.8, 9, 3, lin(0x4E6A2E), r2=0.3, deckel=False)
    elif art == 'lauch':      # Lauchstange liegend (lokal x): weiss, dann gruen, Blaetter gespreizt
        R = M @ Matrix.Rotation(math.radians(90), 4, 'Y') @ Matrix.Translation((-2.2, 0, -19))
        m_zyl(R, 2.2, 38, 5, lambda q: mixc(lin(0xE6E2CC), lin(0x3E6A30), ss(18, 30, q.z)), deckel=True)
        for k in (-1, 1): m_zyl(R @ Matrix.Translation((0, 0, 36)) @ Matrix.Rotation(math.radians(18 * k), 4, 'X'), 1.8, 16, 3, lin(0x3A6230), r2=0.4, deckel=False)
    elif art == 'ballen':     # Stoffballen liegend (lokal x), Stirnseiten dunkler
        R = M @ Matrix.Rotation(math.radians(90), 4, 'Y') @ Matrix.Translation((-11, 0, -30))   # RotY: lokal -x ist oben
        m_zyl(R, 11, 60, 10, lambda q: sc(farbe, 0.8 if q.z in (0.0, 60.0) and abs(q.x) + abs(q.y) < 1 else 1.0), mat='stoff')
    elif art == 'knaeuel':
        m_kugel(M @ Matrix.Translation((0, 0, 5)), 5.0, lambda q: sc(farbe, 0.85 + 0.15 * math.sin(q.x * 1.7 + q.z * 2.3)), n=6, mat='stoff')
    elif art == 'buendel':    # Kraeuterbuendel kopfueber: Schnur nach oben, Stiele gebunden, Blaetter unten breit
        m_zyl(M, 0.35, 14, 3, lin(0x3A2A1C), deckel=False)
        m_zyl(M @ Matrix.Translation((0, 0, -26)), 6.5, 23, 7, lambda q: sc(farbe, 0.75 + 0.35 * ss(-26, -4, q.z - 26)), r2=1.6)
    elif art == 'pilz':       # getrockneter Pilz: Stiel, Hut; form hoch: fremde, spitze Form
        hoch = t.get('form') == 'hoch'
        m_zyl(M, 1.3, 4 if not hoch else 7, 4, lin(0xC8B898), deckel=False)
        m_kugel(M @ Matrix.Translation((0, 0, 4 if not hoch else 7)), 3.8 if not hoch else 2.8, farbe, n=6, m=3, platt=0.55 if not hoch else 1.6)
    elif art == 'giebeldach': # Tuchdach auf vier Pfosten, First quer, beidseits Tuch bis zur Traufe, leicht durchhaengend
        b, d, fh, th = t['breite'] / 2, t['tiefe'] / 2, t['first'], t['traufe']
        for sx in (-1, 1):
            for sy in (-1, 1): m_zyl(T(sx * (b - 6), sy * (d - 6), 0), 4, th, 5, W1, mat='holz')
            m_zyl(T(sx * (b - 6), 0, 0), 4, fh, 5, W1, mat='holz')
        m_zyl(M @ Matrix.Translation((-b, 0, fh)) @ Matrix.Rotation(math.radians(90), 4, 'Y'), 3.5, 2 * b, 5, W1, mat='holz')
        n_ = 6
        for sy in (-1, 1):
            for k in range(n_):
                x0, x1 = -b - 12 + (2 * b + 24) * k / n_, -b - 12 + (2 * b + 24) * (k + 1) / n_
                hng = lambda x: 4 * math.sin(math.pi * (x + b + 12) / (2 * b + 24))
                pts = [Vector((x0, 0, fh + 2)), Vector((x1, 0, fh + 2)), Vector((x1, sy * (d + 18), th - 6 - hng(x1))), Vector((x0, sy * (d + 18), th - 6 - hng(x0)))]
                if sy > 0: pts.reverse()
                m_flaeche(M, pts, farbe, 'stoff')
            for k in range(n_):   # ausgefranster Saum
                x0 = -b - 12 + (2 * b + 24) * (k + 0.15) / n_; x1 = -b - 12 + (2 * b + 24) * (k + 0.85) / n_
                z = th - 6 - 4 * math.sin(math.pi * (k + 0.5) / n_); y = sy * (d + 18); dz = 9 + 5 * m_hash(M, k + sy)
                pts = [Vector((x0, y, z)), Vector((x1, y, z)), Vector((x1, y + sy * 1, z - dz)), Vector((x0, y + sy * 1, z - dz))]
                if sy > 0: pts.reverse()
                m_flaeche(M, pts, sc(farbe, 0.9), 'stoff')
def setze_teil(name, M, ent, hell, plane, ton=None, grenze=None):
    for pts, cols, mn, sm in props_netz(name, grenze) or []:
        wp = [M @ q for q in pts]
        st = MARKT['stoffe'].get(mn)
        if st:   # unser gemaltes Material (UV planar), getoent; die Plane in der Farbe des Haendlers
            mat, farbe = st[0], (plane if st[1] == 'plane' else lin(int(st[1], 16)))
        else:    # Ware (Aepfel, Moehren): Farbe je Ecke aus dem Bausatz, entsaettigt und abgedunkelt
            mat, farbe = 'weiss', None
        with use(mat):
            n0 = len(DORF.V); add_face(DORF, wp, W1)
            fs = [farbe] * len(wp) if farbe else [tuple(min(1.0, (x + (sum(k) / 3 - x) * ent) * hell) for x in k) for k in cols]
            if ton and not farbe: fs = [tuple(a * b for a, b in zip(f_, ton)) for f_ in fs]
            DORF.C[n0:] = fs
        if sm: DORF.S.add(len(DORF.F) - 1)
def markt_stand(c, r):
    """4.3: Stand eines Haendlers nach markt.json; Mitte zwischen den beiden m-Kacheln. Teile aus dem Bausatz (teil) oder eigen
    (eigen); reihe: ein Ding mehrfach im Raster (anzahl, abstand), je Stueck leicht verdreht"""
    s = MARKT_STAND[(c, r)]
    p = tile_c(c, r) + Vector((TS / 2 + s['versatz'][0], s['versatz'][1], 0))
    S = Matrix.Translation(p) @ Matrix.Rotation(math.radians(s['dreh']), 4, 'Z')
    ent, hell = s['ton']['entsaettigen'], s['ton']['hell']
    plane = lin(int(s['plane'], 16))
    for t in s['teile']:
        m = t.get('mass', 1.0); mv = (m, m, m) if isinstance(m, (int, float)) else m
        nx, ny = t.get('anzahl', [1, 1]); ax, ay = t.get('abstand', [0, 0])
        if 'orte' in t: nx, ny = len(t['orte']), 1
        for i in range(nx):
            for j in range(ny):
                k = i * ny + j
                q = Vector(t['orte'][i]) if 'orte' in t else Vector(t['pos']) + Vector(((i - (nx - 1) / 2) * ax, (j - (ny - 1) / 2) * ay, 0))
                dr = t.get('dreh', 0) + (h1(c * 31 + k, r * 17 + len(t.get('teil', t.get('eigen', ''))), 433) - 0.5) * t.get('streu', 0)
                M = (S @ Matrix.Translation(q) @ Matrix.Rotation(math.radians(dr), 4, 'Z')
                     @ Matrix.Rotation(math.radians(t.get('kipp', 0)), 4, 'X') @ Matrix.Diagonal((*mv, 1)))
                if 'teil' in t:
                    setze_teil(t['teil'], M, ent, hell, plane, lin(int(t['toenen'], 16)) if 'toenen' in t else None, t.get('grenze'))
                else:
                    tt = dict(t)
                    if 'farben' in t: tt['farbe'] = t['farben'][k % len(t['farben'])]
                    eigen_teil(t['eigen'], M, tt)
AMBOSS_EISEN = lin(0x8C8A8C)
def amboss(c, r):
    """K1-075 (Chef 31.12.): Borins Amboss auf dem Klotz vor der ausgebrannten Schmiede, die Bahn hoch_cm (karten.json kacheln) ueber dem
    Boden und mit ihrer Mitte auf der Kachelmitte, lange Seite nach Sueden: dort schlaegt der Held (spiel.gd flicke_am_amboss)"""
    hoch = float(KARTEN['kacheln'][ch(c, r)]['hoch_cm'])
    pts = [q for f in props_netz('Anvil_Log', 4000) for q in f[0]]
    oben = max(q.z for q in pts); s = hoch / oben
    bahn = [q for q in pts if q.z > oben - 0.5]
    m = Vector([(min(q[k] for q in bahn) + max(q[k] for q in bahn)) / 2 for k in range(2)] + [0])
    M = Matrix.Translation(tile_c(c, r)) @ Matrix.Scale(s, 4) @ Matrix.Translation(-m)
    for pts, cols, mn, sm in props_netz('Anvil_Log', 4000):
        wp = [M @ q for q in pts]
        nz = max(0.0, (wp[1] - wp[0]).cross(wp[-1] - wp[0]).normalized().z)
        if mn == 'MI_Trim_Metal': mat, fs = 'weiss', [sc(AMBOSS_EISEN, 1.0 + 0.8 * nz)] * len(wp)   # Bahn blank geschlagen, Flanken dunkler
        elif mn == 'MI_Trim_Furniture': mat, fs = 'holz', [W1] * len(wp)
        else: mat, fs = 'weiss', [mixc(k, (sum(k) / 3,) * 3, 0.35) for k in cols]
        with use(mat):
            n0 = len(DORF.V); add_face(DORF, wp, W1); DORF.C[n0:] = fs
        if sm: DORF.S.add(len(DORF.F) - 1)
SACKSCHATTEN = []   # (Kachel x, y), Breite je Sack: weicher Fussschatten in boden-maske.png
SACK = [(0, 0), (0, 23), (3, 27), (12, 28), (24, 27), (32, 24), (38, 17), (42, 11), (45, 9), (48, 9), (51, 12.5), (54, 15), (55, 10.5), (53, 0)]
SACK_FRANSE = 8   # ab dieser Stufe (Schopf ueber der Schnur) franst der Rand aus
def sack(P, q, col, seed, h=1.0):
    """Sack als Drehkoerper (Profil SACK: Hoehe, Halbmesser; h staucht Hoehe und Bauch), leicht unrund und schief; unten dunkler
    (Fuss im eigenen Schatten); Schnur am Hals mit der Neigung."""
    n = 18; br = (0.5 + 0.5 * h) * (1 + 0.3 * (1 - h))   # kleiner Sack sackt breiter ab
    # Helfer an Lauf 96 (blind gleich zu 94): der weitere Fuss liegt als dunkler Hof rundum, wie aufgeklebt: wieder nur knapp ueber
    # den Bauch hinaus (wie Lauf 93), zur Mitte dunkel
    # Helfer am Rechner (blind, alt gegen hellere Scheibe: die dunkle Scheibe 4 von 4 besser, beide „flache Ellipse mit hartem Rand,
    # eher Unterlage als Kontaktschatten“): statt der Scheibe ein weicher Schatten in der Bodenmaske (Kanal Schatten, unten)
    SACKSCHATTEN.append((kx(q), br))
    lean_k = 0.06 * seed * (1.4 - h)
    def pt(z, rr, k):
        a = 2 * math.pi * k / n + 0.7 * seed
        f = 1 + 0.09 * math.sin(3 * a + seed) * min(1.0, z / 20) + 0.05 * math.sin(5 * a + 2 * seed)   # unrund, Falten
        if z >= SACK[SACK_FRANSE][0]: f *= 1 + 0.35 * math.sin(7 * a + 3 * seed) * min(1.0, (z - SACK[SACK_FRANSE][0]) / 5)   # Fransen
        return q + Vector((math.cos(a) * rr * f * br + lean_k * z * h, math.sin(a) * rr * f * br * 0.9, z * h))
    with use('holz'): cylinder(P, q + Vector((lean_k * 44 * h, 0, 44 * h - 1.5)), 10.4 * br, 3, 10, lin(0x3A2A1C))   # Schnur
    farbe = lambda p_, n_: sc(col, 0.55 + 0.45 * ss(0, 14 * h, p_.z - q.z))
    # Helfer an Lauf 96: Schattierung blockig, rechteckige Flecken, senkrechter dunkler Streifen (jede Flaeche eigene Ecken, flach):
    # gemeinsame Ecken je Ring, rund schattiert wie blob(smooth=True)
    ring = []
    for z, rr in SACK:
        n0 = len(P.V); pts = [pt(z, 0, 0)] if rr == 0 else [pt(z, rr, k) for k in range(n)]
        P.V += pts; P.C += [farbe(v, None) for v in pts]; ring.append(list(range(n0, n0 + len(pts))))
    def flaeche(ix):
        P.S.add(len(P.F)); P.F.append(tuple(ix)); vs = [P.V[i] for i in ix]
        nrm = (vs[1] - vs[0]).cross(vs[-1] - vs[0]); nrm = nrm.normalized() if nrm.length > 1e-9 else Vector((0, 0, 1))
        P.UV.append([proj_uv(v, nrm, CUR[0]) for v in vs]); P.M.append(CUR[0])
    for a, b in zip(ring, ring[1:]):
        for k in range(n):
            if len(a) == 1: flaeche([a[0], b[(k + 1) % n], b[k]])
            elif len(b) == 1: flaeche([a[k], a[(k + 1) % n], b[0]])
            else: flaeche([a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]])
def lamp(c, r, p=None, eiche=False, reich=2.6, kraft=0.95, fuss=None):
    p = p or tile_c(c, r)
    if not eiche:
        with use('feldstein'): box(DORF, (p.x - 18, p.y - 18, 0), (p.x + 18, p.y + 18, 22), W1)
    with use('balken'): box(DORF, (p.x - 6, p.y - 6, fuss if fuss is not None else 22), (p.x + 6, p.y + 6, 260), ratio(0x3E2E22, 0x5A4430) if eiche else W1)
    with use('weiss'):
        box(DORF, (p.x - 14, p.y - 14, 252), (p.x + 14, p.y + 14, 256), lin(0x5A5C60))
        box(DORF, (p.x - 15, p.y - 15, 288), (p.x + 15, p.y + 15, 294), lin(0x5A5C60))
        box(DORF, (p.x - 6, p.y - 6, 294), (p.x + 6, p.y + 6, 306), lin(0x5A5C60))
        for sx in (-1, 1):
            for sy in (-1, 1): box(DORF, (p.x + sx * 12 - 1.5, p.y + sy * 12 - 1.5, 256), (p.x + sx * 12 + 1.5, p.y + sy * 12 + 1.5, 288), lin(0x5A5C60))
        box(GLAS, (p.x - 11, p.y - 11, 256), (p.x + 11, p.y + 11, 288), lin(0x8A7450))
    LIGHTS.append(dict(art='laterne', pos=[p.x, p.y, 272], reich=reich, kraft=kraft))
def kael_lantern(c, r):
    """80/80a: Kaels Handlaterne neben seiner Tuer auf kniehohem Feldsteinsockel (Familienzeichen vorn: Raute mit Balken),
    Eisenrahmen, Hornscheiben braun und verrusst, oben ein Ring; nachts nur schwach bernsteinfarben (MapLight CANDLE)"""
    # 664: die Tuer steht jetzt mittig (bis 0,38 Kacheln in diese Kachel hinein), die Laterne rechts daneben statt davor
    p = Vector((tx(c) + 0.72 * TS, ty(r) - 6 / 32 * TS, 0))
    with use('feldstein'): box(DORF, (p.x - 16, p.y - 16, 0), (p.x + 16, p.y + 16, 45), W1)
    with use('weiss'):
        mk = lin(0x2A2622)
        for k in range(4):                                  # Raute aus vier Strichen, waagrechter Balken hindurch
            a = math.pi / 4 + k * math.pi / 2; cx, cz = p.x + math.cos(a) * 5, 24 + math.sin(a) * 5
            box(DORF, (cx - 1.5, p.y - 16.6, cz - 1.5), (cx + 1.5, p.y - 16.0, cz + 1.5), mk)
        box(DORF, (p.x - 9, p.y - 16.6, 23), (p.x + 9, p.y - 16.0, 25), mk)
        iron = lin(0x262422)
        box(DORF, (p.x - 8, p.y - 8, 45), (p.x + 8, p.y + 8, 47), iron); box(DORF, (p.x - 8, p.y - 8, 65), (p.x + 8, p.y + 8, 68), iron)
        for sx in (-1, 1):
            for sy in (-1, 1): box(DORF, (p.x + sx * 7 - 1, p.y + sy * 7 - 1, 47), (p.x + sx * 7 + 1, p.y + sy * 7 + 1, 65), iron)
        box(DORF, (p.x - 7, p.y - 0.5, 68), (p.x - 5, p.y + 0.5, 74), iron); box(DORF, (p.x + 5, p.y - 0.5, 68), (p.x + 7, p.y + 0.5, 74), iron)
        box(DORF, (p.x - 7, p.y - 0.5, 74), (p.x + 7, p.y + 0.5, 76), iron)
        box(GLAS, (p.x - 6, p.y - 6, 47), (p.x + 6, p.y + 6, 65), lin(0x4A3420))
        box(DORF, (p.x - 7.2, p.y - 7.2, 50), (p.x - 6.2, p.y + 7.2, 64), lin(0x14100C))          # eine Seite schwarz verrusst
    LIGHTS.append(dict(art='laterne', pos=[p.x, p.y, 56], reich=1.2, kraft=0.3, kerze=True))
def bench(c, r):
    """Bank mit Lehne; Chef 25.10., 13:13: wer darauf saesse, blickt auf den Marktplatz (Lehne auf der abgewandten Seite).
    Blick zur Mitte der Platzkacheln ('o'), nicht gerundet (Chef 08:46: keine geraden Linien)"""
    p = tile_c(c, r)
    pl = [(i, j) for j in range(R0, R1 + 1) for i in range(C0, C1 + 1) if ch(i, j) == 'o']
    dx = (sum(i for i, _ in pl) / len(pl) - c) if pl else 0.0
    dy = -(sum(j for _, j in pl) / len(pl) - r) if pl else -1.0          # Blender: Norden = +Y
    M = Matrix.Translation(p) @ Matrix.Rotation(math.atan2(dx, -dy), 4, 'Z')   # Grundform blickt nach -Y, Lehne bei +Y
    def B(lo, hi, col): box(DORF, lo, hi, col, M=M)
    with use('holz'):
        B((-58, -18, 40), (58, 18, 47), W1)                                  # Sitz
        B((-58, 14, 47), (58, 20, 90), W1)                                   # Lehne hinten (+Y der Grundform)
        for s_ in (-1, 1): B((s_ * 46 - 6, -16, 0), (s_ * 46 + 6, 16, 40), (0.7, 0.7, 0.7))
def barrel(c, r, p=None):
    p = p or tile_c(c, r)
    with use('holz'):
        for k in range(4):
            z0, z1 = k * 22, (k + 1) * 22
            rr0 = 28 + 4 * math.sin(math.pi * z0 / 88); rr1 = 28 + 4 * math.sin(math.pi * z1 / 88)
            cylinder(DORF, p + Vector((0, 0, z0)), rr0, 22, 14, W1, cap=(k == 3), r2=rr1)
    with use('weiss'):
        for z in (14, 70):
            cylinder(DORF, p + Vector((0, 0, z)), 31.5, 5, 14, lin(0x3A3430), cap=False)
# 348.6 (Befund 6: Kronen wuerfelig, Fichten flache gleich hohe Stufen, Laub und Fichte gleiches Lindgruen, Helligkeit 97-118
# statt 77): wie MapTree.kt. Fichte in haengenden Stufen (spruce: 6 Stufen, jede ueber der unteren, unten Spitzen), eigene
# Nadeltextur blaugruen (PINE); Eiche aus vielen runden Ballen um einen Kern (crown), dunkler und gelbgruen (LEAF, LEAF_OLIVE).
def pine_col(v, n): return mixc((0.05, 0.075, 0.07), (0.2, 0.26, 0.24), max(0.0, n.z) * 0.55 + 0.45 * max(0.0, n.x * 0.55 - n.y * 0.7))
def spruce(P, p, R, seed, tiers=6):
    """Fichte wie MapTree.spruce: Hoehe 3,5 R; Stufe k von 0,42 R aufwaerts, Breite R * (1 - 0,72 f), Hoehe R * (0,95 - 0,25 f)"""
    with use('rinde'): cylinder(P, p, R * 0.12, R * 2.2, 6, (0.55, 0.55, 0.55), cap=False, r2=R * 0.04)
    with use('laub_nadel'):
        for k in range(tiers):
            f = k / (tiers - 1.0)
            z0 = R * (0.42 + f * 2.38) * (1 + 0.1 * (h1(seed, k, 41) - 0.5))
            half = R * (1.0 - f * 0.62) * (0.92 + 0.16 * h1(seed, k, 42))   # Spitze breiter, nicht wie ein Pfahl
            hh = R * (1.25 - f * 0.35) * (0.85 + 0.3 * h1(seed, k, 46))      # Befund Lauf 14: Stufen flach, gleich hoch
            n = 9 if k < 3 else 7; a0 = h1(seed, k, 43) * 6.3
            top = p + Vector((0, 0, z0 + hh)); mid = p + Vector((0, 0, z0 + hh * 0.3))
            ring = []
            for j in range(2 * n):                                          # Spitzen haengen tiefer und weiter hinaus
                a = a0 + math.pi * j / n; tip = j % 2 == 0
                rr = half * ((1.0 + 0.12 * (h1(seed, k * 31 + j, 44) - 0.5)) if tip else 0.72)
                dz = -R * 0.34 * (0.5 + h1(seed, k * 31 + j, 45)) if tip else R * 0.1
                ring.append(p + Vector((math.cos(a) * rr, math.sin(a) * rr, z0 + dz)))
            for j in range(2 * n):
                a, b = ring[j], ring[(j + 1) % (2 * n)]
                add_face(P, [a, b, top], pine_col)
                add_face(P, [b, a, mid], lambda v, nn: sc(pine_col(v, nn), 0.45))     # unter der Stufe Schatten
def oak_crown(P, cen, r, light, seed, squash=0.8, clumps=10, sub=1):
    """Eichenkrone wie MapTree.crown: Kern und Ballen auf der Aussenseite, damit der Umriss rund und gelappt bleibt"""
    dark = sc(light, 0.28)
    def col(v, n, cz=cen.z):
        lit = max(0.0, n.x * 0.55 - n.y * 0.2 + n.z * 0.7) * 0.75 + 0.25 * ss(cz - r, cz + r, v.z)
        return mixc(dark, light, lit)
    with use('laub'):
        blob(P, cen, r * 0.8, col, sub=2, squash=squash, seed=seed, smooth=True)
        for k in range(clumps):
            a = 2 * math.pi * (k + 0.4 * h1(seed, k, 51)) / clumps; e = (h1(seed, k, 52) - 0.5) * 1.3
            d = Vector((math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e) * squash))
            blob(P, cen + d * r * 0.62, r * (0.36 + 0.12 * h1(seed, k, 53)), col, sub=sub, squash=0.9, seed=seed + k, smooth=True, bump=0.3)
LEAF_L = (0.16, 0.25, 0.08); LEAF_OL = (0.2, 0.24, 0.08)               # Lauf 14: zu hell und gelb              # Licht der Eiche (alt LEAF 0x6C8040, LEAF_OLIVE 0x6C7A3A)
# Runde 10 (Helfer an Lauf 35, Laden: junge Fichte ragte hinter dem Dach hervor wie aus dem First): steht in der Grundansicht
# bis drei Kacheln davor (zur Kamera) ein Haus, kein spitzer Baum. Grundansicht wie alt (Chefrunde 25.10., 13:26, 3486 a):
# Kamera im Suedosten, Blick nach Nordwesten
HAUS = set('^#WDM')
ZUR_KAMERA = (math.sqrt(0.5), math.sqrt(0.5))              # Kachel-Richtung zur Kamera (Spalte, Zeile)
def dach_davor(c, r, art=HAUS): return any(ch(c + i, r + j) in art for i in range(4) for j in range(4) if 0 < i + j and abs(i - j) <= 1)
# Runde 11 (Urteil Chef 12:11, Helfer Runde 10: Busch ueber dem First von Laden und Wache, wirkt wie auf dem Dach): in der Standardansicht
# (30 Grad hoch) verdeckt ein Haus den Fuss, so ragt nur die Krone ueber den First. Blick vom Fuss zur Kamera bis
# 7,5 Kacheln: liegt er ueber einem Haus noch unter 4 m, kein niedriger Bewuchs dort
def fuss_verdeckt(p):
    x, y = kx(p); x += C0; y += R0
    for k in range(1, 31):
        sd = 0.25 * k; hm = sd * TS / 100 * math.tan(math.radians(30))
        if hm > 4.0: break
        if ch(int(math.floor(x + sd * ZUR_KAMERA[0])), int(math.floor(y + sd * ZUR_KAMERA[1]))) in HAUS: return True
    return False
RAND_NIEDRIG = set()                                            # 1022: Kacheln mit Busch oder junger Fichte
# 831 (Chef 11.11., 16:19 „831 wie Sokrates“): Baeume aus dem freien Stylized Nature MegaKit (Quaternius, CC0 1.0) im Wald:
# Abgestorben 3 und 5, Kiefer 5; Laubbaum und Verdreht nicht. Ganze Signatur wie unsere Baeume (DESIGN-STIL 302): eigene Materialien
# laub_kiefer (Blattkarten mit Deckkraft, glTF MASK; gebiet.gd: Krone mit Tusche nach Licht, Durchsicht) und rinde_tot, rinde_kiefer
# (Rinde: Durchsicht); Eckfarben dunkel bis hell nach Normale und Hoehe wie oak_crown und pine_col; Bilder getoent wie Probe 831
# (tools/godot/baeume_831.py): Farbe aus unserer Palette, Zeichnung aus dem Bausatz. Groesse wie dort auf unsere Baeume verkleinert.
KIT_BAUM = {'DeadTree_3': 0.4, 'DeadTree_5': 0.4, 'Pine_5': 0.6}
KIT_MAT = {'Bark_DeadTree': 'rinde_tot', 'Bark_NormalTree': 'rinde_kiefer', 'Leaves_Pine': 'laub_kiefer'}
KIT_BILD = {'rinde_tot': ('Bark_DeadTree.png', (50, 46, 42)), 'rinde_kiefer': ('Bark_NormalTree.png', (54, 45, 35)),
            'laub_kiefer': ('Leaf_Pine_C.png', (88, 151, 105))}
def kit_ordner():
    import glob
    return glob.glob(glob.escape(os.path.expanduser(os.environ.get('CC0', '~/cc0'))) + '/stylized-nature-megakit/glTF')[0]
def kit_bild(name):
    """getoentes Bild des Bausatzes nach TEX/<name>.png: Mittelwert unserer Farbe, Zeichnung (Helligkeit) aus dem Bausatz,
    Deckkraft wie dort (Blattkarten); einmal je Lauf"""
    ziel = os.path.join(OUT, 'tex', name + '.png')
    if name in KIT_FERTIG: return
    datei, col = KIT_BILD[name]
    c = np.asarray(Image.open(os.path.join(kit_ordner(), datei)).convert('RGBA')).astype(np.float32)
    lum = c[..., :3] @ np.array([0.2126, 0.7152, 0.0722], np.float32)
    m = c[..., 3] > 128
    rel = np.clip(lum / max(1e-3, float(lum[m].mean())), 0.0, 3.0)
    if name.startswith('laub'): rel = np.clip(1.0 + (rel - 1.0) * 1.8, 0.3, 1.7)   # Zeichnung kraeftiger wie unser Laubbild
    out = c.copy()
    out[..., :3] = np.clip(np.array(col, np.float32)[None, None, :] * rel[..., None], 0, 255)
    if not name.startswith('laub'): out[..., 3] = 255
    os.makedirs(os.path.dirname(ziel), exist_ok=True)
    Image.fromarray(out.astype(np.uint8), 'RGBA').save(ziel)
    KIT_FERTIG.add(name)
KIT_FERTIG = set()
KIT_NETZ = {}
KIT_ANTEIL = {'DeadTree_3': 0.25, 'DeadTree_5': 0.25}   # abgestorbene haben 5.700 Flaechen (unsere Eiche 744): auf etwa 1.500 vereinfacht
def kit_netz(name):
    """Flaechen eines Bausatzbaums (cm, Fussmitte im Ursprung): [(Material, [(Ecke, Normale, UV)], rund)], Hoehe; einmal je Lauf"""
    if name in KIT_NETZ: return KIT_NETZ[name]
    vor = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=kit_ordner() + '/' + name + '.gltf')
    neu = [o for o in bpy.data.objects if o not in vor and o.type == 'MESH']
    dg = bpy.context.evaluated_depsgraph_get()
    if name in KIT_ANTEIL:
        for o in neu:
            d = o.modifiers.new('einfach', 'DECIMATE'); d.ratio = KIT_ANTEIL[name]; d.delimit = {'UV'}
        dg.update()
    roh = []
    for o in neu:
        oe = o.evaluated_get(dg); me = oe.to_mesh()
        W = Matrix.Scale(100.0, 4) @ o.matrix_world; Wn = W.to_3x3().inverted().transposed()
        uvl = me.uv_layers.active.data if me.uv_layers.active else None
        cn = me.corner_normals
        for poly in me.polygons:
            kn = o.data.materials[poly.material_index].name if o.data.materials else ''
            mat = next((v for k, v in KIT_MAT.items() if kn.startswith(k)), 'rinde_tot')
            ecken = [(W @ me.vertices[me.loops[li].vertex_index].co, (Wn @ Vector(cn[li].vector)).normalized(),
                      tuple(uvl[li].uv) if uvl else (0.0, 0.0)) for li in poly.loop_indices]
            roh.append((mat, ecken, poly.use_smooth))
        oe.to_mesh_clear()
    for o in [o for o in bpy.data.objects if o not in vor]: bpy.data.objects.remove(o, do_unlink=True)
    pts = [q for _, e, _ in roh for q, _, _ in e]
    lo = Vector([min(q[k] for q in pts) for k in range(3)]); hi = Vector([max(q[k] for q in pts) for k in range(3)])
    fuss = Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z))
    KIT_NETZ[name] = ([(m, [(q - fuss, n, uv) for q, n, uv in e], sm) for m, e, sm in roh], hi.z - lo.z)
    print('KIT831', name, len(roh), 'Flaechen', round(hi.z - lo.z), 'cm')
    return KIT_NETZ[name]
def kit_baum(name, p, dreh):
    """Baum des Bausatzes mit Fussmitte auf p (cm), um dreh gedreht, Groesse KIT_BAUM; Bausatz-UV mit eigenem Material je Teil"""
    flaechen, hoch = kit_netz(name)
    s = KIT_BAUM[name]; z1 = hoch * s
    R = Matrix.Rotation(dreh, 3, 'Z')
    for mat, ecken, rund in flaechen:
        kit_bild(mat)
        pts, cols, uvs = [], [], []
        for q0, n0, uv in ecken:
            q = p + R @ (q0 * s); n = R @ n0; pts.append(q); uvs.append(uv)
            if mat == 'laub_kiefer':   # wie pine_col: Licht oben und rechts, dunkel innen und unten
                lit = max(0.0, n.z) * 0.55 + 0.45 * max(0.0, n.x * 0.55 - n.y * 0.7)
                cols.append(mixc((0.05, 0.075, 0.07), (0.2, 0.26, 0.24), min(1.0, lit * (0.75 + 0.35 * ss(p.z, p.z + z1, q.z)))))
            else:                      # Rinde wie tree: am Fuss dunkler
                cols.append(sc(W1, 0.7 + 0.3 * ss(0, 60, q.z - p.z)))
        with use(mat):
            add_face(DORF, pts, W1, uvs)
            DORF.C[len(DORF.C) - len(pts):] = cols
        if rund: DORF.S.add(len(DORF.F) - 1)
def kit_wahl(c, r):
    """831: welcher Bausatzbaum auf einer Baumkachel im Wald steht (None: unserer). Im Tiefen Flüsterwald mehr abgestorbene"""
    if KARTE not in ('forest', 'deep_forest'): return None
    tot = 0.16 if KARTE == 'deep_forest' else 0.12
    x = h1(c, r, 831)
    if x < tot: return 'DeadTree_3' if h1(c, r, 832) < 0.5 else 'DeadTree_5'
    if x < tot + 0.12 and not dach_davor(c, r): return 'Pine_5'
    return None
# 1720: jede Flaeche eines Baums kennt dessen Standort und Hoehe (zweite UV „Baum“, toon.gdshader), damit er vor dem Helden als Ganzes weicht
# (Fuss: Mitte der untersten Rindenpunkte; die Baeume des Bausatzes stehen bis 0,5 m neben der Mitte ihres Modells)
def je_baum(fn):
    def bau(*a, **kw):
        n0 = len(DORF.F); fn(*a, **kw)
        rinde = [DORF.V[k] for i in range(n0, len(DORF.F)) if DORF.M[i].startswith('rinde') for k in DORF.F[i]]
        if not rinde: return
        tief = min(v[2] for v in rinde); fuss = [v for v in rinde if v[2] <= tief + 5]
        b = [(min(v[k] for v in fuss) + max(v[k] for v in fuss)) / 2 for k in (0, 1)]
        b.append(max(DORF.V[k][2] for f in DORF.F[n0:] for k in f))
        for i in range(n0, len(DORF.F)): DORF.B[i] = b
    return bau
STAMM = {}                                                      # 348.6 Dinge: Stamm je Baumkachel (Felsen daneben, nicht darin)
@je_baum
def tree(c, r):
    p = trocken(tile_c(c, r) + Vector((rnd.uniform(-20, 20), rnd.uniform(-20, 20), 0)), rad=1.0); STAMM[(c, r)] = p   # Runde 10b/c: Stamm vor dem Wasser las sich als darin (0,6 reichte nicht)
    kit = kit_wahl(c, r)
    if kit:
        n0 = len(DORF.F); kit_baum(kit, p, h1(c, r, 833) * 6.283); print('BAUM831', kit, c, r, len(DORF.F) - n0, 'Flaechen'); return
    if h1(c, r, 77) < 0.3 and not dach_davor(c, r):
        spruce(DORF, p, 85 + 15 * h1(c, r, 78), c * 37 + r); return     # Lauf 16: nicht hoeher als die Eichen
    g = 0.9 + 0.25 * h1(c, r, 79)
    with use('rinde'):
        cylinder(DORF, p, 18 * g, 240 * g, 8, lambda q, n: sc(W1, 0.7 + 0.3 * ss(0, 60, q.z)), r2=10 * g)
    oak_crown(DORF, p + Vector((0, 0, 250 * g)), 115 * g, LEAF_OL if h1(c, r, 80) < 0.25 else LEAF_L, c * 13 + r, squash=0.74 + 0.07 * int(h1(c, r, 81) * 3), clumps=8, sub=2)
def flowers(c, r):
    p = tile_c(c, r)
    for k in range(14):
        q = p + Vector((rnd.uniform(-50, 50), rnd.uniform(-50, 50), 0))
        with use('bluete'): cylinder(DORF, q, 1.2, 22, 4, lin(0x3E5A2A), cap=False)     # eigenes Material: Godot nimmt Blueten von der Tusche aus (Probe Build 12)
        with use('bluete'): blob(DORF, q + Vector((0, 0, 24)), 4.5, lin(rnd.choice([0xD8C050, 0xA84A6A, 0xE8E0D0, 0x8A6AB8, 0xC8603A])), sub=1, seed=k)
    LIGHTS.append(dict(art='blumen', pos=[p.x, p.y, 0]))
def washline(cells):
    a = tile_c(*cells[0]); b = tile_c(*cells[-1])
    with use('holz'):
        for x in (a.x - 54, b.x + 54): box(DORF, (x - 4, a.y - 4, 0), (x + 4, a.y + 4, 180), W1)
    with use('weiss'):
        n = 12
        for k in range(n):
            x0 = a.x - 54 + (b.x - a.x + 108) * k / n; x1 = a.x - 54 + (b.x - a.x + 108) * (k + 1) / n
            z0 = 174 - 18 * math.sin(math.pi * k / n); z1 = 174 - 18 * math.sin(math.pi * (k + 1) / n)
            add_face(DORF, [Vector((x0, a.y, z0)), Vector((x1, a.y, z1)), Vector((x1, a.y, z1 + 1.5)), Vector((x0, a.y, z0 + 1.5))], lin(0x9A9280))
    cols = (0xC8C0AC, 0x8A9AA8, 0xB09A6A, 0x8A5A44, 0xD0CCBE, 0x6A7A5A)
    with use('stoff'):
        for k, col in enumerate(cols):
            x = a.x - 40 + k * (b.x - a.x + 80) / len(cols)
            t = (x - (a.x - 54)) / (b.x - a.x + 108); z = 174 - 18 * math.sin(math.pi * t)
            box(DORF, (x, a.y - 1, z - 50 - 12 * h1(k, 1, 2)), (x + 42, a.y + 1, z), sc(lin(col), 1.25))
# 664 (Chef 03.11. und 04.11.: Eingangsschild Tiefer Flüsterwald „steht immer noch ~90° falsch“): wohin das Brett schaut, Grad um
# die Senkrechte ab Sueden (positiv gegen den Uhrzeigersinn von oben); das Schild am Eingang schaut dem Ankommenden (von Westen) entgegen
SCHILD_DREH = {('deep_forest', 3, 19): -90.0}
def sign(c, r):
    p = tile_c(c, r)
    M = Matrix.Translation((p.x, p.y, 0)) @ Matrix.Rotation(math.radians(SCHILD_DREH.get((KARTE, c, r), 0.0)), 4, 'Z')
    with use('balken'): box(DORF, (-6, -6, 0), (6, 6, 170), W1, M=M)
    with use('bretter'): box(DORF, (-40, -8, 118), (40, -3, 162), (1.6, 1.5, 1.4), M=M)
    with use('weiss'):                                          # 348.6 (Befund 7): eingebrannte Schrift in zwei Zeilen wie MapTownIso.signpost
        for row, zc in ((0, 148), (1, 132)):
            for k in range(26):
                u = k / 26
                if 0.12 <= u <= 0.88 and int(h1(k, row, c * 31 + r) * 4) != 0:
                    x0 = -40 + u * 80
                    box(DORF, (x0, -9, zc - 3.5), (x0 + 80 / 26 * 0.7, -7.5, zc + 3.5), lin(0x150E0A), M=M)
def notice(c, r):
    p = tile_c(c, r)
    with use('balken'):
        for s in (-1, 1): box(DORF, (p.x + s * 50 - 6, p.y - 6, 0), (p.x + s * 50 + 6, p.y + 6, 200), W1)
    with use('bretter'): box(DORF, (p.x - 56, p.y - 6, 90), (p.x + 56, p.y - 1, 190), (1.5, 1.4, 1.3))
    with use('stoff'):
        for k in range(5): box(DORF, (p.x - 46 + k * 19, p.y - 8, 110 + 30 * (k % 2)), (p.x - 32 + k * 19, p.y - 6, 140 + 30 * (k % 2)), (1.05, 1.0, 0.85))
    with use('schindel'):
        for s in (-1, 1):
            M = Matrix.Translation((p.x, p.y + s * 14, 208)) @ Matrix.Rotation(math.radians(35 * s), 4, 'X')
            box(DORF, (-64, -18, -2), (64, 18, 3), W1, M=M)
    # 29.3 wie alt (MapTownIso.noticeBoard fresh): der neue Aushang, blass und sauber ueber den alten, leicht schief, mit dunkelrotem
    # Siegelwachs statt Nagel; eigenes Netz am Brett, gebiet.gd zettel zeigt es, solange etwas Ungelesenes haengt
    eigenes('Gruppe_brett_%d_%d_Zettel' % (c, r), zettel_neu, p)
def zettel_neu(p):
    M = Matrix.Translation((p.x, p.y - 8, 143)) @ Matrix.Rotation(math.radians(-5), 4, 'Y')
    with use('weiss'):
        box(DORF, (-17, -2, -26), (17, 0, 26), (1.08, 1.02, 0.86), M=M)
        for k in range(6):                                      # Schrift: dunkle kurze Striche, die letzte Zeile kuerzer
            for s in range(5 if k < 5 else 3):
                if h1(k, s, 29) > 0.15: box(DORF, (-12 + s * 5, -2.4, 4 - k * 4.8), (-8.2 + s * 5, -2, 5.6 - k * 4.8), lin(0x2A2018), M=M)
        n = 10; siegel = lin(0xA82A1C)
        rand = [M @ Vector((math.cos(2 * math.pi * k / n) * 6.5 * (0.9 + 0.2 * h1(k, 3, 29)), -2, 16 + math.sin(2 * math.pi * k / n) * 6.5)) for k in range(n)]
        mitte = M @ Vector((0, -4.5, 16))
        for k in range(n): add_face(DORF, [rand[k], rand[(k + 1) % n], mitte], siegel)
def stab(P, a, b, rr, col, n=6):
    """schraeger Stab von a nach b (Halbmesser rr), n Seiten, ohne Kappen"""
    d = (b - a).normalized(); e1 = d.orthogonal().normalized(); e2 = d.cross(e1)
    ring = lambda q: [q + (e1 * math.cos(2 * math.pi * k / n) + e2 * math.sin(2 * math.pi * k / n)) * rr for k in range(n)]
    ra, rb = ring(a), ring(b)
    for k in range(n): add_face(P, [ra[k], ra[(k + 1) % n], rb[(k + 1) % n], rb[k]], col)
# 612 (Chef 07.11., t268: „Heuhaufen (3x im Süden) sind super Klone und sehen weniger wie Heuhaufen, sondern eher wie aufgespießte
# Dinge aus“; 12.11., 08:28: „der wie ein Stein aussieht“): vorher eine Kugel mit Stab 70 cm darueber, alle gleich. Jetzt wie alt
# (MapWoodIso.hay, haySize; Masse etwas gedrungener, der Schober 1,5 statt 1,7 m) drei Ansichten als Drehkoerper mit Halmen: Schober um eine Stange (nur das verwitterte Ende ragt kurz
# heraus, oben vom Regen grau), flacher loser Haufen mit Heugabel, runder Hocken. Halme laufen senkrecht die Seiten hinab (Textur
# laengs), einzelne stehen ab, am Fuss liegt loses Heu als ausgefranster Saum; rund schattiert statt Flaechen (las sich als Stein). Die Ansicht folgt der
# Reihenfolge der Heukacheln auf der Karte, so stehen nie zwei gleiche nebeneinander (die drei im Sueden: 0, 1, 2).
HEU_KACHELN = [(c_, r_) for r_ in range(R0, R1 + 1) for c_ in range(C0, C1 + 1) if ch(c_, r_) == 'y']
HEU = {0: (0.40, 87.0, 2.4, 0.06), 1: (0.46, 43.0, 1.5, 0.0), 2: (0.36, 66.0, 2.8, 0.03)}   # Halbmesser (Kachel), Hoehe (U), Woelbung, Bauch
def hay(c, r):
    p = tile_c(c, r); v = HEU_KACHELN.index((c, r)) % 3; seed = 960 + v * 31 + c * 7 + r * 13
    R0_, H_, bulge, bauch = HEU[v]; R = R0_ * TS; H = H_ * U
    sx = 1.15 if v == 1 else 1.0; sy = 0.92
    lean = Vector((math.cos(seed), math.sin(seed), 0)) * (0.05 if v != 1 else 0.02)   # leicht zu einer Seite gesackt
    def rad(u): return R * max(0.0, 1 - u ** bulge) ** 0.55 * (1 + bauch * math.sin(math.pi * min(1.0, u * 1.4)))
    def farbe(u, a):
        strk = vn(a * 3.5, u * 3.0, seed + 3)                       # Streifen laengs, wie alt (streak)
        col = mixc((1.12, 1.06, 0.92), (0.86, 0.8, 0.68), min(1.0, 0.2 + strk * 0.6))
        if strk > 0.78: col = mixc(col, (0.62, 0.55, 0.45), 0.5)
        if v != 1 and u > 0.55: col = mixc(col, (0.8, 0.8, 0.76), min(0.75, (u - 0.55) * 1.8 * vn(a * 1.2, u * 5, seed + 5) * 1.6))
        if u < 0.1: col = sc(col, 0.62 + 3.8 * u)                    # Fuss im eigenen Schatten
        return col
    n = 28; nu = 16
    with use('heu'):
        ring = []; us = []
        for i in range(-1, nu + 1):
            u = (max(0, i) / nu) ** 0.85; z = 0.0 if i < 0 else 3.0 + u * (H - 3.0); us.append(z / H)
            if i == nu:
                q = p + lean * z + Vector((0, 0, z)); n0 = len(DORF.V)
                DORF.V.append(q); DORF.C.append(farbe(u, 0.0)); ring.append([n0]); continue
            n0 = len(DORF.V); pts = []
            for k in range(n):
                a = 2 * math.pi * k / n
                f = 1 + 0.07 * (vn(a * 2.5 + seed, u * 4, seed) - 0.5) + 0.035 * math.sin(11 * a + 3 * u + seed)   # Buescheligkeit
                if i < 0: f *= 1.1 + 0.16 * h1(k, seed, 7)            # am Boden liegt loses Heu, ausgefranst
                rr = rad(u) * f
                pts.append(p + lean * z + Vector((math.cos(a) * rr * sx, math.sin(a) * rr * sy, z)))
                DORF.C.append(sc(farbe(u, a), 0.85) if i < 0 else farbe(u, a))
            DORF.V += pts; ring.append(list(range(n0, n0 + n)))
        circ = 2 * math.pi * R / SCALE['heu']
        def flaeche(ix, uv):
            DORF.S.add(len(DORF.F)); DORF.F.append(tuple(ix)); DORF.UV.append(uv); DORF.M.append('heu')
        for i in range(len(ring) - 1):
            a, b = ring[i], ring[i + 1]; za, zb = us[i] * H / SCALE['heu'], us[i + 1] * H / SCALE['heu']
            for k in range(n):
                u0, u1 = circ * k / n, circ * (k + 1) / n
                if len(b) == 1: flaeche([a[k], a[(k + 1) % n], b[0]], [(u0, za), (u1, za), ((u0 + u1) / 2, zb)])
                else: flaeche([a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]], [(u0, za), (u1, za), (u1, zb), (u0, zb)])
        # einzelne Halme stehen ab (schmale Streifen, schraeg nach aussen und unten)
        for k in range(64):
            u = 0.04 + 0.85 * h1(k, seed, 21); a = 2 * math.pi * h1(k, seed, 22); z = 3.0 + u * (H - 3.0); rr = rad(u)
            o = p + lean * z + Vector((math.cos(a) * rr * sx, math.sin(a) * rr * sy, z))
            out = Vector((math.cos(a), math.sin(a), 0)); tng = Vector((-math.sin(a), math.cos(a), 0))
            ln = 10 + 12 * h1(k, seed, 23); w = 0.8
            e = o + out * ln * 0.6 + tng * (h1(k, seed, 24) - 0.5) * ln * 0.7 + Vector((0, 0, -ln * 0.6))
            col = sc((1.05, 1.0, 0.85), 0.85 + 0.25 * h1(k, seed, 25))
            add_face(DORF, [o - tng * w, o + tng * w, e], col, [(0, 0), (0.02, 0), (0.01, ln / SCALE['heu'])])
            add_face(DORF, [o + tng * w, o - tng * w, e], col, [(0.02, 0), (0, 0), (0.01, ln / SCALE['heu'])])
    with use('holz'):
        if v == 0:   # Stange des Schobers: nur das Ende ragt kurz heraus, verwittert grau
            top = p + lean * H + Vector((0, 0, H))
            stab(DORF, top - Vector((0, 0, 30)), top + Vector((1.5, 0, 14)), 2.2, (0.78, 0.76, 0.72))
        elif v == 1:   # Heugabel im Haufen, der Stiel lehnt nach vorn rechts (wie alt), Zinken aus Eisen im Heu
            base = p + Vector((0.04 * TS, 0, 0.55 * H)); end = p + Vector((0.34 * TS, 0.2 * TS, H + 50))
            stab(DORF, base, end, 1.6, (1.15, 1.05, 0.9))
            with use('weiss'):
                for t in (-1, 0, 1):
                    q0 = p + Vector(((0.05 + t * 0.02) * TS, (-0.02 + t * 0.02) * TS, 0.52 * H))
                    stab(DORF, q0, q0 + Vector((-0.05 * TS, 0.01 * TS, -12 * U)), 0.6, lin(0x3A3A3E), n=4)
    SACKSCHATTEN.append((kx(p), 1.1 + 0.25 * (R / (0.38 * TS) - 1)))
    LIGHTS.append(dict(art='heu', pos=[p.x, p.y, 0]))
def yard(c, r):
    """D29.3 wie MapTownIso.yardKind/yard: am Ufer ein Netz (3), an einem Haus ein Holzstapel (0), an Waescheleine oder
    Brunnen Eimer (2), sonst eine Handkarre (1); je drei Ansichten. Masse in Kachel (-1..0 ab der Suedostecke) und U."""
    around = [ch(c - 1, r), ch(c + 1, r), ch(c, r - 1), ch(c, r + 1)]
    kind = 3 if '~' in around else 0 if any(t in '#W^' for t in around) else 2 if any(t in 'qw' for t in around) else 1
    v = look(c, r)
    def P(i, j, z=0.0): return Vector((tx(c) + (1 + i) * TS, ty(r) - (1 + j) * TS, z * U))
    def B(i0, j0, i1, j1, z0, z1, col, m, M=None):
        with use(m): box(DORF, (tx(c) + (1 + i0) * TS, ty(r) - (1 + j1) * TS, z0 * U), (tx(c) + (1 + i1) * TS, ty(r) - (1 + j0) * TS, z1 * U), col)
    wood = ratio(0x5A4430, 0x5A4430); dark = ratio(0x3A2C20, 0x5A4430)
    if kind == 0:                                            # Holzstapel an der Wand, Stirnseiten zum Betrachter; Hackklotz mit Axt
        top = 40 + 4 * v; d = 10.0; rows = int(top / d)
        B(-0.96, -0.78, -0.04, -0.45, 0, (rows - 1.2) * d, lin(0x140E0A), 'weiss')
        for row in range(rows):
            n = int(0.98 * 66 / d) - (row % 2)
            for col in range(n):
                ci = -0.99 + ((row % 2) * 0.5 + col + 0.5) * d / 66; rr_ = d / 2 * (0.82 + 0.16 * h1(col, row, 11 + c)) / 66
                je = -0.4 + (h1(col, row, 12 + r) - 0.5) * 0.06
                zc = (row + 0.5) * d * U; R_ = rr_ * TS; y0, y1 = ty(r) - (1 - 0.78) * TS, ty(r) - (1 + je) * TS
                xc = tx(c) + (1 + ci) * TS
                ring = [(xc + math.cos(k * math.pi / 4) * R_, zc + math.sin(k * math.pi / 4) * R_) for k in range(8)]
                with use('rinde'):
                    for k in range(8):
                        (x0_, z0_), (x1_, z1_) = ring[k], ring[(k + 1) % 8]
                        add_face(DORF, [Vector((x0_, y0, z0_)), Vector((x1_, y0, z1_)), Vector((x1_, y1, z1_)), Vector((x0_, y1, z0_))], W1)
                end = lin(mix_hex(0x8A6A44, 0xC8A672, 0.3 + 0.5 * h1(col, row, 13)))     # helle Stirnseite (Helfer: las sich als Platte)
                with use('weiss'): add_face(DORF, [Vector((x, y1, z)) for x, z in ring], end)
        with use('holz'): cylinder(DORF, P(-0.3, -0.2), 0.11 * TS, 20 * U, 10, W1)
        B(-0.31, -0.21, -0.29, -0.19, 24, 50, W1, 'holz'); B(-0.34, -0.24, -0.26, -0.16, 20, 24, lin(0x3A3836), 'weiss')
    elif kind == 1:                                          # Handkarre, Deichseln am Boden; leer, Saecke, Heu
        i0, i1, j0, j1, z0, z1 = -0.72, -0.16, -0.68, -0.32, 30, 52
        B(i0, j0, i1, j1, z0, z0 + 4, dark, 'bretter')
        for (a0, b0, a1, b1) in ((i0, j0, i1, j0 + 0.03), (i0, j1 - 0.03, i1, j1), (i0, j0, i0 + 0.03, j1), (i1 - 0.03, j0, i1, j1)):
            B(a0, b0, a1, b1, z0 + 4, z1, wood, 'bretter')
        for jj in (j0 - 0.03, j1 + 0.01):                    # Raeder: Felge aus acht Stuecken, Nabe, Speichen
            # Runde 2f: Rad so gross wie der Kasten, das vordere verdeckte ihn; alt r = 0,26 Kachel quer (30 cm), Nabe in Radhoehe
            ci = (i0 + i1) / 2; RW = 0.26 * TS; ZN = RW / U
            # Runde 4 (3): zehn Speichen 5 cm breit lasen sich mit der Tusche als dunkler Klecks; wie alt (MapTownIso.handcart)
            # sechs schmale Speichen, Felge 16 % des Halbmessers, viel Luft dazwischen
            # Runde 5 (2): weiter Kleckse: Speiche 2,8 cm = 1,7 px in der Fernstufe, die Tusche (1,3 px) zieht an jeder Tiefenkante
            # eine Linie, auch auf dem Boden in den Luecken. Wie alt (MapTownIso.handcart: Rad als Scheibe) eine dunkle Scheibe
            # hinter Felge und Speichen (Luecken im Schatten), Speichen nur 0,6 cm davor: keine Tiefenkante innen, Linie nur aussen
            q0 = P(ci, jj + 0.01, ZN); RD = RW - 2.0
            ring = [q0 + Vector((math.cos(k * math.pi / 12) * RD, 0, math.sin(k * math.pi / 12) * RD)) for k in range(24)]
            with use('weiss'):
                for dy in (-1.2, 1.2):
                    pts = [v_ + Vector((0, dy, 0)) for v_ in ring]
                    add_face(DORF, pts if dy > 0 else pts[::-1], lin(0x241A12))
            for k in range(12):
                a = k * math.pi / 6; q = P(ci, jj + 0.01, ZN) + Vector((math.cos(a) * (RW - 2.4), 0, math.sin(a) * (RW - 2.4)))
                M = Matrix.Translation(q) @ Matrix.Rotation(-a, 4, 'Y')
                with use('holz'): box(DORF, (-2.4, -1.8, -RW * 0.27), (2.4, 1.8, RW * 0.27), lin(0x8A6844), M=M)   # alt: Felge 0x4A3624, hier im Schatten des Kastens fast schwarz: heller
                M2 = Matrix.Translation(P(ci, jj + 0.01, ZN)) @ Matrix.Rotation(-a, 4, 'Y')
                if k in (0, 2, 4):
                    with use('holz'): box(DORF, (-1.4, -1.8, -(RW - 4)), (1.4, 1.8, RW - 4), lin(0xA4845C), M=M2)
            B(ci - 0.035, jj - 0.01, ci + 0.035, jj + 0.03, ZN - 3, ZN + 3, lin(0x3A2C20), 'weiss')
        for jj in (j0 + 0.04, j1 - 0.07):                    # Deichseln vom Boden zur Ladeflaeche
            a_, b_ = P(-1.0, jj, 4), P(i0, jj, z0 + 2); L = (b_ - a_).length; ang = math.atan2(b_.z - a_.z, b_.x - a_.x)
            M = Matrix.Translation((a_ + b_) / 2) @ Matrix.Rotation(-ang, 4, 'Y')
            with use('holz'): box(DORF, (-L / 2, -3, -3), (L / 2, 3, 3), lin(0x7A5E40), M=M)     # Runde 2f: Deichseln nicht zu sehen; dicker, heller
        if v == 1:
            for k in range(2):
                with use('stoff'): blob(DORF, P(i0 + 0.16 + k * 0.26, (j0 + j1) / 2, z1 + 6), 0.12 * TS, lin(0x9A8A68), sub=1, squash=0.6, seed=c + k)
        elif v == 2:
            with use('heu'): blob(DORF, P((i0 + i1) / 2, (j0 + j1) / 2, z1), 0.3 * TS, W1, sub=2, squash=0.45, seed=c * 3 + r)
    elif kind == 2:                                          # Eimer mit Eisenreifen; voll und umgedreht, zwei, Eimer und Waschzuber
        def bucket(i, j, rr_, h, full, turned):
            with use('holz'): cylinder(DORF, P(i, j), rr_ * TS, h * U, 10, wood, r2=rr_ * TS * 1.12, cap=turned)
            with use('weiss'):
                for zz in (0.18, 0.82): cylinder(DORF, P(i, j, h * zz - 1.2), rr_ * TS * (1.01 + 0.12 * zz), 2.4 * U, 10, lin(0x2A2826), cap=False)
                if not turned: cylinder(DORF, P(i, j, h * 0.85 if full else h * 0.3), rr_ * TS * 1.08, 0.5, 10, lin(0x2A363C if full else 0x1A120C))
        if v == 0: bucket(-0.62, -0.5, 0.09, 24, True, False); bucket(-0.35, -0.42, 0.09, 24, False, True)
        elif v == 1: bucket(-0.62, -0.5, 0.09, 24, True, False); bucket(-0.38, -0.55, 0.085, 22, False, False)
        else: bucket(-0.3, -0.3, 0.085, 22, True, False); bucket(-0.62, -0.58, 0.24, 18, True, False)
    else:                                                    # Netz zum Trocknen am Ufer zwischen zwei Stangen, durchhaengend
        # Runde 3 (4): das Ufer aus wfield reicht in den Hof (22/27 stand eine Stange im Wasser): Reihe und Lage im Trockenen suchen
        # Runde 4 (4): Punkt trocken reichte nicht: der Boden ist ein Netz aus Viertelkacheln, zwischen den Ecken linear; eine tiefe
        # Ecke 0,25 Kachel weiter zieht die Flaeche unter den Wasserspiegel (-10 cm). Jetzt alle Netzecken im Umkreis flach (w < 0,4)
        def wet(i, j):                                       # hoechstes w der Netzecken im Umkreis
            X, Y = c + 1 + i, r + 1 + j; x0, y0 = math.floor(X * 4) / 4, math.floor(Y * 4) / 4
            return max(float(wfield(x0 + a * 0.25, y0 + b * 0.25)) for a in (-1, 0, 1, 2) for b in (-1, 0, 1, 2))
        def dry(i, j): return wet(i, j) < 0.4
        # Runde 5 (3): Stange an der Uferkante, 2,1 m hoch vor dem Fluss (22/27, Fluss noerdlich, Blick von Sueden) las sich als
        # Leiter: trockene Lage mit w < 0,3 (weg vom Ufer), davon die laengste, dann die trockenste
        # Runde 9 (Helfer an Lauf 33: 22/27 nur 0,4 Kacheln, wirkte hochkant): bis an den Ostrand der Kachel (nicht hinein, die Nachbarkachel
        # ist begehbar), kurze Netze niedriger (unten Hz), damit sie breiter als hoch sind
        i0, i1, j = -0.86, -0.14, -0.5; best = None; ost = -0.04
        for jj in (-0.8, -0.7, -0.6, -0.5, -0.4, -0.3, -0.2, -0.15):
            for L in (1.0, 0.86, 0.72, 0.6, 0.5, 0.4):
                for a in (-0.86, -0.8, -0.74, -0.68, -0.62, -0.56, -0.5, -0.44, -0.38):
                    if a + L > ost: continue
                    m_ = max(wet(a + L * k / 6, jj + dj) for k in range(7) for dj in (-0.08, 0.08))
                    key = (m_ >= 0.36, -L, round(m_, 2))     # erst weit genug weg (w < 0,36; Runde 9: 0,3 liess bei 22/27 nur 0,4 Kacheln), dann lang, dann trocken
                    if m_ < 0.4 and (best is None or key < best[0]): best = (key, a, a + L, jj)
        hit = best is not None
        if hit: _, i0, i1, j = best
        print('NETZPLATZ', c, r, 'trocken' if hit else 'NASS', i0, i1, j, 'w', best[0][2] if hit else '-')
        # Runde 11 (Chefrunde 25.10., 11:48: Netz -> Reusen): statt des Trockennetzes Fischreusen aus Weide am Ufer, liegend (Ansicht 0: zwei
        # nebeneinander, 1: eine liegt, eine steht auf der Muendung zum Trocknen, 2: eine liegt quer); Korb mit Fischen daneben wie alt
        def reuse(mitte, gier, steht=False, s=1.0, seed=0):
            prof = [(0, 13), (6, 17), (30, 18), (55, 16), (78, 9), (90, 4), (94, 3)]
            prof = [(z * s, rr * s) for z, rr in prof]
            if steht: M = Matrix.Translation(mitte) @ Matrix.Rotation(gier, 4, 'Z') @ Matrix.Rotation(0.08, 4, 'X')
            else: M = Matrix.Translation(mitte + Vector((0, 0, 17 * s))) @ Matrix.Rotation(gier, 4, 'Z') @ Matrix.Rotation(-math.pi / 2, 4, 'X') @ Matrix.Translation((0, 0, -47 * s))
            n = 12
            def ring(z, rr): return [M @ Vector((math.cos(2 * math.pi * k / n) * rr, math.sin(2 * math.pi * k / n) * rr, z)) for k in range(n)]
            hell, dunkel = lin(0xC8A86C), lin(0x5A4428)                       # Weide geschaelt hell, Bindungen dunkel (Helfer: dunkelbraune Klumpen)
            with use('holz'):
                for (z0, r0), (z1, r1) in zip(prof, prof[1:]):
                    a, b = ring(z0, r0), ring(z1, r1)
                    for k in range(n):
                        col = hell if (k + int(z0 / 8)) % 2 else mixc(hell, dunkel, 0.45)   # geflochten: Felder versetzt
                        add_face(DORF, [a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]], col)
                for z_ in (3, 30, 56):                                      # Reifen: dunkle Baender etwas ueber dem Geflecht
                    rr = next(r0 + (r1 - r0) * (z_ * s - z0) / (z1 - z0) for (z0, r0), (z1, r1) in zip(prof, prof[1:]) if z0 <= z_ * s <= z1)
                    a, b = ring((z_ - 1.5) * s, rr + 0.8), ring((z_ + 1.5) * s, rr + 0.8)
                    for k in range(n): add_face(DORF, [a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]], dunkel)
                add_face(DORF, ring(prof[-1][0], prof[-1][1])[::-1], dunkel)     # zugebundenes Ende
            with use('weiss'):                                              # Muendung: Trichter nach innen, dunkel (kein Blick ins Leere)
                a, b = ring(0.5 * s, 12.5 * s), ring(22 * s, 3 * s)
                for k in range(n): add_face(DORF, [b[k], b[(k + 1) % n], a[(k + 1) % n], a[k]], lin(0x2A2014))
                add_face(DORF, ring(22 * s, 3 * s), lin(0x120E0A))
        L_ = (i1 - i0) * TS
        s1 = min(1.25, L_ / 90.0) if L_ > 50 else 0.75
        mid = P((i0 + i1) / 2, j)
        if v == 0:
            reuse(mid + Vector((0, 9, 0)), math.pi / 2 + 0.12, s=s1, seed=1)
            if dry((i0 + i1) / 2, j + 0.32): reuse(P((i0 + i1) / 2 + 0.05, j + 0.32), math.pi / 2 - 0.2, s=s1 * 0.85, seed=2)
        elif v == 1:
            reuse(mid, math.pi / 2 - 0.1, s=s1, seed=3)
            if dry(i1 - 0.1, j + 0.28): reuse(P(i1 - 0.1, j + 0.28), 0.4, steht=True, s=0.8, seed=4)
        else:
            reuse(mid, math.pi / 2 + 0.5, s=s1 * 0.9, seed=5)
        # neben dem Netz, sonst dahinter; kein Platz: kein Korb (Helfer: Korb mitten vor dem Netz verdeckte es als Sack)
        kp = next(((x, y) for x, y in ((i0 - 0.17, j), (i1 + 0.17, j), (-0.3, j - 0.3)) if -0.9 <= x <= ost - 0.05 and -0.9 <= y <= -0.1 and dry(x, y)), None)
        ki, kj = kp if kp else (0.0, 0.0)
        # Runde 7 (Helfer: dunkler Klumpen am Fuss): Korb und Rolle, 20 cm klein, waren mit Tusche fast nur Umriss; ohne Tusche, Korb heller (alt 0x8A6E44)
        if v != 2 and kp:                                     # Runde 9: auch Ansicht 0 mit Korb (Helfer: kein Korb zu sehen)
            with use('bluete_korb'): cylinder(DORF, P(ki, kj), 0.1 * TS, 12 * U, 10, lin(0xA08050), r2=0.12 * TS)
        if v == 2 and kp:
            with use('bluete_korb'): cylinder(DORF, P(ki, kj), 0.1 * TS, 5 * U, 10, lin(0x9A8A64))
@je_baum
def outer_tree(c, r, at=None, gen=None):
    """Baum im Waldring; 348.6 (Befund 6: Klumpen, Staemme in Reihe): wie MapFlora.objects ein Drittel Fichten, Eichen in
    drei Groessen, in der Kachel um 0,35 versetzt. 505c: gen = eigener Zufall fuer neue Baeume (rnd bleibt fuer den Rest gleich)"""
    gen = gen or rnd
    zufall = Vector((gen.uniform(-0.35, 0.35) * TS, gen.uniform(-0.35, 0.35) * TS, 0))
    # 491 (Sicht 353a: Weg voraus erkennbar, Held ganz zu sehen): im Wald ruecken Baeume am Weg von den begehbaren Nachbarn weg,
    # ihre Kronen etwas kleiner; das Dorf bleibt, wie es ist
    weg_nah = []
    if KARTE != 'village' and at is None:
        weg_nah = [tile_c(c, r) - tile_c(nc, nr) for nc, nr in ((c + 1, r), (c - 1, r), (c, r + 1), (c, r - 1)) if ch(nc, nr) in WALK]
        if weg_nah:
            weg_v = sum(weg_nah, Vector((0, 0, 0)))
            zufall = (weg_v.normalized() * 0.3 * TS if weg_v.length > 1 else Vector((0, 0, 0))) + zufall * 0.3
    p = trocken((at if at is not None else tile_c(c, r)) + zufall, rad=1.0)
    if at is None: STAMM[(c, r)] = p
    k0 = 13 if at is not None else 0
    g = (0.82, 1.0, 1.15)[int(h1(c, r, 3 + k0) * 3)] * (0.85 if weg_nah else 1.0)
    if h1(c, r, 2 + k0) < 0.3:
        spruce(DORF, p, 82 * g, c * 41 + r * 7 + k0); return          # Lauf 15: Spitzen stachen aus den Eichenkronen
    with use('rinde'): cylinder(DORF, p, 16 * g, 230 * g, 6, (0.6, 0.6, 0.6), cap=False, r2=10 * g)
    oak_crown(DORF, p + Vector((0, 0, 240 * g)), 110 * g, sc(LEAF_OL if h1(c, r, 4 + k0) < 0.25 else LEAF_L, 0.9), c * 7 + r * 3 + k0,
              squash=0.74 + 0.07 * int(h1(c, r, 5 + k0) * 3), clumps=7)
BUSCH_F = [((0.15, 0.22, 0.13), (0.45, 0.6, 0.36)), ((0.11, 0.19, 0.15), (0.35, 0.52, 0.4)), ((0.19, 0.22, 0.1), (0.52, 0.57, 0.3)),
           ((0.13, 0.17, 0.09), (0.4, 0.47, 0.26)), ((0.17, 0.2, 0.16), (0.42, 0.5, 0.42)), ((0.2, 0.2, 0.09), (0.5, 0.5, 0.26))]
def bush(c, r, rand=False):
    """niedriger Busch wie MapWoodIso.bushObj; Runde 10 (Helfer an Lauf 35: gestempelt, gleiche Groesse und Lage, in Reihen, eckig):
    ein bis zwei Straeucher frei in der Kachel, Groesse 0,7-1,3, Kern und zwei bis fuenf Ballen ungleich darum, drei Gruentoene, rund.
    Runde 11 (Urteil Chef 12:11: Buschreihe am Kornfeld, alle gleiche Textur): sechs Gruentoene, jeder Busch eigene Lage der Textur
    und eigene Helligkeit; am Rand (rand) Luecken, Gruppen, quer zur Reihe weit versetzt"""
    n_ = 1 + (h1(c, r, 23) < 0.35)
    if rand: n_ = (0, 1, 1, 2, 2, 3)[int(h1(c, r, 31) * 6)]
    for s in range(n_):
        sp = 1.0 if rand else 0.7
        p = trocken(tile_c(c, r) + Vector(((h1(c, r, 22 + s * 7) - 0.5) * TS * sp, (h1(c, r, 24 + s * 7) - 0.6) * TS * sp, 0)))
        if fuss_verdeckt(p): continue
        RAND_NIEDRIG.add((c, r))                                    # 1022: fuer den Randtest (info rand), nur ausserhalb gezaehlt
        g = (0.65 + 0.45 * h1(c, r, 25 + s * 7)) * (0.7 if dach_davor(c, r, HAUS | set('xz')) else 1.0)   # Helfer Runde 10b: grosse Buesche sassen auf dem Dach der Wache
        if rand: g *= 0.75 + 0.6 * h1(c, r, 32 + s)
        dk, li = BUSCH_F[int(h1(c, r, 26 + s * 7) * len(BUSCH_F))]
        hk = 0.85 + 0.3 * h1(c, r, 33 + s)
        dk, li = sc(dk, hk), sc(li, hk)
        n = 2 + int(h1(c, r, 27 + s * 7) * 4); a0 = rnd.uniform(0, 6.3)
        def col(v, nn, dk=dk, li=li): return mixc(dk, li, max(0.0, nn.x * 0.55 + nn.z * 0.7) * 0.8)
        u0 = len(DORF.UV); ou, ov = rnd.random(), rnd.random()
        with use('laub_busch'):          # eigenes Material: Kontur nach dem Licht im Zeichner (gebiet.gd, Chef 25.10., 10:16)
            blob(DORF, p + Vector((0, 0, 30 * g)), 34 * g, col, sub=2, squash=0.75 - 0.15 * h1(c, r, 34 + s), seed=c * 5 + r * 11 + s, smooth=True, bump=0.3)
            for k in range(n):
                a = a0 + 2 * math.pi * k / n + rnd.uniform(-0.5, 0.5); d = rnd.uniform(18, 30) * g
                q = p + Vector((math.cos(a) * d, math.sin(a) * d * 0.8, (20 + rnd.uniform(-4, 12)) * g))
                blob(DORF, q, rnd.uniform(17, 27) * g, col, sub=1, squash=0.8, seed=k + c * 5 + r * 11 + s * 3, smooth=True, bump=0.3)
        for i in range(u0, len(DORF.UV)): DORF.UV[i] = [(u + ou, v + ov) for u, v in DORF.UV[i]]
@je_baum
def young(c, r, k):
    """junge Fichte wie MapFlora.spruce(young): etwas groesser als ein Mensch, im Sueden der Kachel"""
    p = trocken(tile_c(c, r) + Vector(((h1(c, r, 18 + k) - 0.5) * TS * 0.6, -TS * (h1(c, r, 20 + k) * 0.3 - 0.05), 0)), rad=0.8)
    if fuss_verdeckt(p): return
    RAND_NIEDRIG.add((c, r))
    hh = 190 + 50 * h1(c, r, 6 + k)
    spruce(DORF, p, hh / 3.5, c * 53 + r * 5 + k, tiers=4)
def low(c, r, art, rand=False):
    if art == 'busch' or dach_davor(c, r): bush(c, r, rand)
    else:
        for k in range(2 if art == 'jung2' else 1): young(c, r, k)
# 348.6 (Befund 4, Fluss an der Kirche unter Kronen): Bewuchs und Waldring wie das alte Spiel aus dem Export
# (MapFlora.shades: niedrig, wo eine hohe Krone Wichtiges verdeckt; MapEdge.spot: frei vor Wegen und Wasser, Hecke vor Feldern)
LOW = {(x, y): a for x, y, a in K.get('bewuchs', [])}
RING = 6                                                                    # wie MapEdge.RING: so viele Reihen Wald hinter dem Rand
RING_DA = {(x, y) for x, y, _ in K.get('ring', [])}
def ring_offen(x, y):
    """wie MapEdge.spot open: ein Ausgang (Weg, Wasser, Wiese) liegt am Rand daneben, der Wald bleibt dort bis CLOSE offen"""
    cx, cy = min(max(x, C0), C1), min(max(y, R0), R1)
    entlang = y < R0 or y > R1
    return any((ch(min(max(cx + k, C0), C1), cy) if entlang else ch(cx, min(max(cy + k, R0), R1))) != 'T' for k in range(-3, 2))
RING_BAUM = set()                                                           # 505c: Kacheln mit Baum (Randwald dahinter, Schatten der Maske)
for x, y, art in K.get('ring', []):                                         # Waldrand: Baeume um die Karte (Rahmen wie im Spiel)
    d = max(C0 - x, x - C1, R0 - y, y - R1)
    if art.startswith('baum'):
        # weiter draussen sieht die Kamera nicht hin; Runde 11 (Urteil Chef 12:11: suedlicher Ortsrand ohne Abschluss): im Sueden und
        # Osten (zur Kamera hin, unten im Bild; Grundansicht wie alt, 3486 a) der ganze Ring und dahinter weiter Wald bis 9 Kacheln
        # 1022 (Chef 12.11., 08:26, Blick nach Norden ueber den Schlagbaum: Weg offen bis an den Bildrand, Wald nicht dicht): im
        # Norden und Westen fehlten die Reihen 5 und 6, gerade die, in denen der Wald ueber einem Ausgang zugeht (MapEdge.CLOSE 5);
        # jetzt auf jeder Seite der ganze Ring wie alt (27m: sechs Reihen, dann dunkel, gebiet.gd rand_licht)
        if d > RING: continue
        gen = rnd                                                           # 1022: ganzer Ring ringsum
        if im_gang(x, y, 0.35):                                             # 1022 (Chef 13.11.): ueber dem Weg kein Baum, er laeuft durch den Wald
            for _ in range(4 if art == 'baum2' and d <= 2 else 2): gen.uniform(0, 1)   # Zufall wie outer_tree verbraucht, der Rest bleibt gleich
            continue
        outer_tree(x, y, gen=gen); RING_BAUM.add((x, y))
        if art == 'baum2' and d <= 2:                                                      # dichter als innen: zweiter Baum, halbe Kachel versetzt (nur vorn: Dreiecke)
            p0 = tile_c(x, y); outer_tree(x, y, p0 + Vector((-TS / 2, TS / 2, 0)), gen=gen)
    else: low(x, y, art, rand=True)
# 1022 (689 „Suedrand ohne Abschluss“): im Dorf liess der Ring vor Feldern und Beeten ab der dritten Reihe Luecken (MapEdge: dort keine
# hohen Kronen, die Felder bleiben im Blick); dort jetzt niedriges Gebuesch bis Reihe 4, dahinter ist es dunkel (rand_licht)
if KARTE == 'village':
    for y in range(R0 - 4, R1 + 5):
        for x in range(C0 - 4, C1 + 5):
            d = max(C0 - x, x - C1, R0 - y, y - R1)
            if 3 <= d <= 4 and (x, y) not in RING_DA and not ring_offen(x, y): bush(x, y, True)
RING_ART = {(x, y): art for x, y, art in K.get('ring', [])}
# 505 Lauf 2 (Chef 04.11., 17:18, Bild 505-nord-257: „der enge Wald am Schlagbaum fehlt ein bisschen. Oder Sträucher“): die Gasse
# hinter dem Rand war so breit wie alt (MapEdge.spot: frei bis 3 Kacheln neben dem Weg, Tiefe unter 5) und dort leer; jetzt stehen
# auf den freien Kacheln neben dem Weg Straeucher (Tiefe 1, 2) und junge Fichten (3 bis 6), der Weg selbst bleibt frei.
# Eigener Zufall: rnd laeuft danach weiter wie vorher, der Rest der Karte bleibt gleich
GASSE = 0
if KARTE in ('village', 'forest', 'deep_forest'):
    rnd_st = rnd.getstate()
    for y in range(R0 - 6, R1 + 7):
        for x in range(C0 - 6, C1 + 7):
            d = rand_tiefe(x, y)
            # frei: kein Baum, kein Busch aus dem Ring (ein Baum des Rings, der dem Weg wich, macht hier Platz fuer den Strauch)
            if d < 1 or d > 6 or (x, y) in RING_BAUM or not RING_ART.get((x, y), 'baum').startswith('baum'): continue
            if im_gang(x, y, 0.35) or not im_gang(x, y, 2.4): continue
            if any(chk(x + i, y + j) in WATER for i in (-1, 0, 1) for j in (-1, 0, 1)): continue
            if d <= 2: bush(x, y)
            else: young(x, y, 0)
            GASSE += 1
    rnd.setstate(rnd_st)
print('GASSE', KARTE, GASSE, 'Kacheln mit Strauch oder junger Fichte neben den Ausgaengen')
for y in range(R1 + 7, R1 + 10):                                            # 505c: ersetzt durch den Randwald ringsum (randwald_aussen)
    for x in range(C0 - 6, C1 + 7):
        if h1(x, y, 41) < 0.85: rnd.uniform(0, 1); rnd.uniform(0, 1)       # Zufall wie vorher verbraucht, der Rest bleibt gleich
qq = []
for r in range(R0, R1 + 1):
    for c in range(C0, C1 + 1):
        t = ch(c, r)
        if t == 'w': gruppe('brunnen', c, r, well, c, r)
        elif t == 'm' and ch(c - 1, r) != 'm' and (c, r) in MARKT_STAND: gruppe('stand', c, r, markt_stand, c, r)   # 4.3
        elif t == 'm' and ch(c - 1, r) != 'm': gruppe('stand', c, r, stall, c, r, c)
        elif t == 'b' and (c, r) in MARKT_NEBEN: pass   # 4.3: Kachel gehoert zu einem Stand (Fass dort aus markt.json)
        elif t == 'l': gruppe('laterne', c, r, lamp, c, r)
        elif t == 'n': bench(c, r)
        elif t == 'b': barrel(c, r)
        elif t == '@': gruppe('amboss', c, r, amboss, c, r)
        elif t == 'T': low(c, r, LOW[(c, r)]) if (c, r) in LOW else tree(c, r)
        elif t == 'f': flowers(c, r)
        elif t == 'q': qq.append((c, r))
        elif t == 'S': gruppe('schild', c, r, sign, c, r)
        elif t == '!': gruppe('brett', c, r, notice, c, r)
        elif t == 'y': gruppe('heu', c, r, hay, c, r)   # 612: Schober bis 1,7 m, verdeckt den Helden wie ein Stand
        elif t == 'p': yard(c, r)
if qq: washline(qq)

# ---------------------------------------------------------------- 348.6 weitere Dinge (Chef 28.10., 00:07: „weitere Objekte platzieren“)
# Bestand geprueft (LISTE-BESTAND.md): Kisten aus dem Dorfbausatz (Prop_Crate), Felsen und Pilze aus dem Naturbausatz (376: Felsen,
# Kiesel, Pilze, Farn ja; Baeume nein). Nur auf Kacheln, die man nicht betritt (Fass, Stand, Baum), Kollision bleibt wie sie ist.
# DINGE=0: ohne
def fremd_teil(name, M, k=1.0, farbe=None):
    """Teil des Naturbausatzes (Meter, glTF): Farbe aus seiner Textur je Ecke in die Eckfarbe, Material weiss (keine Kachelung)"""
    import glob
    d = glob.glob(glob.escape(os.path.expanduser(os.environ.get('CC0', '~/cc0'))) + '/stylized-nature-megakit/glTF')[0]
    vor = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=d + '/' + name + '.gltf')
    neu = [o for o in bpy.data.objects if o not in vor]
    for o in neu:
        if o.type != 'MESH': continue
        me = o.data; W = M @ Matrix.Scale(100.0, 4) @ o.matrix_world
        uvl = me.uv_layers.active.data if me.uv_layers.active else None
        for poly in me.polygons:
            bild = None
            if me.materials:
                nt = me.materials[poly.material_index].node_tree
                bild = next((n.image for n in nt.nodes if n.type == 'TEX_IMAGE' and n.image), None) if nt else None
            pts, cols = [], []
            for li in poly.loop_indices:
                pts.append(W @ me.vertices[me.loops[li].vertex_index].co)
                c = (0.5, 0.5, 0.5)
                if bild is not None and uvl is not None:
                    if bild.name not in PIX:
                        PIX[bild.name] = np.array(bild.pixels[:]).reshape(bild.size[1], bild.size[0], bild.channels)
                    px = PIX[bild.name]; u, v = uvl[li].uv
                    c = tuple(px[int((v % 1.0) * (px.shape[0] - 1)), int((u % 1.0) * (px.shape[1] - 1)), :3])
                cols.append(sc(c, k))
            if farbe is not None:
                nn = (pts[1] - pts[0]).cross(pts[-1] - pts[0]); nn = nn.normalized() if nn.length > 1e-9 else Vector((0, 0, 1))
                cols = [farbe(q, nn) for q in pts]
            with use('weiss'):
                n0 = len(DORF.V); add_face(DORF, pts, W1)
                DORF.C[n0:] = cols
            if poly.use_smooth: DORF.S.add(len(DORF.F) - 1)
    for o in neu: bpy.data.objects.remove(o, do_unlink=True)
PIX = {}
def dinge_mehr():
    nb = [(c, r) for r in range(R0, R1 + 1) for c in range(C0, C1 + 1)]
    mitte = Vector((tx((C0 + C1) / 2), ty((R0 + R1) / 2), 0))
    # Felsen an jeder vierten Baumkachel, nicht am Wasser. Lauf 1 (Helfer 01:3x: Felsen weiss-mint wie Kristall, steckten im Stamm,
    # Pilze nirgends zu sehen): Farbe Feldstein mit Moos am Fuss statt der hellen Bausatztextur; auf der Seite der Kachel, die vom
    # Stamm abgewandt ist (sonst zur Dorfmitte); keine Pilze (zu klein, 880 Dreiecke je Stueck)
    # Lauf 4 (Helfer 03:13: Moos fast schwarz; 03:5x: kaum oliv, hebt sich vom Gras nicht ab): Moos hell gelbgruen bis 40 cm hoch,
    # Seiten weniger abgedunkelt
    # Lauf 5 (Helfer 04:25: Felsen gelb-oliv wie Buesche): sie sind nur 26 bis 36 cm hoch, das Moos bis 40 cm deckte fast alles;
    # jetzt Moos nur unten (bis 12 cm), Stein kuehl grau
    stein = lambda p, nn: sc(mixc(lin(0x84848A), lin(0x7E8A44), ss(12, 2, p.z) * (0.55 + 0.45 * vn(p.x / 25, p.y / 25, 92))),
                             (0.85 + 0.3 * vn(p.x / 18 + p.z / 18, p.y / 18, 93)) * (0.85 + 0.3 * max(0.0, nn.z)))
    from mathutils.bvhtree import BVHTree
    SV, SF = [], []                                               # alles bis hier: Boden, Baeume, Zaeune und die Gruppen (Haeuser, Staende)
    for P_ in [DORF] + [g[1] for g in GRUPPEN]:
        n0 = len(SV); SV += P_.V; SF += [tuple(n0 + i for i in f) for f in P_.F]
    sicht = BVHTree.FromPolygons(SV, SF)
    blick = Vector((ZUR_KAMERA[0], -ZUR_KAMERA[1], 0)) * math.cos(math.radians(30)) + Vector((0, 0, math.sin(math.radians(30))))
    # Lauf 4, zweiter Lauf (Helfer 03:5x: ein Fels ohne Baum, an einer Kachel mit niedrigem Bewuchs statt Baum; am Suedrand vorn im Bild
    # stehen die Baeume des Waldrings ausserhalb der Karte, dort lag keiner): nur wo ein Stamm steht, auch im ganzen Waldring
    rand = [(c, r) for c, r in STAMM if not (C0 <= c <= C1 and R0 <= r <= R1) and max(C0 - c, c - C1, R0 - r, r - R1) <= 9]
    for c, r in nb + rand:
        if (c, r) not in STAMM: continue
        # Lauf 4 (Helfer 03:13: Fels nie sichtbar am Stamm; nachgemessen mit Strahlen zur Kamera der Grundansicht, 30 Grad aus Suedost:
        # 64 von 72 Felsen und fast alle Stammfuesse lagen hinter Kronen und Daechern 2 bis 5 m davor). Jetzt: an jeder zweiten
        # Baumkachel (einzeln stehend: jeder) die erste freie Lage um den Stamm, zur Kamera und bis 75 Grad seitlich; keine frei: kein Fels
        if C0 <= c <= C1 and R0 <= r <= R1 and ch(c, r) != 'T': continue
        allein = sum(ch(c + i, r + j) == 'T' for i in (-1, 0, 1) for j in (-1, 0, 1)) <= 3
        if not allein and h1(c, r, 501) > 0.5: continue
        if any(chk(c + i, r + j) == '~' for i in (-1, 0, 1) for j in (-1, 0, 1)): continue   # chk: Fluss am Rand fortgesetzt
        p = tile_c(c, r); st = STAMM[(c, r)]
        sg = 1 if h1(c, r, 505) < 0.5 else -1
        g = 0.13 + 0.05 * h1(c, r, 502)                          # 42 bis 58 cm breit
        q = None
        for w in (35, -35, 55, -55, 75, -75, 15, -15):
            kam = Vector((ZUR_KAMERA[0], -ZUR_KAMERA[1], 0)); kam.rotate(Matrix.Rotation(math.radians(sg * w), 3, 'Z'))
            k = st + kam * 50
            k.x = min(max(k.x, p.x - 46), p.x + 46); k.y = min(max(k.y, p.y - 46), p.y + 46); k.z = 0
            if sicht.ray_cast(k + Vector((0, 0, 22)) + blick * 30, blick, 1500.0)[0] is None: q = k; break
        if q is None: continue
        print('FELS %d,%d bei %.0f,%.0f Stamm %.0f,%.0f Winkel %d%s' % (c, r, q.x, q.y, st.x, st.y, sg * w, ' allein' if allein else ''))
        PRUEF_WASSER['fuesse'].append(('fels', q.x, q.y))
        fremd_teil('Rock_Medium_%d' % (1 + int(h1(c, r, 503) * 3)), Matrix.Translation(q + Vector((0, 0, -4)))
                   @ Matrix.Rotation(h1(c, r, 504) * 6.283, 4, 'Z') @ Matrix.Scale(g, 4), farbe=stein)
    # Kisten neben jedem Fass, in der Ecke der Fasskachel zu zwei begehbaren Nachbarn (nicht an der Hauswand), jede zweite mit
    # einer zweiten obenauf. Lauf 1 (Helfer: Kiste an der Hausecke wie ein Teil des Hauses, mit dem Fass verschmolzen): heller als
    # Balken und Fass
    # Lauf 3 (Helfer 01:51: Kisten so dunkel wie Fass und Balken, die linke verschmolz mit dem Fass): helles Holz wie frisch gesaegte
    # Kiefer. Toenung ueber 1 kommt nicht an (COLOR_0 im glb normiert 0..1, gemessen; Helfer 02:4x: Kiste 51, Fass 49): darum Material
    # weiss mit der Holzfarbe je Ecke, Maserung als Rauschen laengs (keine Ritzzeichen der Textur)
    kist = dict(weiss=lambda p, n: sc(lin(0xB08C5C), 0.82 + 0.22 * vn(p.x / 6 + p.y / 6, p.z / 30, 514)), putz=W1)
    kmat = dict(KIT_MAT, MI_WoodTrim='weiss', MI_WoodTrim_Wear='weiss')
    for c, r in nb:
        if ch(c, r) != 'b' or (c, r) in MARKT_NEBEN: continue   # 4.3: Stand bringt eigene Kisten
        ecken = [(i, j) for i in (-1, 1) for j in (-1, 1) if ch(c + i, r) in WALK and ch(c, r - j) in WALK]
        if not ecken: continue
        i, j = ecken[int(h1(c, r, 513) * len(ecken))]
        p = tile_c(c, r) + Vector((38 * i, 38 * j, 0))
        a = math.radians(-12 + 24 * h1(c, r, 511))
        M = Matrix.Translation(p) @ Matrix.Rotation(a, 4, 'Z') @ Matrix.Scale(0.34, 4)
        kit_teil('Prop_Crate', M, kist, kmat)
        if h1(c, r, 512) < 0.5: kit_teil('Prop_Crate', M @ Matrix.Translation((0.05 * 100, 0, 1.06 * 100)) @ Matrix.Rotation(0.3, 4, 'Z'), kist, kmat)
    # Lauf 4 (Vorschlag Tom 03:17 zu „weitere Objekte“): Kiesel (Naturbausatz Pebble_*, 376) am Rand der Wege zur Wiese, an jeder dritten
    # Wegkachel ein bis drei, 15 bis 22 cm, grau-braun; liegen flach, die Begehbarkeit bleibt (Efeu nicht: Prop_Vine sind Blattkarten mit
    # Alphatextur, unsere Materialien zeichnen sie als volle Flaechen)
    kies = lambda p, nn: sc(mixc(lin(0x8E877A), lin(0x6E6656), vn(p.x / 9, p.y / 9, 521)), (0.85 + 0.25 * vn(p.x / 5, p.y / 5, 522)) * (0.8 + 0.3 * max(0.0, nn.z)))
    n_kies = 0
    for c, r in nb:
        if ch(c, r) != '=' or h1(c, r, 520) > 0.34: continue
        for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if ch(c + i, r + j) != '.': continue
            for k in range(1 + int(h1(c * 4 + i + 2, r * 4 + j + 2, 523) * 3)):
                u = rnd.uniform(-44, 44); d = TS / 2 - rnd.uniform(4, 14)
                q = tile_c(c, r) + Vector((i * d + j * u, -j * d + i * u, -1))   # Zeile +1 = Blender -y
                fremd_teil('Pebble_Round_%d' % rnd.randint(1, 5),       # Helfer 03:5x: die eckigen wirkten wie Platten
                           Matrix.Translation(q) @ Matrix.Rotation(rnd.uniform(0, 6.283), 4, 'Z') @ Matrix.Scale(rnd.uniform(0.32, 0.45), 4), farbe=kies)
                n_kies += 1
    print('KIESEL %d' % n_kies)
# Sonderlaternen (MapTownIso.BRIDGE_LANTERN, KAEL_LANTERN; Licht wie MapLight.kt:104-105)
if KARTE == 'village':
    # Runde 11 (Urteil Chef 12:11: Laternenpfahl am Steg reichte bis ins Wasser): Pfahl steht auf dem Steg
    gruppe('laterne', 18, 27, lamp, 18, 27, Vector((tx(18) + TS / 2 + 54, ty(27) - 0.5 * TS, 0)), eiche=True, reich=2.4, kraft=0.8, fuss=10)   # auf dem Gelaenderpfosten des Stegs (Helfer: 19/27 ist Wasser)
    gruppe('laterne', 24, 6, kael_lantern, 24, 6)
def zaun_pos(c, r):
    """612 wie MapTownIso.fenceSpot: Pfosten des Zauns (c, r) in cm; am Beet 0,1 Kachel vor der Kante zum Beet, sonst mittig"""
    f = lambda x, y: ch(x, y) == 'x'; bed = lambda x, y: ch(x, y) == 'v'
    x0 = c
    while f(x0 - 1, r): x0 -= 1
    x1 = c
    while f(x1 + 1, r): x1 += 1
    y0 = r
    while f(c, y0 - 1): y0 -= 1
    y1 = r
    while f(c, y1 + 1): y1 += 1
    j = -0.1 if any(bed(x, r + 1) for x in range(x0, x1 + 1)) else -0.9 if any(bed(x, r - 1) for x in range(x0, x1 + 1)) else -0.5
    i = -0.1 if any(bed(c + 1, y) for y in range(y0, y1 + 1)) else -0.9 if any(bed(c - 1, y) for y in range(y0, y1 + 1)) else -0.5
    return Vector((tx(c) + (1 + i) * TS, ty(r) - (1 + j) * TS, 0))
for r in range(R0, R1 + 1):
    for c in range(C0, C1 + 1):
        t = ch(c, r); p = tile_c(c, r)
        if t == 'x':
            # 612 (Chef 07.11., t268 und 12.11., 08:28: Beet geht nicht bis zum Zaun, oben und rechts ein Grasstreifen): der Zaun stand
            # in der Kachelmitte, das Beet endete an der Kachelkante, dazwischen 58 cm Gras. Wie alt (MapTownIso.fenceSpot, 93): ein
            # Gartenzaun steht an der Kante zum Beet, jeder gerade Lauf ruecken als Ganzes, damit die Ecken sich treffen
            q = zaun_pos(c, r)
            with use('holz'):
                box(DORF, (q.x - 6, q.y - 6, 0), (q.x + 6, q.y + 6, 105), W1)
                for zz in (36, 78):
                    if ch(c + 1, r) == 'x': box(DORF, (q.x, q.y - 3, zz - 4), (zaun_pos(c + 1, r).x, q.y + 3, zz + 4), W1)
                    if ch(c, r + 1) == 'x': box(DORF, (q.x - 3, zaun_pos(c, r + 1).y, zz - 4), (q.x + 3, q.y, zz + 4), W1)
        elif t == 'z':
            # 348.6 (Befund 7): wie MapTownIso.barrier: Eichenbalken in Hufthoehe ueber zwei Kacheln, im Westen auf dem Drehpfosten
            # mit Eisenkappe und Bolzen, im Osten in der Gabel; Eisenbaender an den Enden (Masse in Kachel -1..0, Hoehe in U)
            def B(i0, j0, i1, j1, z0, z1, col, m):
                with use(m): box(DORF, (tx(c) + (i0 + 1) * TS, ty(r) - (j1 + 1) * TS, z0 * U), (tx(c) + (i1 + 1) * TS, ty(r) - (j0 + 1) * TS, z1 * U), col)
            iron = lin(0x262422); oak = ratio(0x6A5238, 0x5A4430); post = ratio(0x463424, 0x5A4430)
            # 530 (Chef 03.11., 23:40 „Schlagbaum öffnet sich nicht visuell“): der Balken als eigene Netze „Schlagbaum_zu_<c>_<r>“ und
            # „Schlagbaum_auf_<c>_<r>“, gebiet.gd zeigt je nach barrier_open eines; offen steht er wie alt aufrecht am Drehpfosten
            # (MapTownIso.barrier open: 40–200 U, Eisenband 58–64), in der Gabel liegt dann nichts
            if ch(c - 1, r) != 'z':
                B(-0.86, -0.6, -0.74, -0.48, 0, 84, post, 'holz'); B(-0.87, -0.61, -0.73, -0.47, 84, 86, iron, 'weiss')
                def zu(): B(-0.73, -0.55, 0.0, -0.45, 54, 66, oak, 'holz'); B(-0.74, -0.57, -0.64, -0.43, 53.3, 66.7, iron, 'weiss')
                def auf(): B(-0.73, -0.55, -0.65, -0.45, 40, 200, oak, 'holz'); B(-0.74, -0.57, -0.64, -0.43, 58, 64, iron, 'weiss')
                eigenes('Schlagbaum_auf_%d_%d' % (c, r), auf)
            else:
                B(-0.35, -0.62, -0.25, -0.56, 0, 70, post, 'holz'); B(-0.35, -0.58, -0.25, -0.42, 0, 54, post, 'holz')
                B(-0.35, -0.44, -0.25, -0.38, 0, 70, post, 'holz')
                def zu(): B(-1.0, -0.55, -0.16, -0.45, 54, 66, oak, 'holz'); B(-0.26, -0.56, -0.2, -0.44, 53.3, 66.7, iron, 'weiss')
            eigenes('Schlagbaum_zu_%d_%d' % (c, r), zu)
        elif t == 'h':
            # 1218 (Chef 13.11., 20:07: „die Brücke … geht eigentlich gar nicht richtig bis zum Weg … die Brücke schwebt. Über dem
            # Wasser“): das Ufer reicht in die Wegkachel, der Steg endete genau an der Kachelkante über dem Wasser; jetzt liegt er an jedem
            # Ende, an dem kein Steg weitergeht, ein Stück auf dem Weg auf (STEG_AUF cm; der Steg liegt mit -6 bis 4 cm ohnehin auf Bodenhoehe)
            STEG_AUF = 34
            nord = STEG_AUF if ch(c, r - 1) not in 'h' else 1
            sued = STEG_AUF if ch(c, r + 1) not in 'h' else 1
            with use('bretter'):
                box(DORF, (p.x - TS / 2 - 1, p.y - TS / 2 - sued, -6), (p.x + TS / 2 + 1, p.y + TS / 2 + nord, 4), W1)
            for y_, n_ in ((p.y + TS / 2 + nord, nord), (p.y - TS / 2 - sued, sued)):          # 1564: freie Enden fuer pruef_wasser.py
                if n_ > 1: PRUEF_WASSER['enden'] += [('steg', p.x + dx, y_) for dx in (-TS / 2, 0.0, TS / 2)]

            with use('holz'):
                for s in (-1, 1):
                    if ch(c + s, r) != 'h':
                        box(DORF, (p.x + s * 54 - 4, p.y - TS / 2, 4), (p.x + s * 54 + 4, p.y + TS / 2, 10), W1)
                        for zz in (42, 80): box(DORF, (p.x + s * 54 - 3, p.y - TS / 2, zz), (p.x + s * 54 + 3, p.y + TS / 2, zz + 6), W1)
                        box(DORF, (p.x + s * 54 - 5, p.y - 5, 4), (p.x + s * 54 + 5, p.y + 5, 90), W1)
        elif t == 'v':
            # 612: Erde ueber die ganze Kachel (vorher 14 cm Gras an der Nordkante), drei Daemme gleich verteilt, die Furchen gehen
            # ohne Kante in die Nachbarkachel ueber (wie alt MapWoodIso.vegBed: „no edge between its tiles“)
            with use('erde'):
                box(DORF, (p.x - TS / 2, p.y - TS / 2, 0), (p.x + TS / 2, p.y + TS / 2, 3), (0.55, 0.5, 0.46))
                for k in range(3):
                    y0 = p.y - TS / 2 + (k + 0.5) * TS / 3 - 13
                    box(DORF, (p.x - TS / 2, y0, 0), (p.x + TS / 2, y0 + 26, 10), (0.7, 0.65, 0.6))
            # Runde 11 (Helfer: Reihe gleicher hellgruener Kugeln vor dem Kornfeld, wie kopiert): je Reihe eine Frucht (Kohl blaugruen,
            # Salat hell, Ruebenkraut dunkel), Pflanzen ungleich gross und versetzt, Luecken; Material wie die Buesche (Tusche nach Licht)
            FRUCHT = [((0.42, 0.62, 0.55), 13, 0.75), ((0.7, 1.05, 0.5), 10, 0.6), ((0.42, 0.6, 0.3), 8, 1.1)]
            with use('laub_busch'):
                for k in range(3):
                    fc, rr, sq = FRUCHT[int(h1(c, r * 3 + k, 51) * 3)]
                    for j in range(4):
                        if h1(c * 4 + j, r * 3 + k, 52) < 0.15: continue
                        q = Vector((p.x - 42 + j * 28 + rnd.uniform(-7, 7), p.y - TS / 2 + (k + 0.5) * TS / 3 + rnd.uniform(-5, 5), 10 + rr * 0.6))
                        blob(DORF, q, rr * rnd.uniform(0.7, 1.25), sc(fc, rnd.uniform(0.85, 1.1)), sub=1, squash=sq, seed=k * 4 + j + c * 7 + r)
        elif t == 'c':
            LIGHTS.append(dict(art='korn', pos=[p.x, p.y, 0]))

# ---------------------------------------------------------------- 490 Flüsterwald begehbar wie alt (Story.kt:524; MapWoodIso, MapFlora)
# Bestand geprueft (LISTE-BESTAND.md): Felsen, Kiesel, Pilze, Pflanze aus dem Naturbausatz (Chef 27.10.: Felsen, Kiesel, Pilze, Farn ja;
# Baeume nein); Baeume wie im Dorf (spruce, oak_crown); liegender Stamm, Lagerfeuer, Kiste, Hoehlenmund selbst (fehlen im Bestand)
MASS = {}
def kit_mass(name):
    """Groesse (cm, x y z) und Fussmitte (cm) eines Teils des Naturbausatzes, wie fremd_teil es einsetzt"""
    if name in MASS: return MASS[name]
    import glob
    d = glob.glob(glob.escape(os.path.expanduser(os.environ.get('CC0', '~/cc0'))) + '/stylized-nature-megakit/glTF')[0]
    vor = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=d + '/' + name + '.gltf')
    neu = [o for o in bpy.data.objects if o not in vor]
    pts = [Matrix.Scale(100.0, 4) @ o.matrix_world @ v.co for o in neu if o.type == 'MESH' for v in o.data.vertices]
    for o in neu: bpy.data.objects.remove(o, do_unlink=True)
    lo = Vector([min(q[k] for q in pts) for k in range(3)]); hi = Vector([max(q[k] for q in pts) for k in range(3)])
    MASS[name] = (hi - lo, Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z)))
    return MASS[name]
def teil(name, at, breite, hoehe=None, dreh=0.0, kipp=(0.0, 0.0), farbe=None):
    """Teil des Naturbausatzes mit Fussmitte auf at, breiteste Seite breite cm, Hoehe hoehe cm (sonst im Verhaeltnis)"""
    g, m = kit_mass(name)
    s = breite / max(g.x, g.y, 1e-3); sz = (hoehe / max(g.z, 1e-3)) if hoehe else s
    M = (Matrix.Translation(at) @ Matrix.Rotation(kipp[0], 4, 'X') @ Matrix.Rotation(kipp[1], 4, 'Y') @ Matrix.Rotation(dreh, 4, 'Z')
         @ Matrix.Diagonal((s, s, sz, 1.0)) @ Matrix.Translation(-m))
    fremd_teil(name, M, farbe=farbe)
def wstein(moos=12.0, dunkel=1.0, risse=0.0):
    """Feldstein kuehl grau, unten Moos bis moos cm (wie dinge_mehr), dunkel < 1 russig; risse > 0: Kerben und Flecken (Hoehlenfels)
    505 Lauf 2 (Pruefer 16:01, Chef 16:04: „grüner Fleck über dem Eingang“): moos=0 hiess ss(0, 2, z), also Moos auf allem ueber 2 cm
    (Sturz ueber dem Hoehlenmund, Kiesel am Lagerfeuer); 0 heisst jetzt kein Moos"""
    def f(p, nn):
        m = ss(moos, 2, p.z) * (0.55 + 0.45 * vn(p.x / 25, p.y / 25, 92)) if moos > 2 else 0.0
        k = (0.85 + 0.3 * vn(p.x / 18 + p.z / 18, p.y / 18, 93)) * (0.85 + 0.3 * max(0.0, nn.z)) * dunkel
        if risse > 0:   # „glattes Grau“: Kerben dunkel, Flaechen fleckig, wie der Fels im alten Spiel (MapWoodIso CAVE_WALL)
            k *= 1.0 - risse * (0.45 * ss(0.62, 0.78, vn(p.x / 7 + p.z / 11, p.y / 7 - p.z / 9, 94)) + 0.2 * vn(p.x / 40, p.z / 40, 95))
        return sc(mixc(lin(0x84848A), lin(0x6E7A3C), m), k)
    return f
def stab(P, a, b, r, n, col, r2=None):
    """Zylinder von a nach b (Ast, Stamm), Rinde laengs"""
    r2 = r if r2 is None else r2; ax = (b - a); L = ax.length; ax.normalize()
    u = ax.cross(Vector((0, 0, 1)) if abs(ax.z) < 0.9 else Vector((1, 0, 0))).normalized(); v = ax.cross(u)
    m = CUR[0]; sca = SCALE.get(m, 100.0); circ = 2 * math.pi * r
    for k in range(n):
        a0 = 2 * math.pi * k / n; a1 = 2 * math.pi * (k + 1) / n
        d0 = u * math.cos(a0) + v * math.sin(a0); d1 = u * math.cos(a1) + v * math.sin(a1)
        u0, u1 = circ * k / n / sca, circ * (k + 1) / n / sca
        uvs = [(0, u0), (0, u1), (L / sca, u1), (L / sca, u0)] if m in GRAIN else [(u0, 0), (u1, 0), (u1, L / sca), (u0, L / sca)]
        add_face(P, [a + d0 * r, a + d1 * r, b + d1 * r2, b + d0 * r2], col, uvs)
    return u, v
def stamm_liegend(c, r):
    """umgestuerzter Stamm wie MapWoodIso LOG ueber die zusammenhaengenden Kacheln, Schnittflaechen hell, Moos und Baumpilz"""
    n = 1
    while ch(c + n, r) == 'O': n += 1
    mid = (tile_c(c, r) + tile_c(c + n - 1, r)) / 2
    half = (n * TS) / 2 - 12; rad = 24 + 5 * h1(c, r, 601)
    a_ = math.radians(-9 + 18 * h1(c, r, 602))
    d = Vector((math.cos(a_), math.sin(a_), 0))
    a = trocken(mid - d * half) + Vector((0, 0, rad * 0.8)); b = trocken(mid + d * half) + Vector((0, 0, rad * 0.75))
    rinde = lambda q, nn: sc(W1, 0.6 + 0.35 * max(0.0, nn.z))
    with use('rinde'): u, v = stab(DORF, a, b, rad, 10, rinde, r2=rad * 0.92)
    with use('weiss'):
        for e, rr, sg in ((a, rad, -1), (b, rad * 0.92, 1)):
            pts = [e + (u * math.cos(2 * math.pi * k / 10) + v * math.sin(2 * math.pi * k / 10)) * rr for k in range(10)]
            add_face(DORF, pts if sg > 0 else pts[::-1], lambda q, nn, e=e: sc(lin(0xA88456), 0.7 + 0.3 * abs(math.sin((q - e).length * 0.6))))
    with use('laub_busch'):                                        # Moos obenauf, ungleich
        for k in range(2 + int(h1(c, r, 603) * 2)):
            t = 0.15 + 0.7 * h1(c, r, 604 + k)
            q = a + (b - a) * t + Vector((0, 0, rad * 0.75))
            blob(DORF, q, rad * (0.45 + 0.25 * h1(c, r, 610 + k)), lambda vv, nn: mixc((0.12, 0.2, 0.06), (0.36, 0.48, 0.16), max(0.0, nn.z)), sub=1, squash=0.35, seed=c * 7 + r + k, smooth=True)
    sg = 1 if h1(c, r, 620) < 0.5 else -1                           # Baumpilz an der Seite zur Kamera
    q = a + (b - a) * (0.3 + 0.4 * h1(c, r, 621)) + Vector((ZUR_KAMERA[0], -ZUR_KAMERA[1], 0)) * rad * 0.95
    teil('Mushroom_Laetiporus', q - Vector((0, 0, 8)), 26, dreh=math.atan2(-ZUR_KAMERA[1], ZUR_KAMERA[0]) + sg * 0.3)
def fels(c, r):
    """Fels wie MapWoodIso ROCK: Felsbrocken, der die Kachel sperrt"""
    p = trocken(tile_c(c, r) + Vector(((h1(c, r, 631) - 0.5) * 20, (h1(c, r, 632) - 0.5) * 20, 0)))
    teil('Rock_Medium_%d' % (1 + int(h1(c, r, 633) * 3)), p - Vector((0, 0, 6)), 100 + 25 * h1(c, r, 634), 70 + 30 * h1(c, r, 635),
         dreh=h1(c, r, 636) * 6.283, farbe=wstein(18))
def menhir(c, r):
    """Hinkelstein wie MapWoodIso MENHIR: aufrecht, leicht schief, unten bemoost"""
    p = trocken(tile_c(c, r))
    teil('Rock_Medium_%d' % (1 + int(h1(c, r, 641) * 3)), p - Vector((0, 0, 8)), 62 + 12 * h1(c, r, 642), 175 + 35 * h1(c, r, 643),
         dreh=h1(c, r, 644) * 6.283, kipp=(math.radians(-5 + 10 * h1(c, r, 645)), math.radians(-5 + 10 * h1(c, r, 646))), farbe=wstein(32))
def lagerfeuer(c, r):
    """Garricks Feuer wie MapWoodIso CAMPFIRE: Steinkranz, Asche, Scheite als Zelt, Glut; Licht und Flammen in gebiet.gd ('feuer')"""
    p = tile_c(c, r)
    with use('weiss'): blob(DORF, p + Vector((0, 0, 1)), 34, lambda q, nn: sc(lin(0x3A3632), 0.8 + 0.3 * vn(q.x / 9, q.y / 9, 651)), sub=2, squash=0.08, seed=c + r)
    for k in range(9):
        a = 2 * math.pi * k / 9 + 0.3 * h1(c, k, 652)
        teil('Pebble_Round_%d' % (1 + int(h1(c * 9 + k, r, 653) * 5)), p + Vector((math.cos(a) * 40, math.sin(a) * 40, -3)),
             22 + 6 * h1(c, k, 654), 15 + 5 * h1(c, k, 655), dreh=h1(c, k, 656) * 6.283, farbe=wstein(0, 0.75))
    verkohlt = lambda q, nn: mixc(lin(0x1A1410), lin(0x5A4430), ss(4, 30, q.z))
    with use('holz'):
        for k in range(4):
            a = 2 * math.pi * (k + 0.2 * h1(r, k, 657)) / 4
            stab(DORF, p + Vector((math.cos(a) * 30, math.sin(a) * 30, 2)), p + Vector((math.cos(a) * 3, math.sin(a) * 3, 36)), 4.5, 6, verkohlt, r2=3.0)
    with use('glut'):
        for k in range(6):
            q = p + Vector(((h1(c, k, 658) - 0.5) * 30, (h1(r, k, 659) - 0.5) * 30, 3))
            blob(DORF, q, 5 + 3 * h1(c, r + k, 660), lin(0xE06A2A if k % 2 else 0xB83A1A), sub=1, squash=0.6, seed=k)
    LIGHTS.append(dict(art='feuer', pos=[p.x, p.y, 32]))
    # 4.3 Nachtstücke (Chef 09.12., 22:11: „ein bisschen drumherum … um gewisse Szenen aufzupeppen“): Dreibein mit Kessel über dem
    # Feuer (Fantasy Props MegaKit [Source] CampfireTripod, Holz und Eisen in unseren Stoffen), Zahlen in markt.json „dreibein“
    db = MARKT.get('dreibein')
    if db:
        M = (Matrix.Translation(p) @ Matrix.Rotation(math.radians(db['dreh'] + 40 * h1(c, r, 661)), 4, 'Z') @ Matrix.Scale(db['mass'], 4)
             @ Matrix.Translation(Vector(db['kessel'])))   # Kessel über die Feuermitte (das Teil steht nicht mittig um ihn)
        setze_teil(db['teil'], M, db['ton']['entsaettigen'], db['ton']['hell'], W1, grenze=db['grenze'])
def kiste(c, r):
    """Truhe wie MapWoodIso CHEST: Bretter, Eisenbaender, Schloss; steht schraeg in der Kachel.
    K1-123: Kasten innen hohl und dunkel; Deckel als eigenes Netz Truhe_Deckel_<c>_<r> mit Ursprung am hinteren Scharnier."""
    p = trocken(tile_c(c, r)); a = math.radians(-14 + 28 * h1(c, r, 671))
    M = Matrix.Translation(p) @ Matrix.Rotation(a, 4, 'Z')
    eisen = lin(0x2A2622)
    holz_k = (0.95, 0.85, 0.72)
    holz_d = (1.0, 0.9, 0.76)
    innen = (0.36, 0.31, 0.26)
    with use('bretter'):
        # Kasten: hohler Koerper (4 cm Wand-/Bodenstaerke) mit dunkler Innenauskleidung
        box(DORF, (-36, -23, 0), (36, 23, 4), holz_k, M=M)
        box(DORF, (-36, -23, 4), (36, -19, 30), holz_k, M=M)
        box(DORF, (-36, 19, 4), (36, 23, 30), holz_k, M=M)
        box(DORF, (-36, -19, 4), (-32, 19, 30), holz_k, M=M)
        box(DORF, (32, -19, 4), (36, 19, 30), holz_k, M=M)
        box(DORF, (-32, -19, 4), (32, 19, 4.8), innen, M=M)
        box(DORF, (-32, -19, 4.8), (32, -18.2, 29.6), innen, M=M)
        box(DORF, (-32, 18.2, 4.8), (32, 19, 29.6), innen, M=M)
        box(DORF, (-32, -18.2, 4.8), (-31.2, 18.2, 29.6), innen, M=M)
        box(DORF, (31.2, -18.2, 4.8), (32, 18.2, 29.6), innen, M=M)
    with use('weiss'):
        for x in (-25, 21):
            box(DORF, (x, -24.5, -0.5), (x + 4, -22.6, 30.0), eisen, M=M)
            box(DORF, (x, 22.6, -0.5), (x + 4, 24.5, 30.0), eisen, M=M)
            box(DORF, (x, -22.6, -0.5), (x + 4, 22.6, 0.5), eisen, M=M)
            box(DORF, (x, 23.0, 28.8), (x + 4, 24.6, 30.2), eisen, M=M)   # Scharnier hinten
        box(DORF, (-5, -25.5, 22), (5, -24, 30.0), lin(0x6A5A3A), M=M)
    scharnier = Vector((0, 24, 30))
    ML = Matrix.Translation(-scharnier)
    def deckel():
        with use('bretter'):
            box(DORF, (-37, -24, 36), (37, 24, 43), holz_d, M=ML)
            box(DORF, (-37, -24, 30), (37, -20, 36), holz_d, M=ML)
            box(DORF, (-37, 20, 30), (37, 24, 36), holz_d, M=ML)
            box(DORF, (-37, -20, 30), (-33, 20, 36), holz_d, M=ML)
            box(DORF, (33, -20, 30), (37, 20, 36), holz_d, M=ML)
            box(DORF, (-33, -20, 35.2), (33, 20, 36.0), innen, M=ML)
            box(DORF, (-33, -20, 30.4), (33, -19.2, 35.2), innen, M=ML)
            box(DORF, (-33, 19.2, 30.4), (33, 20, 35.2), innen, M=ML)
            box(DORF, (-33, -19.2, 30.4), (-32.2, 19.2, 35.2), innen, M=ML)
            box(DORF, (32.2, -19.2, 30.4), (33, 19.2, 35.2), innen, M=ML)
        with use('weiss'):
            for x in (-25, 21):
                box(DORF, (x, -24.5, 30.0), (x + 4, -23.4, 43.8), eisen, M=ML)
                box(DORF, (x, 23.4, 30.0), (x + 4, 24.5, 43.8), eisen, M=ML)
                box(DORF, (x, -23.4, 42.5), (x + 4, 23.4, 43.8), eisen, M=ML)
            box(DORF, (-5, -25.5, 30.0), (5, -24, 34), lin(0x6A5A3A), M=ML)
    eigenes('Truhe_Deckel_%d_%d' % (c, r), deckel, origin=M @ scharnier, rot_z=a)
def hoehlenfels(c, r):
    """Felswand um den Hoehlenmund (CAVE_WALL): hohe Brocken, dahinter weiter Fels
    505 Lauf 2 (Pruefer 16:01: „Höhlenmund nur ein schmaler Schlitz“): neben dem Mund ruecken die vorderen Brocken vom Mund weg und
    werden schmaler (vorher reichten sie bis 4 cm an seine Mitte); alle sitzen 30 cm im Boden (Chef 16:04: „an der Front schwebt“)"""
    p = tile_c(c, r)
    weg = 1 if ch(c - 1, r) == 'E' else (-1 if ch(c + 1, r) == 'E' else 0)
    for k, (dy, b_, h_) in enumerate(((-15, 170, 230), (55, 230, 330), (140, 260, 300))):
        dx = (h1(c, r + k, 681) - 0.5) * 40
        b = b_ + 30 * h1(c, k, 683)
        if weg and k < 2: dx = weg * 40; b = min(b, 150)
        q = p + Vector((dx, dy, -30))
        teil('Rock_Medium_%d' % (1 + int(h1(c, r + k, 682) * 3)), q, b, h_ + 60 * h1(c, k, 684) + 20,
             dreh=h1(c, k, 685) * 6.283, farbe=wstein(30, 0.85, 0.6))
        if k == 0 and r == R0: fuss(q + Vector((0, -b * 0.3, 30)), b * 0.55)   # nur vorn auf der Karte sichtbar
GRAS = {}
def kit_erster(*namen):
    """erster vorhandener Teil des Naturbausatzes (Namen ohne .gltf), sonst None"""
    import glob
    for n in namen:
        if n not in GRAS:
            d = glob.glob(glob.escape(os.path.expanduser(os.environ.get('CC0', '~/cc0'))) + '/stylized-nature-megakit/glTF')
            GRAS[n] = bool(d) and os.path.exists(d[0] + '/' + n + '.gltf')
        if GRAS[n]: return n
    return None
def fuss(q, br):
    """505 Lauf 2 (Chef 16:04: „dass die Höhle auch zum Teil an der Front schwebt und nicht auf dem Boden aufliegt“): Fuss eines
    Felsens im Boden: Kontaktschatten in der Bodenmaske, Geroell davor, Gras und Farn am Fuss"""
    SACKSCHATTEN.append((kx(q), br / TS * 1.1))
    for k in range(3 + int(br / 40)):
        a = (k + 0.5) / (3 + int(br / 40)) - 0.5
        g = q + Vector((a * br * 1.6 + (h1(int(q.x), k, 701) - 0.5) * 20, -18 - 22 * h1(int(q.y), k, 702), -3))
        teil('Pebble_Round_%d' % (1 + int(h1(int(q.x), k, 703) * 5)), g, 14 + 16 * h1(k, int(q.x), 704), 9 + 8 * h1(k, int(q.y), 705),
             dreh=h1(k, int(q.x), 706) * 6.283, farbe=wstein(0, 0.8, 0.4))
    gras = kit_erster('Grass_Common_Short', 'Grass_Wispy_Short', 'Grass_Common_Tall')
    farn = kit_erster('Fern_1', 'Fern')
    for k in range(4):
        n = farn if (k == 1 and farn) else gras
        if not n: continue
        a = (k + 0.25 + 0.5 * h1(int(q.x), k, 711)) / 4 - 0.5
        g = q + Vector((a * br * 1.9, -8 - 16 * h1(int(q.y), k, 712), -2))
        teil(n, g, 40 + 25 * h1(k, int(q.x), 713), 26 + 18 * h1(k, int(q.y), 714), dreh=h1(k, int(q.y), 715) * 6.283,
             farbe=lambda v, nn: sc(mixc(lin(0x3E5A24), lin(0x8AA848), ss(0, 30, v.z)), 0.8 + 0.3 * max(0.0, nn.z)))
def hoehlenmund(c, r):
    """Eingang der Blutzahnhoehle (CAVE_ENTRANCE): Bogen in der Felswand, Sturz aus Fels darueber
    505 Lauf 2 (Chef 16:04, Pruefer 16:01: Schlitz, glatter grauer Fels mit gruenem Fleck, schwebt vorn): der Mund 1,4 m breit und
    1,9 m hoch, dahinter ein Gang 1 m tief (Laibung und Boden laufen ins Schwarz), der Sturz ragt vor (Unterseite im Schatten, dort
    zieht die Tusche), die Wangen sitzen im Boden, davor Geroell, Gras, Kontaktschatten"""
    p = tile_c(c, r); y = p.y + 10
    hw, spring, rise, tief = 70, 125, 62, 100
    aussen = arch_pts(p.x, hw, 0, spring, rise, 14); innen_ = arch_pts(p.x, hw * 0.72, 0, spring * 0.86, rise * 0.8, 14)
    po = [aussen[1]] + aussen[2:] + [aussen[0]]; pi = [innen_[1]] + innen_[2:] + [innen_[0]]
    def V(q, yy): return Vector((q[0], yy, q[1]))
    dunkel = lambda q, nn: sc(mixc(lin(0x3A342E), lin(0x060507), ss(0, tief * 0.8, q.y - y)), 0.9 + 0.2 * vn(q.x / 9, q.z / 9, 721))
    with use('weiss'):
        for k in range(len(po) - 1):                                      # Laibung: vom Mund nach hinten ins Dunkel
            ctr = Vector(((po[k][0] + po[k + 1][0]) / 2 - p.x, 0, (po[k][1] + po[k + 1][1]) / 2 - spring * 0.5))
            add_face(DORF, facing([V(po[k], y), V(po[k + 1], y), V(pi[k + 1], y + tief), V(pi[k], y + tief)], -ctr), dunkel)
        front_face(DORF, innen_, y + tief, lin(0x050406))                 # hinten schwarz
        add_face(DORF, facing([Vector((p.x - hw, y - 25, 1.5)), Vector((p.x + hw, y - 25, 1.5)), Vector((p.x + hw * 0.72, y + tief, 1.5)),
                               Vector((p.x - hw * 0.72, y + tief, 1.5))], Vector((0, 0, 1))),
                 lambda q, nn: sc(mixc(lin(0x4A3E30), lin(0x070608), ss(-10, tief * 0.9, q.y - y)), 0.9 + 0.2 * vn(q.x / 7, q.y / 7, 722)))
    # Sturz: ragt 25 cm vor den Mund, Unterseite ueber dem Bogen
    teil('Rock_Medium_2', p + Vector((0, -15, spring + rise - 35)), 250, 125, dreh=0.4, farbe=wstein(0, 0.8, 0.8))
    for s in (-1, 1):                                                     # Wangen neben dem Mund, 30 cm im Boden
        q = p + Vector((s * (hw + 55), 15, -30))
        teil('Rock_Medium_%d' % (2 + s), q, 115, 270, dreh=1.0 + s, farbe=wstein(25, 0.85, 0.7))
        fuss(q + Vector((0, -40, 30)), 70)
    fuss(p + Vector((0, -35, 0)), 60)                                   # Geroell und Gras vor der Schwelle
    for dx in (-2, -1, 1, 2):                                             # Fels auch ueber dem Kartenrand weiter
        hoehlenfels(c + dx, r - 1)
def kraut_vorlage():
    """Heilkraut (Game.herbAt: hellgruene Pflanze auf Blumenwiesen, taeglich anders, verschwindet beim Pfluecken), am Ursprung"""
    teil('Plant_7', Vector((0, 0, 0)), 38, 30, farbe=lambda q, nn: sc(mixc(lin(0x5E9A3A), lin(0xB6E27A), ss(0, 28, q.z)), 0.8 + 0.3 * max(0.0, nn.z)))
if KARTE != 'village':
    for r in range(R0, R1 + 1):
        for c in range(C0, C1 + 1):
            t = ch(c, r)
            if t == 'O' and ch(c - 1, r) != 'O': stamm_liegend(c, r)
            elif t == 'r': fels(c, r)
            elif t == 'I': menhir(c, r)
            elif t == 'F': lagerfeuer(c, r)
            elif t == 'C': kiste(c, r)
            elif t == 'X': hoehlenfels(c, r)
            elif t == 'E': hoehlenmund(c, r)
    eigenes('Kraut_Vorlage', kraut_vorlage)
# 348.6 Lauf 4: Dinge zuletzt, damit der Sichttest der Felsen alles davor kennt
if os.environ.get('DINGE', '1') != '0' and KARTE in ('village', 'forest', 'deep_forest'): dinge_mehr()
# Fussschatten der Saecke weich in den Schattenkanal der Bodenmaske (16 Punkte je Kachel, im Shader bis 42 % dunkler), zur Mitte dunkel
if SACKSCHATTEN:
    for (sx, sy), br in SACKSCHATTEN:
        sg = 0.28 * br
        mask[..., 2] = np.maximum(mask[..., 2], 1.0 * np.exp(-0.5 * ((X - sx) ** 2 + (Y - sy) ** 2) / sg ** 2))
    Image.fromarray((np.clip(mask, 0, 1) * 255).astype(np.uint8)).save(MASKE)
# ---------------------------------------------------------------- 505c Randwald aussen: einfache Baeume ohne Wind (gebiet.gd: Netze
# „Randwald_…“ ohne sway), Tiefe 7 bis RAND_WEIT ringsum, je Seite ein Netz (Godot laesst nicht Sichtbares weg); hinter offenem Feld
# des Dorfs (Ring dort ohne Baum) erst ab 8; nie auf dem Weg, der weiterlaeuft, nie im Bach
def rand_fichte(P, p, R, seed, stufen):
    with use('rinde'): cylinder(P, p, R * 0.12, R * 2.2, 5, (0.55, 0.55, 0.55), cap=False, r2=R * 0.04)
    with use('laub_nadel'):
        for k in range(stufen):
            f = k / (stufen - 1.0)
            z0 = R * (0.42 + f * 2.38) * (1 + 0.1 * (h1(seed, k, 41) - 0.5))
            half = R * (1.0 - f * 0.62) * (0.92 + 0.16 * h1(seed, k, 42))
            hh = R * (1.25 - f * 0.35) * (0.85 + 0.3 * h1(seed, k, 46))
            n = 6; a0 = h1(seed, k, 43) * 6.3
            top = p + Vector((0, 0, z0 + hh)); ring = []
            for j in range(2 * n):
                a = a0 + math.pi * j / n; tip = j % 2 == 0
                rr = half * (1.0 if tip else 0.72); dz = -R * 0.34 * (0.5 + h1(seed, k * 31 + j, 45)) if tip else R * 0.1
                ring.append(p + Vector((math.cos(a) * rr, math.sin(a) * rr, z0 + dz)))
            for j in range(2 * n):
                add_face(P, [ring[j], ring[(j + 1) % (2 * n)], top], pine_col)
def rand_eiche(P, p, g, seed):
    with use('rinde'): cylinder(P, p, 16 * g, 230 * g, 5, (0.6, 0.6, 0.6), cap=False, r2=10 * g)
    light = sc(LEAF_OL if h1(seed, 1, 4) < 0.25 else LEAF_L, 0.9); dark = sc(light, 0.28); cen = p + Vector((0, 0, 240 * g)); r = 110 * g
    def col(v, n, cz=cen.z):
        return mixc(dark, light, max(0.0, n.x * 0.55 - n.y * 0.2 + n.z * 0.7) * 0.75 + 0.25 * ss(cz - r, cz + r, v.z))
    with use('laub'):
        blob(P, cen, r * 0.85, col, sub=1, squash=0.78, seed=seed, smooth=True)
        for k in range(3):
            a = 2 * math.pi * (k + 0.4 * h1(seed, k, 51)) / 3
            blob(P, cen + Vector((math.cos(a), math.sin(a), 0.15)) * r * 0.6, r * 0.45, col, sub=1, squash=0.9, seed=seed + k, smooth=True)
def randwald_aussen(seite):
    n = 0
    for y in range(R0 - RAND_WEIT, R1 + RAND_WEIT + 1):
        for x in range(C0 - RAND_WEIT, C1 + RAND_WEIT + 1):
            d = rand_tiefe(x, y)
            if d < 7 or d > RAND_WEIT: continue
            # Seite: die Tiefe zaehlt nach dem naechsten Rand (Ecken zur Seite mit der groesseren Tiefe)
            sx = C0 - x if x < C0 else (x - C1 if x > C1 else 0); sy = R0 - y if y < R0 else (y - R1 if y > R1 else 0)
            hier = ('W' if x < C0 else 'O') if sx >= sy else ('N' if y < R0 else 'S')
            if hier != seite: continue
            if im_gang(x, y) or any(chk(x + i, y + j) in WATER for i in (-1, 0, 1) for j in (-1, 0, 1)): continue
            if KARTE == 'village' and d < 8:
                cx_, cy_ = min(max(x, C0 - 6), C1 + 6), min(max(y, R0 - 6), R1 + 6)
                if not RING_ART.get((cx_, cy_), '').startswith('baum'): continue
            p = tile_c(x, y) + Vector(((h1(x, y, 601) - 0.5) * 0.7 * TS, (h1(x, y, 602) - 0.5) * 0.7 * TS, 0))
            g = (0.85, 1.0, 1.15)[int(h1(x, y, 603) * 3)]
            if d >= 10 or h1(x, y, 604) < 0.45: rand_fichte(DORF, p, 82 * g, x * 41 + y * 7 + 505, 3 if d < 10 else 2)
            else: rand_eiche(DORF, p, g, x * 7 + y * 3 + 505)
            RING_BAUM.add((x, y)); n += 1
    print('RANDWALD', seite, n, 'Baeume')
if KARTE in ('village', 'forest', 'deep_forest'):
    for seite_ in 'NSWO': eigenes('Randwald_' + seite_, randwald_aussen, seite_)
    # ueber dem Hoehlenmund steigt der Fels an (Huegel, 505c (4)): zwei weitere Reihen Fels ueber dem Rand, dahinter Wald (Tiefe 4 bis 6)
    mund = [c for c in range(C0, C1 + 1) if ch(c, R0) == 'E']
    for c_ in mund:
        for dr in (2, 3):
            for dx in range(-3 + dr, 4 - dr):
                hoehlenfels(c_ + dx, R0 - dr)
        def huegelwald(c_=c_):
            for y in range(R0 - 6, R0 - 3):
                for x in range(c_ - 4, c_ + 5):
                    if (x, y) in RING_BAUM: continue
                    p = tile_c(x, y) + Vector(((h1(x, y, 611) - 0.5) * 0.6 * TS, (h1(x, y, 612) - 0.5) * 0.6 * TS, 0))
                    rand_fichte(DORF, p, 82 * (0.9 + 0.2 * h1(x, y, 613)), x * 41 + y * 7 + 611, 3); RING_BAUM.add((x, y))
        eigenes('Randwald_Huegel', huegelwald)

# 505c Bodenmaske ueber den Rand (gebiet.gd: <maske>-rand, boden.gdshader rand): innen wie die Karte, hinter dem Rand Waldboden mit
# Schatten unter den Baeumen, Baeche gerade weiter (Wasser wie vorher), Wege gebogen und vergehend (bahn)
if KARTE in ('village', 'forest', 'deep_forest'):
    EP = RAND_E * PX
    EMW, EMH = MW + 2 * EP, MH + 2 * EP
    ey_, ex_ = np.mgrid[0:EMH, 0:EMW].astype(np.float32)
    EX = (ex_ + 0.5) / PX - RAND_E; EY = (ey_ + 0.5) / PX - RAND_E            # Kacheln ab C0, R0
    ix_ = np.clip(ex_.astype(int) - EP, 0, MW - 1); iy_ = np.clip(ey_.astype(int) - EP, 0, MH - 1)
    rmask = mask[iy_, ix_].copy()
    innen_ = (EX >= 0) & (EX < NC) & (EY >= 0) & (EY < NR)
    def hnp(ix, iy, sd):
        n = (ix.astype(np.int64) * 374761393 + iy.astype(np.int64) * 668265263 + sd * 1442695041) & 0xFFFFFFFF
        n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
        return ((n ^ (n >> 16)) & 0xFFFFFF).astype(np.float32) / float(0xFFFFFF)
    def vnp(x, y, sd):
        ix, iy = np.floor(x), np.floor(y); u, v = x - ix, y - iy
        u = u * u * (3 - 2 * u); v = v * v * (3 - 2 * v)
        return (hnp(ix, iy, sd) * (1 - u) + hnp(ix + 1, iy, sd) * u) * (1 - v) + (hnp(ix, iy + 1, sd) * (1 - u) + hnp(ix + 1, iy + 1, sd) * u) * v
    tiefe_ = np.maximum.reduce([-EX, EX - NC, -EY, EY - NR])
    kahl = ss_np(0.62, 0.78, 0.6 * vnp(EX * 0.7, EY * 0.7, 610) + 0.4 * vnp(EX * 1.9, EY * 1.9, 611)) * 0.7
    ufer_ = ss_np(0.22, 0.4, rmask[..., 3])
    feld_ = field[iy_, ix_] * (1 - ss_np(0.0, 3.0, tiefe_)) if KARTE == 'village' else 0 * kahl   # Felder am Dorfrand laufen kurz weiter
    weg_ = np.zeros_like(kahl)
    for seite_, u0_, u1_ in AUSG:
        u_, d_ = rand_lage(seite_, EX, EY)
        mi_, hb_, st_ = bahn(seite_, u0_, u1_, d_)
        # 1022 (Chef 20:08: „franzigeren Rand. Haben wir ja sonst auch so gemacht“): zum langsamen Wackeln ein feines Ausfransen laengs
        # und quer (Rauschen 4,5 je Kachel), Uebergang breiter
        wob_ = (vnp(d_ * 1.3, u0_ * 3.0 + 0.5, 612) - 0.5) * 0.3 + (vnp(d_ * 4.5, u_ * 4.5, 613) - 0.5) * 0.28
        w_ = (1 - ss_np(hb_ - 0.1 + wob_, hb_ + 0.1 + wob_, np.abs(u_ - mi_))) * st_ * (d_ > -0.5)
        weg_ = np.maximum(weg_, w_)
    baum_ = np.zeros((NR + 2 * RAND_E, NC + 2 * RAND_E), np.float32)
    for (x, y) in RING_BAUM:
        if 0 <= x - C0 + RAND_E < NC + 2 * RAND_E and 0 <= y - R0 + RAND_E < NR + 2 * RAND_E: baum_[y - R0 + RAND_E, x - C0 + RAND_E] = 1
    for y in range(R0 - RAND_E, R1 + RAND_E + 1):                           # hinter dem Randwald (bis RAND_E) weiter Wald
        for x in range(C0 - RAND_E, C1 + RAND_E + 1):
            if rand_tiefe(x, y) > RAND_WEIT: baum_[y - R0 + RAND_E, x - C0 + RAND_E] = 1
    schatten_ = np.asarray(Image.fromarray((baum_ * 255).astype(np.uint8)).resize((EMW, EMH), Image.NEAREST).filter(ImageFilter.GaussianBlur(12))).astype(np.float32) / 255
    aussen_ = ~innen_
    rmask[..., 0] = np.where(aussen_, np.clip(np.maximum.reduce([kahl, ufer_, feld_, weg_]), 0, 1), rmask[..., 0])
    # 1022 (Chef 20:08: „so ein grüner Querstrich über den Weg“): innen läuft der Weg der Karte zur Randkante hin aus (die Maske kennt
    # draußen keinen Weg), draußen setzt die Bahn erst an; im letzten halben Streifen innen trägt darum auch die Bahn den Weg
    rmask[..., 0] = np.where(innen_ & (tiefe_ > -0.6), np.maximum(rmask[..., 0], weg_), rmask[..., 0])
    rmask[..., 1] = np.where(aussen_, 0.0, rmask[..., 1])
    rmask[..., 2] = np.where(aussen_, np.clip(np.maximum(schatten_ * 0.6 * (1 - weg_ * 0.6), ss_np(0.3, 0.5, rmask[..., 3]) * 0.95), 0, 1), rmask[..., 2])
    RANDMASKE = MASKE[:-len('-maske.png')] + '-rand.png'
    Image.fromarray((np.clip(rmask, 0, 1) * 255).astype(np.uint8)).save(RANDMASKE)
    print('RANDMASKE', RANDMASKE, EMW, EMH, 'Rand', RAND_E)

# ---------------------------------------------------------------- Netze bauen: je Teil ein Netz, je Textur ein Material
TEX = os.path.join(OUT, 'tex')
def material(name):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; bsdf = nt.nodes['Principled BSDF']; bsdf.inputs['Roughness'].default_value = 1.0
    path = os.path.join(TEX, {'laub_busch': 'laub'}.get(name, name) + '.png')
    if os.path.exists(path):
        im = bpy.data.images.load(path); tn = nt.nodes.new('ShaderNodeTexImage'); tn.image = im
        nt.links.new(tn.outputs['Color'], bsdf.inputs['Base Color'])
        if name in KIT_BILD and name.startswith('laub'):   # 831 Blattkarten: Deckkraft gerundet = glTF MASK (Schwelle 0,5)
            rd = nt.nodes.new('ShaderNodeMath'); rd.operation = 'ROUND'
            nt.links.new(tn.outputs['Alpha'], rd.inputs[0]); nt.links.new(rd.outputs[0], bsdf.inputs['Alpha'])
    return m
BAUM_NULL, BAUM_TEIL, BAUM_RASTER = 32.0, 128.0, 8.0   # wie toon.gdshader
def baum_uv(b):
    x, z = (BAUM_NULL + round(w * 0.01 * BAUM_RASTER) / BAUM_RASTER for w in (b[0], -b[1]))
    assert 0 < x < BAUM_TEIL and 0 < z < BAUM_TEIL, ('Baum ausserhalb der Kennung', b)
    return BAUM_TEIL * math.ceil(b[2] * 0.02) + x, 1.0 - z
def build(P, name, laut=True):
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v * 0.01) for v in P.V], [], P.F)   # Modellregel 1: Ausgabe in Metern
    names = sorted(set(P.M)); idx = {n: k for k, n in enumerate(names)}
    for n in names: me.materials.append(material(n))
    ca = me.color_attributes.new('albedo', 'FLOAT_COLOR', 'CORNER'); uv = me.uv_layers.new(name='UVMap')
    # 1720: Standort in Metern wie in Godot (x, z), je plus BAUM_NULL und auf 1 / BAUM_RASTER gerundet; u dazu BAUM_TEIL mal die Hoehe in
    # halben Metern; (0, 0) = kein Baum; glTF schreibt 1 - v. Zahlen klein: gebiet.gd lade_glb legt UV je Flaeche in 16 Bit ab (Stufe 0,06 m)
    fuss = me.uv_layers.new(name='Baum') if P.B else None
    if fuss:
        me.uv_layers.active_index = 0; aus = [0.0, 1.0] * len(me.loops)
        for k, poly in enumerate(me.polygons):
            b = P.B.get(k)
            if b:
                for li in poly.loop_indices: aus[2 * li:2 * li + 2] = baum_uv(b)
        fuss.data.foreach_set('uv', aus)
        uv = me.uv_layers['UVMap']
    for k, poly in enumerate(me.polygons):
        poly.material_index = idx[P.M[k]]; poly.use_smooth = k in P.S
        for j, li in enumerate(poly.loop_indices):
            vi = me.loops[li].vertex_index; c = P.C[vi]
            ca.data[li].color = (c[0], c[1], c[2], 1.0); uv.data[li].uv = P.UV[k][j]
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    if P.O is not None: o.location = P.O * 0.01
    if P.ROT: o.rotation_euler = (0.0, 0.0, P.ROT)
    if laut: print('NETZ', name, len(me.polygons), 'Flaechen', names)
    return o
# 1484a (Vorentscheid A 18.11.): die Welt in Zellen von ZELLE m, je Zelle ein Netz unter einem leeren Knoten mit dem alten Namen
# (Godot sondert, was nicht im Bild ist, nur je Netz aus; ein Netz ueber die ganze Karte zeichnete Wald 445k Dreiecke, im Bild 22 %).
# Geteilt wird nach zusammenhaengenden Teilen (gemeinsame Ecken), je Teil nach seiner Mitte, damit rund schattierte Kronen keine Naht
# bekommen; Aussehen gleich. ZELLE=0: ein Netz wie vorher.
ZELLE = float(os.environ.get('ZELLE', '12')) * 100.0
def zellen(P):
    eltern = list(range(len(P.V)))
    def wurzel(i):
        while eltern[i] != i:
            eltern[i] = eltern[eltern[i]]; i = eltern[i]
        return i
    for f in P.F:
        a = wurzel(f[0])
        for v in f[1:]:
            b = wurzel(v)
            if b != a: eltern[b] = a
    summe = {}
    for i, v in enumerate(P.V):
        w = wurzel(i); s = summe.setdefault(w, [0.0, 0.0, 0])
        s[0] += v.x; s[1] += v.y; s[2] += 1
    zelle_von = {w: (math.floor(s[0] / s[2] / ZELLE), math.floor(s[1] / s[2] / ZELLE)) for w, s in summe.items()}
    teile = {}
    for k, f in enumerate(P.F):
        z = zelle_von[wurzel(f[0])]
        Q, umb = teile.setdefault(z, (Part(), {}))
        ix = []
        for v in f:
            if v not in umb:
                umb[v] = len(Q.V); Q.V.append(P.V[v]); Q.C.append(P.C[v])
            ix.append(umb[v])
        if k in P.S: Q.S.add(len(Q.F))
        if k in P.B: Q.B[len(Q.F)] = P.B[k]
        Q.F.append(tuple(ix)); Q.UV.append(P.UV[k]); Q.M.append(P.M[k])
    return sorted((z, Q) for z, (Q, _) in teile.items())
def build_zellen(P, name):
    if ZELLE <= 0 or not P.F: return [build(P, name)]
    leer = bpy.data.objects.new(name, None); bpy.context.scene.collection.objects.link(leer)
    out = [leer]
    for (zx, zy), Q in zellen(P):
        o = build(Q, '%s_Z%d_%d' % (name, zx, zy), False); o.parent = leer; out.append(o)
    print('ZELLEN', name, len(out) - 1, 'Zellen,', len(P.F), 'Flaechen')
    return out
# Rostock 24.12. (Build 332, A56 im Wald 19 Bilder/s, knapp die Haelfte der Dreiecke im Schatten-Durchgang): Kleines wirft keinen
# Schatten. Zusammenhaengende Teile (Ecken am selben Ort gelten als gemeinsam), deren groesste Ausdehnung unter klein_m liegt
# (schatten.json, je Karte), kommen in ein eigenes Netz „Dorf_Klein“ in Zellen; gebiet.gd schaltet dessen Schattenwurf aus.
SCHATTEN = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'schatten.json'), encoding='utf-8')).get(KARTE, {})
def klein_teilen(P, grenze):
    ort = {}; eltern = list(range(len(P.V)))
    def wurzel(i):
        while eltern[i] != i:
            eltern[i] = eltern[eltern[i]]; i = eltern[i]
        return i
    for i, v in enumerate(P.V):                              # Ecken am selben Ort (auf 0,5 mm) verbinden
        j = ort.setdefault((round(v.x * 20), round(v.y * 20), round(v.z * 20)), i)
        if j != i: eltern[wurzel(i)] = wurzel(j)
    for f in P.F:
        a = wurzel(f[0])
        for v in f[1:]:
            b = wurzel(v)
            if b != a: eltern[b] = a
    kasten = {}
    for i, v in enumerate(P.V):
        k = kasten.setdefault(wurzel(i), [v.x, v.y, v.z, v.x, v.y, v.z])
        k[0] = min(k[0], v.x); k[1] = min(k[1], v.y); k[2] = min(k[2], v.z); k[3] = max(k[3], v.x); k[4] = max(k[4], v.y); k[5] = max(k[5], v.z)
    klein = {w for w, k in kasten.items() if max(k[3] - k[0], k[4] - k[1], k[5] - k[2]) < grenze}
    aus = (Part(), Part()); umb = ({}, {})
    for n, f in enumerate(P.F):
        t = 1 if wurzel(f[0]) in klein else 0
        Q = aus[t]; ix = []
        for v in f:
            if v not in umb[t]:
                umb[t][v] = len(Q.V); Q.V.append(P.V[v]); Q.C.append(P.C[v])
            ix.append(umb[t][v])
        if n in P.S: Q.S.add(len(Q.F))
        if n in P.B: Q.B[len(Q.F)] = P.B[n]
        Q.F.append(tuple(ix)); Q.UV.append(P.UV[n]); Q.M.append(P.M[n])
    print('KLEIN', len(aus[1].F), 'von', len(P.F), 'Flaechen ohne Schatten (Teile unter %.2f m)' % (grenze * 0.01))
    return aus
if SCHATTEN.get('klein_m'):
    DORF, KLEIN = klein_teilen(DORF, float(SCHATTEN['klein_m']) * 100.0)
    objs = build_zellen(DORF, 'Dorf_Netz') + build_zellen(KLEIN, 'Dorf_Klein') + [build(GLAS, 'Dorf_Glas'), build(WASSER, 'Dorf_Wasser'), build(BODEN, 'Dorf_Boden')]
else:
    objs = build_zellen(DORF, 'Dorf_Netz') + [build(GLAS, 'Dorf_Glas'), build(WASSER, 'Dorf_Wasser'), build(BODEN, 'Dorf_Boden')]
for nm, Pe in EIGENE:
    if Pe.F: objs += build_zellen(Pe, nm) if nm.startswith('Randwald_') else [build(Pe, nm)]   # 490 Heilkraut, 530 Schlagbaum
for nm, Pd, Pg in GRUPPEN:
    if Pd.F: objs.append(build(Pd, 'Gruppe_' + nm))
    if Pg.F: objs.append(build(Pg, 'Gruppe_' + nm + '_Glas'))

walk = [[1 if ch(c, r) in WALK else 0 for c in range(C0, C1 + 1)] for r in range(R0, R1 + 1)]
LICHTER_M = [dict(l, pos=[x * 0.01 for x in l['pos']]) for l in LIGHTS]
info = dict(kachel_m=TS / 100.0, spalten=NC, zeilen=NR, ursprung=dict(spalte=C0, zeile=R0), begehbar=walk,
            rand_kacheln=(RAND_E if KARTE in ('village', 'forest', 'deep_forest') else 0), rand_weit=RAND_WEIT,
            karte=[ROWS[r][C0:C1 + 1] for r in range(R0, R1 + 1)], lichter=LICHTER_M,
            hinweis='Meter; Blender: x = Spalte * Kachel, y = -Zeile * Kachel (Norden +Y); in glTF/Godot: x gleich, z = +Zeile * Kachel')
# 1022: was hinter dem Rand steht, fuer tests/rand_1022.gd (Wald dicht, jeder Weg endet im Wald)
aussen = lambda c, r: not (C0 <= c <= C1 and R0 <= r <= R1)
info['rand'] = dict(ring=RING, baeume=sorted([c - C0, r - R0] for c, r in STAMM if aussen(c, r)),
                    niedrig=sorted([c - C0, r - R0] for c, r in RAND_NIEDRIG if aussen(c, r)))
json.dump(info, open(OUT + '/%s-info.json' % AUSGABE, 'w'), indent=0)
json.dump(PRUEF_WASSER, open(OUT + '/%s-wasser.json' % KARTE, 'w'))                       # 1564 pruef_wasser.py
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=OUT + '/%s.glb' % AUSGABE, export_format='GLB', use_selection=True, export_vertex_color='ACTIVE',
                          export_yup=True, export_image_format='AUTO')
print('GLB OK', os.path.getsize(OUT + '/%s.glb' % AUSGABE))
