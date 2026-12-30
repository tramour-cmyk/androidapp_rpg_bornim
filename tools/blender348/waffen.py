# 348.7 (Jerry): Waffen und Schilde für Godot nach der Modellregel (docs/LISTE-UMZUG-348.md, Punkt 4): je Stück eine
# eigene .glb, im Spiel an den Handknochen gehängt (foR-wrR, foL-wrL), Griffpunkt = Ursprung (Mitte der Faust).
# Maße in Metern aus Dress.kt (grip, guard, blade, reach; GRIP_BACK), Farben in Eckfarben (Stahl, Leder, Messing, Holz).
# Ausrichtung: Klinge, Schaft nach glTF +Y (Blender +Z), Schneide quer nach ±X, Fläche nach ±Z;
#              Schild: Vorderseite nach glTF +Z (Blender -Y), Ursprung an der Fessel (Griff innen).
# Aufruf: OUT=<ordner> [WAFFE=longsword] python -I waffen.py  ->  <OUT>/<kennung>.glb, waffen-info.json
import bpy, bmesh, math, os, json, shutil, struct
from mathutils import Vector, Matrix

OUT = os.environ.get('OUT', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'out'))
os.makedirs(OUT, exist_ok=True)
CM = 0.01

def lin(h):
    c = [((h >> s) & 255) / 255.0 for s in (16, 8, 0)]
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)
STEEL, EDGE, DARK = lin(0x868E98), lin(0xB4BAC2), lin(0x3A3C42)
FULLER = lin(0x6A7078)   # 348.13a Runde 9: Hohlkehle, vorher DARK
LEATHER, BRASS, WOOD = lin(0x3A2A20), lin(0xA8884A), lin(0x6A4A2E)
PAINT, STRIPE, IRON = lin(0x6E2E24), lin(0xC8BCA0), lin(0x4A4C50)

class Part:
    def __init__(self): self.V = []; self.F = []; self.C = []
def face(P, pts, col):
    n0 = len(P.V); P.V += [Vector(p) for p in pts]; P.F.append(tuple(range(n0, n0 + len(pts)))); P.C += [col] * len(pts)

def ring_pts(c, rx, ry, n, z):
    return [Vector((c.x + math.cos(2 * math.pi * k / n) * rx, c.y + math.sin(2 * math.pi * k / n) * ry, z)) for k in range(n)]
def tube(P, z0, z1, r0, r1, col, n=10, cap=True):
    """runder Körper längs Blender Z (Griff, Schaft), Maße in cm"""
    a = ring_pts(Vector((0, 0)), r0 * CM, r0 * CM, n, z0 * CM); b = ring_pts(Vector((0, 0)), r1 * CM, r1 * CM, n, z1 * CM)
    for k in range(n):
        face(P, [a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]], col)
    if cap:
        face(P, list(reversed(a)), col); face(P, b, col)
def ball(P, z, r, col, sq=1.0):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=r * CM)
    for v in bm.verts: v.co.z = v.co.z * sq + z * CM
    for f in bm.faces: face(P, [v.co.copy() for v in f.verts], col)
    bm.free()
def guard(P, z, half, rad, col):
    """Parierstange quer nach X"""
    h = rad * CM; w = half * CM; zz = z * CM
    lo = Vector((-w, -h, zz - h)); hi = Vector((w, h, zz + h))
    box(P, lo, hi, col)
def box(P, lo, hi, col):
    x0, y0, z0 = lo; x1, y1, z1 = hi
    for q in ([(x0, y0, z0), (x0, y1, z0), (x1, y1, z0), (x1, y0, z0)], [(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)],
              [(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)], [(x0, y1, z0), (x0, y1, z1), (x1, y1, z1), (x1, y1, z0)],
              [(x0, y0, z0), (x0, y0, z1), (x0, y1, z1), (x0, y1, z0)], [(x1, y0, z0), (x1, y1, z0), (x1, y1, z1), (x1, y0, z1)]):
        face(P, q, col)
# 948 B für alle Klingen (Chef 11.11., 15:03: „Das gilt für alles, wie du es empfohlen hattest.“): jede Klinge an der Wurzel
# nicht unter 3 cm, 1 cm dick (Regel des Kobold-Dolchs, Runde 3c), sonst ist sie im Kampfbild ein Strich; Maße wie die
# Parameter von blade() (w0, t0: von der Mitte bis zur Schneide bzw. zur Fläche). Prüft jede Klinge beim Bau, waffe_948 im Lauf
KLINGE_WURZEL, KLINGE_DICKE = 3.0, 1.0

def blade(P, z0, length, w0, w1, t0, tip, fuller=0.0, curve=0.0):
    """Klinge ab z0 (cm) nach +Z: Rauten-Querschnitt (Schneide ±X, Fläche ±Y), verjüngt von w0 auf w1, Spitze tip cm lang;
    curve (cm, Dress.kt): die Klinge biegt sich zur Spitze um curve · (Anteil der Länge)² nach X (Krummsäbel −7)"""
    assert w0 >= KLINGE_WURZEL and t0 >= KLINGE_DICKE, \
        'Klinge %.2f breit, %.2f dick an der Wurzel: Mindestmaß %.1f und %.1f (948 B für alle Klingen)' % (w0, t0, KLINGE_WURZEL, KLINGE_DICKE)
    steps = 10 if curve else 6
    rows = []
    body = length - tip
    for i in range(steps + 1):
        t = i / steps; z = z0 + body * t; w = (w0 + (w1 - w0) * t) * CM; th = t0 * CM * (1 - 0.3 * t)
        cx = curve * (body * t / length) ** 2 * CM
        rows.append([Vector((cx + w, 0, z * CM)), Vector((cx, th, z * CM)), Vector((cx - w, 0, z * CM)), Vector((cx, -th, z * CM))])
    for i in range(steps):
        a, b = rows[i], rows[i + 1]
        for k in range(4):
            col = EDGE if k in (0, 3) else STEEL
            # 348.13a Runde 9 (Helfer: untere Hälfte des Langschwerts schwarz, „ein Speer mit Metallspitze“): die Hohlkehle färbte
            # die ganze Hälfte -X auf fuller der Länge in DARK; von dieser Seite war die Klinge im Kampf ein schwarzer Stab. Jetzt nur
            # etwas dunkler als der Stahl
            if fuller and k in (1, 2) and i < steps * fuller: col = FULLER
            if RUST and k in (1, 2) and (i * 7 + k * 3) % 4 == 1: col = RUST   # Goblin Runde 6: Rostflecken auf der Fläche
            face(P, [a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]], col)
    top = Vector((curve * CM, 0, (z0 + length) * CM)); e = rows[-1]
    for k in range(4): face(P, [e[k], e[(k + 1) % 4], top], EDGE if k in (0, 3) else STEEL)
    face(P, list(reversed(rows[0])), STEEL)

def sword(P, back, front, grip_r, pommel_r, gz, ghalf, grad, length, w0, w1, t0, tip, fuller=0.0, curve=0.0):
    tube(P, -back, front, grip_r, grip_r, LEATHER)
    ball(P, -back - pommel_r * 0.8, pommel_r, BRASS, 0.8)
    guard(P, gz, ghalf, grad, BRASS)
    blade(P, gz + grad, length, w0, w1, t0, tip, fuller, curve)

def shield_board(P, outline, thick, face_col, rim=IRON, stripe=None):
    """Brett in der X-Z-Ebene (Blender), Vorderseite nach -Y; outline in cm um die Fessel; eiserner Rand, Buckel"""
    n = len(outline); f = [Vector((x * CM, -thick * CM, z * CM)) for x, z in outline]; b = [Vector((x * CM, 0, z * CM)) for x, z in outline]
    c = sum(f, Vector()) / n
    for k in range(n):
        q = [f[k], f[(k + 1) % n], c]
        col = face_col
        if stripe and abs((f[k].x + f[(k + 1) % n].x) / 2) < stripe * CM: col = STRIPE
        face(P, q, col)
        face(P, [b[(k + 1) % n], b[k], f[k], f[(k + 1) % n]], rim)
    face(P, list(reversed(b)), lin(0x4A3A2A))
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=7 * CM)
    for v in bm.verts:
        v.co.y = min(v.co.y, 0) * 0.6 - thick * CM; v.co += Vector((c.x, 0, c.z))
    for fc in bm.faces: face(P, [v.co.copy() for v in fc.verts], IRON)
    bm.free()
    box(P, (-5 * CM, 0, -1.2 * CM), (5 * CM, 3 * CM, 1.2 * CM), LEATHER)   # die Fessel

# 948 (Chef 11.11., 13:33, t276.12: Herumtreiber „im Kampf nichts in der Hand zu sehen“): die Klinge aus Dress.kt (1,6 cm breit, 0,38 dick)
# ist im Kampfbild ein Strich; nach der Regel des Kobold-Dolchs (Runde 3c): an der Wurzel 3 cm, Parierstange steht vor; Chef 14:59
# „948 B“ (0,9 dick), 15:03 Mindestmaß für alle Klingen (1 cm dick): 1,0
def build_dagger(P): sword(P, 4.5, 4.0, 1.35, 1.6, 4.8, 5.5, 0.8, 25.0, 3.0, 1.8, 1.0, 8.0)
# Goblin Runde 6 (Prüfer Runde 5: Dolch mit der Hand ein schwarzer Klumpen): breiter und länger, eine Parierstange, die vorsteht
# 948 B für alle Klingen: Wurzel 2,4 → 3,0 (Spitzenbreite im selben Verhältnis), dick 0,45 → 1,0
def build_dagger_gob(P): sword(P, 4.5, 4.5, 1.4, 1.7, 5.0, 5.5, 0.7, 32.0, 3.0, 1.75, 1.0, 10.0)
# Kobold Runde 3 (Diogenes r2c (e): Dolch wie eine Gabel; Prüfer: die Umrisslinie läuft an beiden Seiten der dünnen Klinge als
# zwei Zinken über die Spitze hinaus): breites, kurzes Schlachtmesser mit dicker, stumpfer Spitze, die Linie schließt sich
# Kobold Runde 3b (Prüfer 3a: der Dolch im Kampfbild Pixelstaub, 3,6 cm Klinge sind dort 6 Bildpunkte): kürzer und breiter, Griff dicker
# Kobold Runde 3c (Prüfer 3b: ein Schlachtmesser, die Liste verlangt einen Dolch): Dolchklinge, die sich zur Spitze verjüngt,
# breit genug, dass die Umrisslinie sich schließt (nicht unter 3 cm an der Wurzel, dick 1 cm), vorstehende Parierstange
def build_dagger_kobold(P): sword(P, 4.0, 4.0, 1.6, 1.9, 4.8, 6.5, 0.9, 22.0, 3.6, 2.2, 1.0, 9.0)
# 948 B für alle Klingen: Kurzschwert Wurzel 2,3 → 3,0, Langschwert 2,5 → 3,0 (Spitzenbreite im selben Verhältnis), dick → 1,0
def build_shortsword(P): sword(P, 5.0, 5.0, 1.35, 1.9, 5.6, 6.5, 0.7, 41.0, 3.0, 2.35, 1.0, 8.0, 0.6)
def build_longsword(P): sword(P, 9.0, 5.0, 1.35, 2.2, 5.6, 10.0, 0.75, 69.0, 3.0, 1.8, 1.0, 12.0, 0.65)
def build_quarterstaff(P):
    # Kampfstab: in der Mitte gefasst (buttPart 1,0), 85 cm vor und hinter der Hand, Lederwicklung an der Hand
    tube(P, -85, 85, 1.6, 1.45, WOOD, n=8)
    tube(P, -4, 5, 1.75, 1.75, LEATHER, n=8)
    for z in (-85, 83): tube(P, z, z + 2, 1.7, 1.7, IRON, n=8)
def build_shield(P):
    # Kampfschild (Kämpfer): Dreieckschild 56 × 70 cm, oben gerade, unten spitz; Farbe mit hellem Querstreifen wie held3.py
    pts = []
    for k in range(9): pts.append((-28 + 56 * k / 8, 30))
    for k in range(1, 12):
        t = k / 12; a = math.pi * t / 2
        pts.append((28 * math.cos(a) ** 0.7 * (1 - t * 0.25), 30 - 72 * math.sin(a)))
    pts.append((0, -42))
    pts += [(-x, z) for x, z in reversed(pts[9:-1])]
    shield_board(P, list(reversed(pts)), 2.2, PAINT, stripe=6)
def build_round_shield(P, board=0x7A5634):
    # Rundschild (Kleriker, Goblin, Kobold, Skelett): 60 cm Durchmesser, Holz mit eisernem Rand
    pts = [(math.cos(2 * math.pi * k / 24) * 30, math.sin(2 * math.pi * k / 24) * 30) for k in range(24)]
    shield_board(P, list(reversed(pts)), 2.0, lin(board))
def build_crude_shield_r5(P, board=0x6E5844):   # heller als Dress 0x5A4632: im Kampfbild las er sich schwarz
    # Runde 4 (Prüfer Goblin Runde 3, Chef 21:33: „so schwarz“, von vorn ein Oval ohne Rand und Buckel): wie Dress.kt crude,
    # rohe Bretter mit dunklen Fugen alle 6 cm, ein eisernes Band quer über dem Buckel, eiserner Rand
    build_round_shield(P, board)
    y = -2.0 - 0.06
    for k in range(-4, 5):
        x = k * 6.0 + 3.0
        if abs(x) > 27: continue
        h = math.sqrt(max(0.0, 27.5 ** 2 - x * x)); w = 0.35
        face(P, [Vector(((x - w) * CM, y * CM, -h * CM)), Vector(((x + w) * CM, y * CM, -h * CM)),
                 Vector(((x + w) * CM, y * CM, h * CM)), Vector(((x - w) * CM, y * CM, h * CM))], lin(0x2E241A))
    w = math.sqrt(27.5 ** 2 - 2.0 ** 2)
    face(P, [Vector((-w * CM, (y - 0.05) * CM, 0.6 * CM)), Vector((w * CM, (y - 0.05) * CM, 0.6 * CM)),
             Vector((w * CM, (y - 0.05) * CM, 3.4 * CM)), Vector((-w * CM, (y - 0.05) * CM, 3.4 * CM))], IRON)
def build_crude_shield(P):
    # Goblin Runde 6 (Prüfer Runde 5: Schild glatt rund statt roher Bretter): sieben Bretter verschiedener Länge und Farbe mit
    # Fugen, oben und unten ungleich abgesägt, Buckel; kein Rand (der machte ihn rund und sauber)
    # Runde 6b (Prüfer 6a: zwei Bänder quer „wie ein Fass mit Reifen“, Treppenkanten): eine schräge Leiste, engere Fugen
    # Runde 6c (Prüfer 6b: Kiste oder Fass vom Hals bis zu den Knöcheln, Gras in den Fugen, die Leiste wie ein Speer): kleiner
    # und runder (Enden näher am Kreis), dunkle Rückwand hinter den Fugen, keine Leiste
    R, bw, gap, th = 25.0, 6.6, 0.6, 2.0
    shades = (0x5E4A38, 0x6E5844, 0x54402E, 0x665040, 0x5A4634, 0x6A5442, 0x584432)
    jit = (1.2, -0.8, 1.5, 0.3, -1.0, 1.0, -0.5)
    for i in range(7):
        x0 = -3.5 * bw + i * bw + gap / 2; x1 = x0 + bw - gap
        xm = (x0 + x1) / 2; h = math.sqrt(max(0.0, R * R - xm * xm))
        top = h + jit[i]; bot = -h + jit[(i + 3) % 7] * 0.8
        col = lin(shades[i])
        box(P, (x0 * CM, -th * CM, bot * CM), (x1 * CM, 0, top * CM), col)
    w = 3.5 * bw
    face(P, [Vector((math.cos(2 * math.pi * k / 20) * (R - 1.5) * CM, -0.4 * CM, math.sin(2 * math.pi * k / 20) * (R - 1.5) * CM))
             for k in range(20)], lin(0x241A12))   # Rückwand hinter den Fugen
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=6.5 * CM)
    for v in bm.verts: v.co.y = min(v.co.y, 0) * 0.6 - th * CM
    for fc in bm.faces: face(P, [v.co.copy() for v in fc.verts], IRON)
    bm.free()
    box(P, (-5 * CM, 0, -1.2 * CM), (5 * CM, 3 * CM, 1.2 * CM), LEATHER)   # die Fessel
# 348.7 Goblin (MonsterKits): Krummsäbel und Handbeil wie Dress.kt (grip, guard, blade, haft, HEAD_AT)
# 948 B für alle Klingen: Wurzel 1,8 → 3,0, die Klinge wird zur Spitze breiter im selben Verhältnis (2,5 → 4,2), dick → 1,0
def build_scimitar(P): sword(P, 5.0, 5.0, 1.3, 1.6, 5.6, 5.0, 0.6, 59.0, 3.0, 4.2, 1.0, 13.0, curve=-7.0)
def build_handaxe(P, s=1.0, sz=None):
    # Stiel 9 cm hinter, 37 cm vor der Hand; Kopf bei 32 cm: Tülle, Blatt nach +X (Schneide), Nacken nach −X
    # s: Kopf größer (Goblin Runde 6, Prüfer Runde 5: Beilkopf dunkel und klein)
    tube(P, -9, 37, 1.3, 1.2, WOOD, n=8)
    tube(P, -3, 4, 1.45, 1.45, LEATHER, n=8)
    tube(P, 29, 35, 1.9, 1.9, DARK, n=8)
    th0, th1 = 0.6, 0.12
    prof = [(0.0, -1.1, th0), (9.5, -2.3 - 0.3, th1), (10.0, 0.0, th1), (9.5, 2.3 + 0.2, th1), (0.0, 1.1, th0)]   # (x, z, halbe Dicke)
    prof = [(x - 1.6 * (z / 2.3) ** 2 * (x / 9.5), z, t) for x, z, t in prof]   # Schneide leicht gebogen (curve −1,6)
    sz = s if sz is None else sz
    prof = [(x * s, z * (sz if abs(z) > 2 else 1.0), t) for x, z, t in prof]
    F = [Vector(((x + 1.6) * CM, -t * CM, (32 + z) * CM)) for x, z, t in prof]; B = [Vector(((x + 1.6) * CM, t * CM, (32 + z) * CM)) for x, z, t in prof]
    mid = STEEL     # Runde 6b (Prüfer 6a: Beil ganz in Rost „blutig, roter Klumpen“): Stahl, Rost nur als Flecken
    face(P, F, mid); face(P, list(reversed(B)), mid)
    if RUST:
        for side in (-1, 1):
            c0 = Vector((5.0 * s + 1.6, 0, 32 + 0.6 * s)); r_ = 1.6 * s
            q = [Vector(((c0.x + r_ * math.cos(a)) * CM, side * (th0 + 0.05) * CM, (c0.z + r_ * 0.8 * math.sin(a)) * CM)) for a in (0, 2.1, 4.2)]
            face(P, q if side < 0 else list(reversed(q)), RUST)
    for k in range(len(prof) - 1): face(P, [F[k + 1], F[k], B[k], B[k + 1]], EDGE if 0 < k < 3 else STEEL)
    face(P, [F[0], F[-1], B[-1], B[0]], DARK)
    if s > 1.0:   # blank geschliffene Schneide als eigener Streifen vor dem Rost, damit das Blatt sich vom Gras abhebt
        e0 = [(x - 2.2, z * 0.92, t) for x, z, t in prof[1:4]]
        for side in (-1, 1):
            q = [Vector(((x + 1.6) * CM, side * (t + 0.02) * CM, (32 + z) * CM)) for x, z, t in e0]
            q += [Vector(((x + 1.6) * CM, side * (t + 0.02) * CM, (32 + z) * CM)) for x, z, t in reversed(prof[1:4])]
            face(P, q if side < 0 else list(reversed(q)), EDGE)
    box(P, (-4.4 * CM, -1.2 * CM, 30.6 * CM), (-1.6 * CM, 1.2 * CM, 33.4 * CM), DARK)   # Nacken
# 348.12 Runde 7 (Prüfer r6: das Beil des Kappen-Goblins sehr klein, wirkt wie ein Stock): Schneide 1,5-mal höher (12 statt 8 cm)
def build_handaxe_gob(P): build_handaxe(P, 1.8, 2.7)

# 348.12 Grak (MonsterKits hobgoblin_captain: greataxe; Liste „Grak“ 4: Großaxt in beiden Händen): die rechte Hand fasst am
# Ursprung unter dem Kopf, die linke 38 cm weiter hinten am Stielende (ual_lauer.py AXT_LINKS); Stiel 50 cm hinter, 92 cm vor der
# rechten Hand, Lederwicklung an beiden Griffen; Kopf bei 80 cm: breites Blatt mit Bart nach +X (Schneide 33 cm hoch, gebogen),
# Dorn nach −X, kurze Spitze oben; dunkles Eisen, blank geschliffene Schneide
def build_greataxe(P):
    tube(P, -50, 92, 1.5, 1.7, WOOD, n=8)
    tube(P, -5, 5, 1.95, 1.95, LEATHER, n=8)
    tube(P, -43, -33, 1.8, 1.8, LEATHER, n=8)
    tube(P, -51, -48, 2.1, 2.1, DARK, n=8)
    tube(P, 72, 88, 2.4, 2.4, DARK, n=8)
    th0, th1 = 1.0, 0.18
    # (x, z, halbe Dicke) um den Kopf bei z 80: Blatt oben weit hinauf, unten als Bart zum Stiel zurück
    prof = [(0.0, 87.0, th0), (6.0, 91.0, 0.6), (15.0, 96.0, th1), (19.5, 87.0, th1), (20.5, 78.0, th1), (19.0, 69.0, th1),
            (13.0, 63.0, th1), (8.0, 67.0, 0.5), (0.0, 73.0, th0)]
    F = [Vector(((x + 2.4) * CM, -t * CM, z * CM)) for x, z, t in prof]; B = [Vector(((x + 2.4) * CM, t * CM, z * CM)) for x, z, t in prof]
    face(P, F, STEEL); face(P, list(reversed(B)), STEEL)
    for k in range(len(prof) - 1): face(P, [F[k + 1], F[k], B[k], B[k + 1]], EDGE if 1 < k < 6 else DARK)
    face(P, [F[0], F[-1], B[-1], B[0]], DARK)
    for side in (-1, 1):   # Schneide als blanker Streifen vor dem dunklen Blatt
        e0 = [(x - 3.0, z + (80 - z) * 0.08, t) for x, z, t in prof[2:6]]
        q = [Vector(((x + 2.4) * CM, side * (t + 0.03) * CM, z * CM)) for x, z, t in e0]
        q += [Vector(((x + 2.4) * CM, side * (t + 0.03) * CM, z * CM)) for x, z, t in reversed(prof[2:6])]
        face(P, q if side < 0 else list(reversed(q)), EDGE)
    # Dorn nach hinten und Spitze oben
    for a, b_, r in (((-2.4, 80), (-14.0, 78), 1.6), ((0.0, 88), (0.0, 100), 1.4)):
        A = Vector((a[0] * CM, 0, a[1] * CM)); Bv = Vector((b_[0] * CM, 0, b_[1] * CM)); d = (Bv - A).normalized()
        s1 = d.cross(Vector((0, 1, 0))).normalized() * r * CM; s2 = Vector((0, r * CM, 0))
        base = [A + s1, A + s2, A - s1, A - s2]
        for i_ in range(4): face(P, [base[i_], base[(i_ + 1) % 4], Bv], DARK)
        face(P, list(reversed(base)), DARK)

# 348.7 Kobold (MonsterKits kobold: „the spear it fights with“, Vorgangsarchiv 55d: etwa 0,9 m, wächst mit dem Träger): Schaft
# 40 cm hinter, 62 cm vor der Hand, Tülle und blattförmige Spitze aus altem Eisen; figur.gd verkleinert Goblinwaffen auf 0,8
def build_spear(P):
    tube(P, -40, 62, 1.25, 1.1, WOOD, n=8)
    tube(P, -4, 5, 1.4, 1.4, LEATHER, n=8)
    tube(P, 60, 66, 1.5, 1.2, DARK, n=8)
    blade(P, 65, 15, 3.0, 4.5, 1.0, 7.0)   # 948 B für alle Klingen: Blatt an der Wurzel 1,6 → 3,0 (breiteste Stelle 2,4 → 4,5), dick → 1,0

# 348.7 Goblin-Späher (MonsterKits goblin_archer): Kurzbogen wie Dress.bow, ungespannt in Ruhe: 0,58 der Größe des Menschen
# (101 cm), Griff am Ursprung, Wurfarme längs +Z, der Rücken des Bogens nach +X (zum Gegner), die Spitzen 9 % der Länge
# zum Schützen (−X), die Sehne gerade zwischen den Spitzen; Holz 0x5E3E24, Lederwicklung am Griff, Sehne aus Darm
BOGEN_GRIFF = 1.5        # cm, Halbmesser (quer) des Holzes am Griff; dick 0,8 davon
BOGEN_GRIFF_LEDER = 1.6  # cm, Halbmesser der Lederwicklung: 3,2 cm
def build_shortbow(P):
    # Runde 1b (Prüfer 1a: ein Strich ohne Krümmung): stärker gebogen und dicker, damit er sich in Spielgröße als Bogen liest
    L = 101.0; bend = 0.233 * L; n = 14   # Gemini 25.12. (Chef 👍 11:39, Telegram 6078): Standhöhe Griffmitte bis Sehne 16,5 cm (vorher 9,2); der Griff bleibt bei x = +1,97 cm (faust_bogen.json)
    # Späher Runde 2b (Prüfer 2a: der Bogen ein gestrichelter Strich vor den Beinen): Wurfarme dicker, Holz etwas heller
    # 4.4.1 Bogen links (Chef 05.12., 20:4x: „Wenn das zwingend erforderlich ist, dann machen wir das so“): der Griff 3,2 cm dick statt
    # gut 6 cm, sonst schließt sich keine Faust (Schwertgriff 2,3, Stab 3,5 cm); die Wurfarme wie vorher, weicher Übergang bis 0,32
    def thick(t):
        u = abs(t); arm = 3.4 - 1.8 * u
        if u <= 0.12: return BOGEN_GRIFF
        if u >= 0.32: return arm
        s = (u - 0.12) / 0.2; return BOGEN_GRIFF + (arm - BOGEN_GRIFF) * s * s * (3 - 2 * s)
    # Späher Runde 3 (Sokrates statt Chef, 362: beide Wurfarme gekrümmt, ohne Streifen; Prüfer 2: oberer Wurfarm gerade, in
    # der Mitte helle Längsstriche): Wurfarme zurückgebogen (die Spitzen wieder nach vorn), rund statt kantig (glatt schattiert)
    def at(t):
        u = abs(t); x = -bend * 1.25 * u * u + bend * 0.55 * u ** 4 + 1.9695   # Griff wie vorher (0,13 · 101 · 0,15), faust_bogen.json griff_quer
        return Vector((x * CM, 0, t * L / 2 * CM))
    wood = lin(0x6E4A2C)
    # 4.4.1: Stützstellen auch im Übergang am Griff (gleichmäßig 14 Stücke träfen ihn nicht)
    ts = sorted(set([round(-1.0 + 2.0 * k / n, 4) for k in range(n + 1)] + [v * w for v in (0.12, 0.17, 0.22, 0.27, 0.32) for w in (-1, 1)]))
    for k in range(len(ts) - 1):
        t0 = ts[k]; t1 = ts[k + 1]
        a = ring_pts(Vector((at(t0).x, 0)), thick(t0) * CM * 0.8, thick(t0) * CM, 8, at(t0).z)
        b = ring_pts(Vector((at(t1).x, 0)), thick(t1) * CM * 0.8, thick(t1) * CM, 8, at(t1).z)
        for j in range(8): face(P, [a[j], a[(j + 1) % 8], b[(j + 1) % 8], b[j]], wood)
        if k == 0: face(P, list(reversed(a)), wood)
        if k == len(ts) - 2: face(P, b, wood)
    # Griff: Lederwicklung (Dress: darkLeather, ±0,12 der Länge); 4.4.1: rund, 3,2 cm (BOGEN_GRIFF_LEDER)
    g0 = -0.12 * L / 2; g1 = 0.12 * L / 2
    a = ring_pts(Vector((at(0).x, 0)), BOGEN_GRIFF_LEDER * CM, BOGEN_GRIFF_LEDER * CM, 10, g0 * CM)
    b = ring_pts(Vector((at(0).x, 0)), BOGEN_GRIFF_LEDER * CM, BOGEN_GRIFF_LEDER * CM, 10, g1 * CM)
    for j in range(10): face(P, [a[j], a[(j + 1) % 10], b[(j + 1) % 10], b[j]], LEATHER)
    face(P, list(reversed(a)), LEATHER); face(P, b, LEATHER)
    # Sehne: dünner Vierkant von Spitze zu Spitze
    sx = at(1.0).x; s = 0.45 * CM
    # Späher Runde 2 (Prüfer 1: gelbe Krümel an der Bogenhand; Diogenes: heller Fleck am Bogenende): Sehne dunkler
    box(P, (sx - s, -s, at(-1.0).z), (sx + s, s, at(1.0).z), lin(0x6E6450))

# 643 (Tom zu 531, Chef 03.11., 23:42 „Garrick wie alt …: Langbogen auf dem Rücken“): Langbogen wie Dress.bow (long: 0,8 der Größe,
# 140 cm), Holz 0x5E3E24 (etwas heller, wie der Kurzbogen, damit er sich auf dem Mantel liest), Lederwicklung ±0,12, helle Sehne.
# Ausrichtung wie shortbow: Griff am Ursprung, Wurfarme längs +Z (glTF +Y), Rücken nach +X, Spitzen zum Schützen (−X). Ein Langbogen
# ist ein D ohne Rückbiegung: die Wurfarme biegen gleichmäßig, die Spitzen schlank mit Hornkappen. Nur der Bogen: der Held trägt
# longbow.bin in der Hand (tragen.gd „bogen“), der Köcher ist ein eigenes Modell (quiver) für den Rücken
def build_longbow(P):
    L = 140.0; bend = 0.12 * L; n = 16   # Gemini 25.12. (Chef 👍 11:39, Telegram 6078): Standhöhe Griffmitte bis Sehne 16,8 cm (vorher 14,0)
    # 4.4.1 (wie der Kurzbogen): Griff 3,2 cm statt gut 5 cm, sonst schließt sich keine Faust; Wurfarme wie vorher
    def thick(t):
        u = abs(t); arm = 2.9 - 1.6 * u
        if u <= 0.12: return BOGEN_GRIFF
        if u >= 0.32: return arm
        s = (u - 0.12) / 0.2; return BOGEN_GRIFF + (arm - BOGEN_GRIFF) * s * s * (3 - 2 * s)
    def at(t):
        u = abs(t); x = -bend * u * u + 2.10   # Griff wie vorher (0,10 · 140 · 0,15)
        return Vector((x * CM, 0, t * L / 2 * CM))
    wood = lin(0x6A4628)
    ts = sorted(set([round(-1.0 + 2.0 * k / n, 4) for k in range(n + 1)] + [v * w for v in (0.12, 0.17, 0.22, 0.27, 0.32) for w in (-1, 1)]))
    for k in range(len(ts) - 1):
        t0 = ts[k]; t1 = ts[k + 1]
        a = ring_pts(Vector((at(t0).x, 0)), thick(t0) * CM * 0.8, thick(t0) * CM, 8, at(t0).z)
        b = ring_pts(Vector((at(t1).x, 0)), thick(t1) * CM * 0.8, thick(t1) * CM, 8, at(t1).z)
        for j in range(8): face(P, [a[j], a[(j + 1) % 8], b[(j + 1) % 8], b[j]], wood)
    # Hornkappen an den Spitzen (deckeln die Wurfarme)
    horn = lin(0xC8BCA0)
    for t, s in ((-1.0, 1), (1.0, -1)):
        c = at(t); r = thick(t) * 1.05
        a = ring_pts(Vector((c.x, 0)), r * CM * 0.8, r * CM, 6, c.z + s * 3.0 * CM); b = ring_pts(Vector((c.x, 0)), r * 0.5 * CM, r * 0.5 * CM, 6, c.z - s * 1.5 * CM)
        for j in range(6): face(P, [a[j], a[(j + 1) % 6], b[(j + 1) % 6], b[j]], horn)
        face(P, a if s < 0 else list(reversed(a)), horn); face(P, list(reversed(b)) if s < 0 else b, horn)
    g = 0.12 * L / 2
    a = ring_pts(Vector((at(0).x, 0)), BOGEN_GRIFF_LEDER * CM, BOGEN_GRIFF_LEDER * CM, 10, -g * CM)
    b = ring_pts(Vector((at(0).x, 0)), BOGEN_GRIFF_LEDER * CM, BOGEN_GRIFF_LEDER * CM, 10, g * CM)
    for j in range(10): face(P, [a[j], a[(j + 1) % 10], b[(j + 1) % 10], b[j]], LEATHER)
    face(P, list(reversed(a)), LEATHER); face(P, b, LEATHER)
    sx = at(1.0).x; s = 0.45 * CM
    box(P, (sx - s, -s, at(-1.0).z + 1.0 * CM), (sx + s, s, at(1.0).z - 1.0 * CM), lin(0x8A806A))

# 643: Köcher wie Dress.bow (quiver): Lederrohr 0,34 der Größe (60 cm), unten 5, oben 6 cm Halbmesser (0,03 bzw. 0,034 der Größe),
# oben ein dunkler Rand, in der Mitte ein Riemenring; darüber ragen fünf Pfeile mit hellen Federn (Dress 0xC8BCA0) 16 cm heraus.
# Ursprung in der Mitte des Rohrs, Öffnung nach +Z (glTF +Y), Rückseite (an den Körper) nach Blender +Y (glTF −Z); Tom stellt
# ihn schräg auf den Rücken, oben über die rechte Schulter, den Bogen darüber (MapFolk: „the longbow slung across his back over the quiver“)
def build_quiver(P):
    leder = lin(0x5A3C26)
    n = 10
    def rohr(z0, z1, r0, r1, col, cap0=False, cap1=False):
        a = ring_pts(Vector((0, 0)), r0 * CM, r0 * 0.85 * CM, n, z0 * CM); b = ring_pts(Vector((0, 0)), r1 * CM, r1 * 0.85 * CM, n, z1 * CM)
        for k in range(n): face(P, [a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]], col)
        if cap0: face(P, list(reversed(a)), col)
        if cap1: face(P, b, col)
    rohr(-30, -27, 4.6, 5.0, LEATHER, cap0=True)        # Boden
    rohr(-27, 25, 5.0, 5.8, leder)
    rohr(-2, 2, 5.9, 5.9, LEATHER)                       # Riemenring
    rohr(25, 30, 6.1, 6.1, LEATHER)                      # Rand
    rohr(29, 29.5, 5.6, 5.6, DARK, cap1=True)           # Dunkel in der Öffnung
    schaft, feder = lin(0x8A6A44), lin(0xC8BCA0)
    for i, (x, y, h) in enumerate(((-2.4, -1.0, 44), (0.0, -2.0, 46), (2.4, -1.0, 43), (-1.2, 1.6, 45), (1.4, 1.5, 42))):
        c = Vector((x * CM, y * CM)); top = h * CM
        a = ring_pts(c, 0.45 * CM, 0.45 * CM, 4, 28 * CM); b = ring_pts(c, 0.45 * CM, 0.45 * CM, 4, top)
        for k in range(4): face(P, [a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]], schaft)
        face(P, b, schaft)
        # zwei Federn je Pfeil, über Kreuz (je ein flacher Kasten)
        box(P, (c.x - 1.3 * CM, c.y - 0.15 * CM, top - 10 * CM), (c.x + 1.3 * CM, c.y + 0.15 * CM, top - 1 * CM), feder)
        box(P, (c.x - 0.15 * CM, c.y - 1.3 * CM, top - 10 * CM), (c.x + 0.15 * CM, c.y + 1.3 * CM, top - 1 * CM), feder)

# 348.7 Goblin-Schamane (MonsterKits goblin_shaman, Liste „Goblin-Schamane“, Dress.kt staff mit fetish): knorriger Stab mit
# einem kleinen Tierschädel oben, die Augenhöhlen glimmen grün (Eckfarbe mit Alpha 0, toon.gdshader glut), darunter Federn und
# ein Knochen an Schnüren. Für einen Goblin von 108 cm gebaut: 130 cm vom Fuß bis zum Schädel; der Ursprung (Faust) 70 cm über
# dem Fuß, figur.gd schiebt den Stab in der Faust, bis der Fuß am Boden steht
GLOW = lin(0x40D020)     # Runde 1c (Prüfer 1b: glimmt gelb statt grün): satteres Grün
def build_staff_shaman(P):
    # Runde 1b (Prüfer 1a: „dicker schwarzer Pfahl, fast doppelt so hoch wie der Goblin, Schädel winzig“): Holz heller, dünner,
    # 100 cm Schaft (Schädel knapp über dem Kopf), Schädel anderthalbmal so groß
    # Runde 2 (Prüfer, Diogenes 1: Schädel braun „wie ein Ball oder Kürbis“, glimmt nicht): Knochen grauer, Schädel länglich,
    # kurze Hörner nach hinten, die Glut in den Höhlen größer
    wood, dark, bone = lin(0x6E5236), lin(0x4A3626), lin(0xA49C86)
    base, top, n = -60.0, 40.0, 8
    def at(t):   # knorrig: der Schaft schlingert ein wenig
        return Vector((0.9 * math.sin(t * 17.0) * CM, 0.7 * math.cos(t * 11.0) * CM, (base + (top - base) * t) * CM))
    for k in range(n):
        t0, t1 = k / n, (k + 1) / n
        a = ring_pts(at(t0), (1.0 + 0.3 * t0) * CM, (1.0 + 0.3 * t0) * CM, 7, at(t0).z)
        b = ring_pts(at(t1), (1.0 + 0.3 * t1) * CM, (1.0 + 0.3 * t1) * CM, 7, at(t1).z)
        for j in range(7): face(P, [a[j], a[(j + 1) % 7], b[(j + 1) % 7], b[j]], wood if k % 3 else dark)
        if k == 0: face(P, list(reversed(a)), wood)
    # Knoten unter dem Schädel und drei geschnitzte Klauen, die ihn halten
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=2.6 * CM)
    for v in bm.verts: v.co.z *= 1.3; v.co += at(1.0)
    for f in bm.faces: face(P, [v.co.copy() for v in f.verts], wood)
    bm.free()
    # Schädel: Hirnschale, Schnauze zum Gegner (+X wie der Bogenrücken; figur.gd dreht +X nach vorn), zwei Augenhöhlen, die glimmen
    U = 1.5
    sk = at(1.0) + Vector((0, 0, 6.5 * U * CM))
    for c_, r_, col in ((sk, (5.6, 3.8, 3.9), bone), (sk + Vector((4.8 * U * CM, 0, -1.6 * U * CM)), (4.0, 2.5, 2.3), bone),
                        (sk + Vector((8.0 * U * CM, 0, -2.4 * U * CM)), (1.8, 1.7, 1.3), bone)):
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
        for v in bm.verts: v.co = Vector((v.co.x * r_[0] * U * CM, v.co.y * r_[1] * U * CM, v.co.z * r_[2] * U * CM)) + c_
        for f in bm.faces: face(P, [v.co.copy() for v in f.verts], col)
        bm.free()
    for sd in (-1, 1):
        # Höhle: dunkler Rand, darin der glimmende Punkt (Alpha 0)
        # Runde 2b (Prüfer 2a: zwei große grelle Glotzaugen, heller als die Augen des Schamanen): kleinere Glut tief in der Höhle
        # Runde 2c (Prüfer 2b: glimmt gar nicht mehr): etwas größer, weiter vorn
        for c_, r_, col in ((sk + Vector((3.9 * U * CM, sd * 2.1 * U * CM, 0.4 * U * CM)), 1.5 * U, lin(0x140C0A)),
                            (sk + Vector((4.4 * U * CM, sd * 2.1 * U * CM, 0.4 * U * CM)), 1.15 * U, GLOW + (0.0,))):
            bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=r_ * CM)
            for v in bm.verts: v.co += c_
            for f in bm.faces: face(P, [v.co.copy() for v in f.verts], col)
            bm.free()
        # Runde 1c (Prüfer 1b: Hörner und Federn „wie eine Eule auf dem Stock“): keine Hörner am Stabschädel
        # Runde 2 (Sokrates statt Chef, 362: kurze Hörner nach hinten): flach nach hinten, kaum zur Seite, nicht nach oben
        h0 = sk + Vector((-1.5 * CM, sd * 2.8 * CM, 1.6 * CM)) * U; h1 = sk + Vector((-7.0 * CM, sd * 3.6 * CM, 2.4 * CM)) * U
        dv = h1 - h0; q = dv.normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
        bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=6, radius1=1.3 * CM, radius2=0.25 * CM, depth=1.0)
        M4 = Matrix.Translation((h0 + h1) / 2) @ q @ Matrix.Diagonal((1, 1, dv.length, 1))
        for v in bm.verts: v.co = M4 @ v.co
        for f in bm.faces: face(P, [v.co.copy() for v in f.verts], dark)
        bm.free()
    # Federn und ein Knochen hängen an Schnüren unter dem Knoten
    for f_, (dx, dy, L, col) in enumerate(((-1.6, 1.2, 15.0, dark), (0.4, -1.8, 11.0, bone), (1.8, 1.4, 17.0, lin(0x3A2E2A)))):
        a_ = at(0.97) + Vector((dx * CM, dy * CM, 0)); b_ = a_ + Vector((dx * 0.5 * CM, dy * 0.5 * CM, -L * CM))
        w_ = (1.6 if col is not bone else 0.8) * CM
        side = Vector((dy, -dx, 0)).normalized() * w_
        face(P, [a_ - side * 0.3, a_ + side * 0.3, b_ + side, b_ - side], col)
        face(P, [a_ + side * 0.3, a_ - side * 0.3, b_ - side, b_ + side], col)

# 1587 (Chef 17.11., 16:35, Build 297, 1571: Zauberstab angelegt, an der Figur nicht zu sehen): Zauberstab und Magierstab nach Dress.kt
# staff() (auf 175 cm gebaut). Magierstab: knorriger Schaft, unter der Mitte gefasst (buttPart 1,45: 66 cm über, 96 cm unter der Faust),
# Knoten unter drei geschnitzten Klauen, die den Kristall halten; Zauberstab: kurzer Stab in Linie mit der Hand, Messingring, Kugel an
# der Spitze. Kristall und Kugel glimmen (Eckfarbe mit Alpha 0, toon.gdshader glut) im arkanen Blau von glowColour(). Holz heller als
# in Dress.kt (0x3E2A1C, 0x3A2618), sonst liest es sich wie der Schamanenstab Runde 1a als schwarzer Pfahl; der Zauberstab 28 statt
# 17,5 cm bis zur Spitze, Kugel größer: in Dress.kt 1,1 cm, im Kampfbild Pixelstaub (Regel des Kobold-Dolchs, 948 B)
ARKAN = lin(0x80C8FF)
def cone(P, a, b, r0, r1, col, seg=6):
    dv = b - a; q = dv.normalized().to_track_quat('Z', 'Y').to_matrix().to_4x4()
    bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r0, radius2=r1, depth=1.0)
    M4 = Matrix.Translation((a + b) / 2) @ q @ Matrix.Diagonal((1, 1, dv.length, 1))
    for v in bm.verts: v.co = M4 @ v.co
    for f in bm.faces: face(P, [v.co.copy() for v in f.verts], col)
    bm.free()
def blob(P, c, r, col, sub=1):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0)
    for v in bm.verts: v.co = Vector((v.co.x * r[0] * CM, v.co.y * r[1] * CM, v.co.z * r[2] * CM)) + c
    for f in bm.faces: face(P, [v.co.copy() for v in f.verts], col)
    bm.free()
def build_staff(P):
    wood, dark = lin(0x5C4230), lin(0x46321F)
    base, top, n = -96.0, 64.0, 9
    def at(t):   # knorrig wie Dress.kt: sin(t·17) zur Seite, cos(t·11) quer
        return Vector((0.7 * math.sin(t * 17.0) * CM, 0.5 * math.cos(t * 11.0) * CM, (base + (top - base) * t) * CM))
    for k in range(n):
        t0, t1 = k / n * 0.96, (k + 1) / n * 0.96
        a = ring_pts(at(t0), (1.5 + 0.35 * t0) * CM, (1.5 + 0.35 * t0) * CM, 7, at(t0).z)
        b = ring_pts(at(t1), (1.5 + 0.35 * t1) * CM, (1.5 + 0.35 * t1) * CM, 7, at(t1).z)
        for j in range(7): face(P, [a[j], a[(j + 1) % 7], b[(j + 1) % 7], b[j]], wood if k % 3 else dark)
        if k == 0: face(P, list(reversed(a)), dark)
    # Messingring unter dem Knoten (Gold ist der einzige Glanz), Lederwicklung an der Faust
    z = at(0.86).z / CM
    tube(P, z - 1.2, z + 1.2, 2.05, 2.05, BRASS, n=8)
    tube(P, -6, 6, 1.95, 1.95, LEATHER, n=8)
    blob(P, at(0.93), (2.5, 2.5, 3.2), wood)
    crystal = Vector((0, 0, (top + 2.6) * CM))
    for c in range(3):
        a_ = c * 2 * math.pi / 3; out = Vector((math.cos(a_), math.sin(a_), 0))
        cone(P, at(0.95), crystal + out * 2.4 * CM + Vector((0, 0, 2.4 * CM)), 0.75 * CM, 0.3 * CM, dark, 5)
    blob(P, crystal, (2.1, 2.1, 3.6), ARKAN + (0.0,))
def build_wand(P):
    wood = lin(0x4E3422)
    tube(P, -3, 25, 1.0, 0.65, wood, n=7)
    tube(P, 20.5, 22.5, 0.9, 0.9, BRASS, n=7)
    blob(P, Vector((0, 0, 26.6 * CM)), (1.35, 1.35, 1.5), ARKAN + (0.0,))

KINDS = {'dagger': build_dagger, 'wand': build_wand, 'staff': build_staff, 'shortsword': build_shortsword, 'longsword': build_longsword,
         'quarterstaff': build_quarterstaff, 'shield': build_shield, 'round_shield': build_round_shield,
         'scimitar': build_scimitar, 'handaxe': build_handaxe,
         # Goblins (MonsterKits rusty, crude): altes Eisen braun gefleckt, roher Schild aus grauen Brettern (Dress.kt)
         'scimitar-rost': build_scimitar, 'handaxe-rost': build_handaxe_gob, 'dagger-rost': build_dagger_gob, 'dagger-kobold': build_dagger_kobold,
         'round_shield-grob': build_crude_shield, 'shortbow': build_shortbow, 'staff-schamane': build_staff_shaman,
         'spear-rost': build_spear, 'greataxe-grak': build_greataxe,
         'longbow': build_longbow, 'quiver': build_quiver}   # 643 Garrick
# Runde 3 (Prüfer Goblin Runde 2: Klingen schwarz, nicht als Metall lesbar): Rost heller, Schneide blank geschliffen
# Runde 6 (Prüfer Goblin Runde 5: Klinge mit der Linie ganz schwarz, Rost kaum): Stahl heller, Schneide blanker, Rost als Flecken
ROST = dict(STEEL=lin(0x847A70), EDGE=lin(0xA8A49A), DARK=lin(0x3A3028), BRASS=lin(0x4E463C), LEATHER=lin(0x2A1E16), IRON=lin(0x4A3A30),
            RUST=lin(0x5A4430))
NEU = dict(STEEL=STEEL, EDGE=EDGE, DARK=DARK, BRASS=BRASS, LEATHER=LEATHER, IRON=IRON, RUST=None)
RUST = None

# Bretterschild der Goblins und Kobolde: fertige Datei mit eigenem Holzbild (Eigenbau), sie ersetzt
# build_crude_shield; Relief dazu godot/daten/relief/bretterschild_holz.bild. Der Pfad steht als ganze Zeichenkette hier, weil
# kauf_cache.py die Eingaben des Blocks im Text sucht
FERTIG = {'round_shield-grob': 'bretterschild/round_shield-grob.glb'}


def fertig(name):
    quelle = os.path.join(os.path.dirname(os.path.abspath(__file__)), FERTIG[name]); path = os.path.join(OUT, name + '.glb')
    shutil.copyfile(quelle, path)
    with open(path, 'rb') as f: b = f.read()
    j = json.loads(b[20:20 + struct.unpack('<I', b[12:16])[0]])
    tris = sum(j['accessors'][p['indices']]['count'] // 3 for m in j['meshes'] for p in m['primitives'])
    print('GLB', path, len(b), tris, 'Dreiecke')
    assert tris <= 800, name + ': mehr als 800 Dreiecke (Modellregel 7)'
    return dict(dreiecke=tris)


def export(name):
    if name in FERTIG: return fertig(name)
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    globals().update(ROST if name.endswith(('-rost', '-grob', '-kobold')) else NEU)
    P = Part(); KINDS[name](P)
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in P.V], [], P.F)
    ca = me.color_attributes.new('albedo', 'FLOAT_COLOR', 'CORNER')
    for poly in me.polygons:
        poly.use_smooth = name in ('shortbow', 'longbow', 'quiver')     # Späher Runde 3: Kanten des Bogens lasen sich als Streifen
        for li in poly.loop_indices:
            c = P.C[me.loops[li].vertex_index]; ca.data[li].color = (c[0], c[1], c[2], c[3] if len(c) > 3 else 1.0)   # Alpha 0: glimmt
    mat = bpy.data.materials.get('waffe') or bpy.data.materials.new('waffe')
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True)
    path = os.path.join(OUT, name + '.glb')
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True, export_vertex_color='ACTIVE', export_yup=True)
    tris = sum(len(f) - 2 for f in P.F)
    print('GLB', path, os.path.getsize(path), tris, 'Dreiecke')
    assert tris <= 800, name + ': mehr als 800 Dreiecke (Modellregel 7)'
    return dict(dreiecke=tris)

if __name__ == '__main__':
    names = [os.environ['WAFFE']] if os.environ.get('WAFFE') else list(KINDS)
    json.dump({n: export(n) for n in names}, open(os.path.join(OUT, 'waffen-info.json'), 'w'), indent=1)
