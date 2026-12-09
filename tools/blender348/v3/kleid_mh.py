# 2031 (Chef 25.11., 13:39: „MakeHuman nehmen und testen … Kutte/Robe als Alternative“): ein MakeHuman-Kleidungsstueck (.mhclo/.obj,
# auf dem Grundkoerper hm08) auf den Kaufkoerper (Universal Base Characters) als Schrankteil. Weg S der LISTE-QUELLEN.md „MakeHuman-
# Asset-Packs“; eigener Weg nach kauf_kleid.py (376.1), Quellkoerper hm08 statt held3:
#  (1) Kaufkoerper (held_<TRACHT>_<G>.bin: Leib_*, Kopf, Geruest) in die A-Haltung von hm08 drehen (Arme, Beine nach den hm08-Gelenken)
#  (2) hm08 je Knochen auf den gedrehten Kaufkoerper (Gelenke aus den Gruppen joint-* in base.obj), dann Restunterschied als Feld
#      (naechster Punkt der Kaufhaut, geglaettet ueber das hm08-Netz); Helfer (helper-skirt …) mit dem Feld der naechsten Koerperecke
#  (3) Stueck aus seiner .mhclo-Bindung an den angepassten hm08 (wie MakeHuman: drei Ecken, Gewichte, Versatz mal Massstab)
#  (4) wo der Kaufkoerper durchsticht, Stoff hinaus (RAND ueber der Haut); (5) Gewichte vom Kaufkoerper (naechste Flaeche, ueber das
#      Stueck geglaettet: der Rock folgt beiden Beinen); (6) zurueck in die Ruhelage (T-Haltung) mit diesen Gewichten
#  (7) ausduennen auf ZIEL_DREIECKE, Bild auf hoechstens 1024 px; Netz „Teil_<KENNUNG>“ am Geruest, Datei <ZIEL>/<datei>_<G>.glb
# Koerper unter dem Stoff: im Spiel ueber die Leib-Liste des Schrankteils (heldfigur.gd MH_SCHRANK), nicht hier.
# Aufruf: HELD=<held_KLOSTER_M.bin> HM08=<mpfb/data/3dobjs/base.obj> STUECKE=<a.mhclo>,<b.mhclo> G=M ZIEL=<ordner> [KENNUNG=MH_KUTTE]
#         [DATEI=mh_kutte] [ZIEL_DREIECKE=4000] bl/bin/python -I kleid_mh.py
# Danach Schritt 8 (2045): kleid_mh_umhang.py legt den Formschluessel unter_CLOAK an (Kutte unter dem Umhang).
import bpy, bmesh, os, sys
import numpy as np
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

HELD = os.environ['HELD']
HM08 = os.environ['HM08']
STUECKE = [s for s in os.environ['STUECKE'].split(',') if s]
G = os.environ.get('G', 'M')
ZIEL = os.environ.get('ZIEL', '.')
KENNUNG = os.environ.get('KENNUNG', 'MH_KUTTE')
DATEI = os.environ.get('DATEI', 'mh_kutte')
ZIEL_DREIECKE = int(os.environ.get('ZIEL_DREIECKE', '4000'))
BILD = int(os.environ.get('BILD', '1024'))
RAND = float(os.environ.get('RAND', '0.012'))      # Stoff mindestens so weit ueber der Kaufhaut (m)
# Kapuze ueber dem Kopf weiter (Voelker: Spitzohren, groesserer Kopf; kutte_haut_2031). Frau (Pruefer 18:08: Kinn vor der Kapuze im
# Hieb-Endbild, Frau Mensch und Halbling): 0,05 und KAPUZE_WEIT 1,24 (gemessen: 1,21/1,26/1,28 und 0,04/0,06/0,075 lassen je 1-5 Faelle offen)
RAND_KOPF = float(os.environ.get('RAND_KOPF', '0.02'))
RAND_HAND = float(os.environ.get('RAND_HAND', '0.02'))   # Aermel ueber der Hand weiter (groessere Haende von Zwerg und Orkbluetigen)
SIGMA = float(os.environ.get('SIGMA', '0.025'))   # Breite des Uebergangs zwischen den Gliedern beim Abbilden von hm08 (m)
FELD = float(os.environ.get('FELD', '1'))         # Anteil des Restfelds (naechster Punkt der Kaufhaut) an der Abbildung
LAGE = float(os.environ.get('LAGE', '0.008'))       # aeussere Lage nach dem Ausduennen mindestens so weit vom Hauptstueck (m)
NAH = float(os.environ.get('NAH', '0.05'))          # aeussere Lage (Kapuzenkragen, Guertel, Strick) naeher als das am Hauptstueck
GLATT = int(os.environ.get('GLATT', '12'))          # Glaettung der Gewichte ueber das Stueck (Schritte)
os.makedirs(ZIEL, exist_ok=True)


def mh(p):
    """obj in Ecken-Reihenfolge der Datei: Ecken (Blender-Lage, m: x, -z, y; MakeHuman dm), Flaechen, Gruppe je Flaeche"""
    V, F, FG, g = [], [], [], None
    for l in open(p, encoding='utf-8', errors='replace'):
        if l.startswith('v '): V.append([float(x) for x in l.split()[1:4]])
        elif l.startswith('g '): g = l.split()[1]
        elif l.startswith('f '): F.append([int(t.split('/')[0]) - 1 for t in l.split()[1:]]); FG.append(g)
    V = np.array(V) * 0.1
    return np.stack([V[:, 0], -V[:, 2], V[:, 1]], 1), F, FG


def mhclo(p):
    """Bindung je Ecke: (Ecken, Gewichte, Versatz in Blender-Lage, m), Massstab je Achse (a, b, Bezug) und obj-Datei"""
    refs, kopf, verts, d = [], {}, False, os.path.dirname(p)
    for l in open(p, encoding='utf-8', errors='replace'):
        s = l.split()
        if not s or s[0].startswith('#'): continue
        if verts:
            if len(s) == 9:
                i = [int(x) for x in s[:3]]; w = [float(x) for x in s[3:6]]; o = [float(x) for x in s[6:9]]
                refs.append((i, w, [o[0] * 0.1, -o[2] * 0.1, o[1] * 0.1]))
                continue
            if len(s) == 1 and s[0].lstrip('-').isdigit():
                refs.append(([int(s[0])] * 3, [1.0, 0.0, 0.0], [0.0, 0.0, 0.0])); continue
            verts = False
        if s[0] == 'verts': verts = True
        elif s[0] in ('x_scale', 'y_scale', 'z_scale'): kopf[s[0]] = (int(s[1]), int(s[2]), float(s[3]))
        elif s[0] in ('obj_file', 'material', 'name'): kopf[s[0]] = ' '.join(s[1:])
        elif s[0] == 'delete_verts': break
    return refs, kopf, d


# ---------------------------------------------------------------- 1. Kaufkoerper
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=HELD)
arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
_aug = [o for o in bpy.data.objects if o.type == 'MESH' and o.name.startswith('Eyes')]
AUGEN = (sum((_aug[0].matrix_world @ v.co for v in _aug[0].data.vertices), Vector()) / len(_aug[0].data.vertices)) if _aug else None   # haut_mh.py: Gesicht
AUGEN_LR = []   # haut_mh.py: Mitte jedes Auges
if _aug:
    _p = np.array([_aug[0].matrix_world @ v.co for v in _aug[0].data.vertices])
    AUGEN_LR = [_p[_p[:, 0] > 0].mean(0), _p[_p[:, 0] <= 0].mean(0)]
for o in [o for o in bpy.data.objects if o.type == 'MESH']:
    if not (o.name.startswith('Leib_') or 'Regular' in o.name): bpy.data.objects.remove(o)   # Leib und Kopf (RegularMale, Female_Regular)
koerper = [o for o in bpy.data.objects if o.type == 'MESH']
print('KOERPER', [o.name for o in koerper])
AW = arm.matrix_world.copy()


def gelenk(name):   # Kopf eines Knochens in Weltlage (gedreht)
    pb = arm.pose.bones[name]
    return AW @ pb.head


def knochen(*namen):
    for n in namen:
        if n in arm.pose.bones: return n
    raise KeyError(namen)


# hm08: Gelenke aus den Gruppen joint-* (Mitte der Gelenkwuerfel)
HV, HF, HFG = mh(HM08)
koerper_f = [f for f, g in zip(HF, HFG) if g == 'body']
koerper_e = sorted(set(i for f in koerper_f for i in f))


def hj(n):
    idx = sorted(set(i for f, g in zip(HF, HFG) if g == 'joint-' + n for i in f))
    return Vector(HV[idx].mean(0))


SEITEN = {'l': 'l', 'r': 'r'}
# Kette je Glied: Knochen des Kaufkoerpers, hm08-Gelenk am Kopf, hm08-Gelenk am Ende
KETTEN = []
for s in 'lr':
    KETTEN += [(knochen('upperarm_' + s), s + '-shoulder', s + '-elbow'), (knochen('lowerarm_' + s), s + '-elbow', s + '-hand'),
               (knochen('hand_' + s), s + '-hand', s + '-finger-3-1'),
               (knochen('thigh_' + s), s + '-upper-leg', s + '-knee'), (knochen('calf_' + s), s + '-knee', s + '-ankle'),
               (knochen('foot_' + s), s + '-ankle', s + '-toe-3-1')]
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode='POSE')
ROT = AW.to_3x3()
for kn, a, b in KETTEN:
    bpy.context.view_layer.update()
    pb = arm.pose.bones[kn]
    ziel = (ROT.inverted() @ (hj(b) - hj(a))).normalized()   # Richtung im Raum des Geruests
    cur = pb.matrix.copy()
    q = cur.to_3x3().col[1].normalized().rotation_difference(ziel)
    pb.matrix = Matrix.Translation(cur.translation) @ q.to_matrix().to_4x4() @ Matrix.Translation(-cur.translation) @ cur
bpy.context.view_layer.update()
bpy.ops.object.mode_set(mode='OBJECT')


def netz_welt(o):
    dg = bpy.context.evaluated_depsgraph_get()
    oe = o.evaluated_get(dg); me = oe.to_mesh()
    V = np.array([oe.matrix_world @ v.co for v in me.vertices])
    T = [list(p.vertices) for p in me.polygons]
    oe.to_mesh_clear()
    return V, T


KV, KT, KO = [], [], []   # gedrehter Kaufkoerper: Ecken, Dreiecke/Flaechen, (Objekt, Ecke)
for o in koerper:
    V, T = netz_welt(o)
    b = len(KV)
    KV += list(V); KT += [[b + i for i in t] for t in T]; KO += [(o, i) for i in range(len(V))]
KV = np.array(KV)
bvh = BVHTree.FromPolygons([Vector(v) for v in KV], KT)
KOPF_F = np.array(['Regular' in KO[t[0]][0].name for t in KT])   # Flaeche des Kopfnetzes
KOPF_ROH = KOPF_F.copy()
HAND_F = np.array([KO[t[0]][0].name == 'Leib_HAND' for t in KT])
print('KAUFKOERPER gedreht', len(KV), 'Ecken')

# ---------------------------------------------------------------- 2. hm08 auf den gedrehten Kaufkoerper
# Gelenke beider Koerper, Glieder als Strecken
PAARE = {'becken': ('pelvis', 'neck'), 'hals': ('neck', 'head')}
J_u, J_h = {}, {}
J_h['pelvis'] = hj('pelvis'); J_h['neck'] = hj('neck'); J_h['head'] = hj('head')
J_u['pelvis'] = gelenk(knochen('pelvis')); J_u['neck'] = gelenk(knochen('neck_01')); J_u['head'] = gelenk(knochen('Head'))
# 2045 (08.12.): der weite Rand um den Kopf gilt nur ueber dem Kopfgelenk; am Hals (gleiches Netz) schob er Kapuzenansatz und Kragen
# 4,5 cm hinaus, im Nacken lagen sie zerknuellt uebereinander
if os.environ.get('HALS_ENG', '1') == '1': KOPF_F = KOPF_F & np.array([KV[t].mean(0)[2] > J_u['head'].z - float(os.environ.get('HALS_AB', '0.05')) for t in KT])
kopf_oben_u = Vector((0, 0, KV[:, 2].max())); kopf_oben_h = Vector((0, 0, HV[koerper_e, 2].max()))
J_u['top'] = Vector((J_u['head'].x, J_u['head'].y, kopf_oben_u.z)); J_h['top'] = Vector((J_h['head'].x, J_h['head'].y, kopf_oben_h.z))
STRECKEN = [('pelvis', 'neck'), ('neck', 'head'), ('head', 'top')]
for kn, a, b in KETTEN:
    s = a[0]
    J_h[a] = hj(a); J_h[b] = hj(b)
    pb = arm.pose.bones[kn]
    J_u[a] = AW @ pb.head
    if b not in J_u: J_u[b] = AW @ pb.tail if not b.endswith(('finger-3-1', 'toe-3-1')) else None
    STRECKEN.append((a, b))
for s in 'lr':   # Ende von Hand und Fuss: Laenge wie hm08 mal Massstab des Gliedes davor
    for a, b, v in [(s + '-hand', s + '-finger-3-1', s + '-elbow'), (s + '-ankle', s + '-toe-3-1', s + '-knee')]:
        f = (J_u[a] - J_u[v]).length / (J_h[a] - J_h[v]).length
        d = (arm.matrix_world.to_3x3() @ arm.pose.bones[knochen(('hand_' if 'hand' in a else 'foot_') + s)].matrix.to_3x3().col[1]).normalized()
        J_u[b] = J_u[a] + d * (J_h[b] - J_h[a]).length * f
    STRECKEN += [('neck', s + '-shoulder'), ('pelvis', s + '-upper-leg')]
    J_h[s + '-shoulder'] = hj(s + '-shoulder'); J_h[s + '-upper-leg'] = hj(s + '-upper-leg')


def strecke_T(a, b):
    """Abbildung der hm08-Strecke a-b auf die des Kaufkoerpers: verschieben, drehen, laengs strecken"""
    ha, hb, ua, ub = J_h[a], J_h[b], J_u[a], J_u[b]
    dh, du = hb - ha, ub - ua
    q = dh.normalized().rotation_difference(du.normalized()).to_matrix()
    f = du.length / max(dh.length, 1e-6)
    e = dh.normalized()
    S = Matrix.Identity(3) + (f - 1) * Matrix([[e.x * e.x, e.x * e.y, e.x * e.z], [e.y * e.x, e.y * e.y, e.y * e.z], [e.z * e.x, e.z * e.y, e.z * e.z]])
    A = q @ S
    return np.array(A), np.array(ua - A @ ha), np.array(ha), np.array(hb)


TS = [strecke_T(a, b) for a, b in STRECKEN]


def abbilden(P):
    D = []
    for A, t, ha, hb in TS:
        e = hb - ha; L2 = max(e @ e, 1e-9)
        u = np.clip(((P - ha) @ e) / L2, 0, 1)
        D.append(np.linalg.norm(P - (ha + u[:, None] * e), axis=1))
    D = np.array(D)                      # Strecken x Ecken
    W = np.exp(-((D - D.min(0)) / SIGMA) ** 2)
    W /= W.sum(0)
    out = np.zeros_like(P)
    for k, (A, t, _, _) in enumerate(TS): out += W[k][:, None] * (P @ A.T + t)
    return out


HV1 = abbilden(HV)
# Restunterschied als Feld: naechster Punkt der Kaufhaut (Normale passt), geglaettet ueber das hm08-Netz
nb = [set() for _ in range(len(HV))]
for f in koerper_f:
    for i in range(len(f)):
        nb[f[i]].add(f[i - 1]); nb[f[i]].add(f[(i + 1) % len(f)])
me = bpy.data.meshes.new('hm08'); me.from_pydata([tuple(v) for v in HV1], [], koerper_f); me.update()
HN = np.array([v.normal for v in me.vertices])
D0 = np.zeros_like(HV1); C = np.zeros(len(HV1))
for i in koerper_e:
    co, n, _, _ = bvh.find_nearest(Vector(HV1[i]))
    if co is None: continue
    if n.dot(Vector(HN[i])) > 0.3 and (co - Vector(HV1[i])).length < 0.15:
        D0[i] = np.array(co - Vector(HV1[i])); C[i] = 1.0
D = D0.copy()
ke = np.array(koerper_e)
for _ in range(40):
    M = np.array([D[list(nb[i])].mean(0) if nb[i] else D[i] for i in ke])
    D[ke] = (C[ke, None] * D0[ke] + 2.0 * M) / (C[ke, None] + 2.0)
D *= FELD
HV2 = HV1.copy(); HV2[ke] += D[ke]
# Helfer (Rock, Strumpfhose …) mit dem Feld der naechsten Koerperecke
kd = KDTree(len(ke))
for j, i in enumerate(ke): kd.insert(Vector(HV1[i]), j)
kd.balance()
helfer = np.setdiff1d(np.arange(len(HV)), ke)
for i in helfer:
    _, j, _ = kd.find(Vector(HV1[i]))
    HV2[i] = HV1[i] + D[ke[j]]
print('HM08 angepasst', len(ke), 'Koerperecken, Feld mittel %.3f m' % np.linalg.norm(D[ke], axis=1).mean())

# ---------------------------------------------------------------- 3. Stuecke aus der Bindung
teile = []
for p in STUECKE:
    refs, kopf, d = mhclo(p)
    bpy.ops.wm.obj_import(filepath=os.path.join(d, kopf['obj_file']))
    o = bpy.context.selected_objects[0]
    o.matrix_world = Matrix.Identity(4)   # der Import dreht das Objekt (y oben); die Ecken setzen wir selbst in Blender-Lage
    if len(o.data.vertices) != len(refs): sys.exit('ECKEN %s: obj %d, mhclo %d' % (p, len(o.data.vertices), len(refs)))
    sk = {}
    for ax, k in [(0, 'x_scale'), (2, 'y_scale'), (1, 'z_scale')]:   # MakeHuman x, y, z = Blender x, z, -y
        a, b, _ = kopf[k]
        sk[ax] = abs(HV2[a, ax] - HV2[b, ax]) / max(abs(HV[a, ax] - HV[b, ax]), 1e-6)
    P = np.zeros((len(refs), 3))
    for n, (i, w, off) in enumerate(refs):
        P[n] = w[0] * HV2[i[0]] + w[1] * HV2[i[1]] + w[2] * HV2[i[2]] + np.array([off[0] * sk[0], off[1] * sk[1], off[2] * sk[2]])
    o.data.vertices.foreach_set('co', P.ravel()); o.data.update()
    o.name = os.path.basename(p)[:-6]
    # Material aus der .mhmat: nur das Farbbild (diffuseTexture); Normalbild und Glanz nicht (Signatur: kein Glanz an Stoff)
    bild = None
    for l in open(os.path.join(d, kopf['material']), encoding='utf-8', errors='replace'):
        if l.startswith('diffuseTexture'): bild = os.path.join(d, l.split(None, 1)[1].strip())
    mat = bpy.data.materials.get(kopf['material']) or bpy.data.materials.new(kopf['material'])
    if not mat.node_tree or 'Bild' not in mat.node_tree.nodes:
        mat.use_nodes = True
        tx = mat.node_tree.nodes.new('ShaderNodeTexImage'); tx.name = 'Bild'; tx.image = bpy.data.images.load(bild)
        mat.node_tree.links.new(tx.outputs['Color'], mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
    o.data.materials.clear(); o.data.materials.append(mat)
    teile.append((o, kopf))
    print('STUECK', o.name, len(refs), 'Ecken', len(o.data.polygons), 'Flaechen', kopf.get('material'))
# zu einem Netz
bpy.ops.object.select_all(action='DESELECT')
for o, _ in teile: o.select_set(True)
bpy.context.view_layer.objects.active = teile[0][0]
if len(teile) > 1: bpy.ops.object.join()
kl = bpy.context.view_layer.objects.active
kl.name = 'Teil_' + KENNUNG; kl.data.name = 'Teil_' + KENNUNG
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
# doppelte Ecken an Naehten (Kapuze an Robe nicht: getrennte Stuecke) zusammen, damit das Ausduennen nicht aufreisst
bm = bmesh.new(); bm.from_mesh(kl.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0005)
bm.to_mesh(kl.data); bm.free()


# ---------------------------------------------------------------- 3b. Futter weg (2045, 08.12.)
# Die Kapuze ist ein geschlossener Sack mit zwei Waenden (Aussenseite und Futter, 8 mm auseinander; Kutte, Kragen, Aermel sind
# einwandig mit umgelegtem Saum). Nach dem Ausduennen stach das Futter durch die Aussenseite (Zacken an der Kapuze). Nur Stuecke ohne offenen Rand. Der Spiel-Shader zeichnet beide Seiten
# (toon.gdshader cull_disabled), das Futter ist also ueberfluessig: je Flaeche die Gegenwand (Strahl gegen die Normale bis DICK, gleiches
# Stueck, entgegengesetzte Normale) suchen; die Flaeche, die naeher an der Koerperachse liegt als ihre Gegenwand, ist Futter und faellt weg.
# Kleine Stuecke (Strick, Guertel: unter KLEIN Ecken) bleiben ganz.
DICK = float(os.environ.get('DICK', '0.03'))
KLEIN = int(os.environ.get('KLEIN', '400'))
ACHSEN = [(np.array(J_u[a]), np.array(J_u[b])) for a, b in STRECKEN]


def achs_abstand(p):
    p = np.array(p); d = 9.0
    for a, b in ACHSEN:
        e = b - a; u = min(1.0, max(0.0, float((p - a) @ e) / max(float(e @ e), 1e-9)))
        d = min(d, float(np.linalg.norm(p - (a + u * e))))
    return d


def inseln(bm):
    """Stueck je Ecke (zusammenhaengend), Anzahl Ecken je Stueck"""
    ins = {}; k = 0
    for v0 in bm.verts:
        if v0.index in ins: continue
        st = [v0]; ins[v0.index] = k
        while st:
            v = st.pop()
            for e in v.link_edges:
                o = e.other_vert(v)
                if o.index not in ins: ins[o.index] = k; st.append(o)
        k += 1
    return ins, np.bincount(np.array([ins[i] for i in range(len(bm.verts))]), minlength=k)


bm = bmesh.new(); bm.from_mesh(kl.data); bm.verts.ensure_lookup_table(); bm.faces.ensure_lookup_table(); bm.normal_update()
ins, gross = inseln(bm)
bv_k = BVHTree.FromBMesh(bm)
ZU = {a: not any(v.is_boundary for v in bm.verts if ins[v.index] == a) for a in range(len(gross))}   # Stueck ohne offenen Rand
weg = []
stat = {}
seite = {}   # Flaeche -> 1 aussen, -1 Futter
for f in bm.faces:
    a = ins[f.verts[0].index]
    st_ = stat.setdefault(a, [0, 0, 0, []]); st_[0] += 1
    if gross[a] < KLEIN or not ZU[a]: continue
    c = f.calc_center_median(); n = f.normal
    loc, hn, fi, dist = bv_k.ray_cast(c - n * 0.0003, -n, DICK)
    if loc is None or ins[bm.faces[fi].verts[0].index] != a or hn.dot(n) > -0.3: continue
    st_[1] += 1; st_[3].append(dist)
    seite[f.index] = -1 if achs_abstand(c) < achs_abstand(loc) else 1
# Flaechen ohne Gegenwand im Strahl: Seite der Nachbarn (ueber die Kanten, in Wellen); der Wulst am Rand bleibt aussen
welle = [f for f in bm.faces if f.index in seite]
while welle:
    naechste = []
    for f in welle:
        for e in f.edges:
            for g in e.link_faces:
                if g.index not in seite and ZU[ins[g.verts[0].index]] and g.normal.dot(f.normal) > 0.5:
                    seite[g.index] = seite[f.index]; naechste.append(g)
    welle = naechste
for f in bm.faces:
    if seite.get(f.index, 1) < 0: weg.append(f); stat[ins[f.verts[0].index]][2] += 1
# Umgelegter Saum der offenen Stuecke (Kragen, Aermel, Kutte unten): die innere Lage (Gegenwand binnen SAUM, naeher an der Achse) faellt
# ebenso weg; nach dem Ausduennen stach sie als dunkle Zacken durch den Saum
SAUM = float(os.environ.get('SAUM', '0.012'))
n_saum = 0
for f in bm.faces:
    a = ins[f.verts[0].index]
    if gross[a] < KLEIN or ZU[a] or SAUM <= 0: continue
    c = f.calc_center_median(); n = f.normal
    loc, hn, fi, dist = bv_k.ray_cast(c - n * 0.0003, -n, SAUM)
    if loc is None or ins[bm.faces[fi].verts[0].index] != a or hn.dot(n) > -0.5: continue
    if achs_abstand(c) < achs_abstand(loc): weg.append(f); n_saum += 1
print('SAUM INNEN WEG', n_saum)
for a in stat: print('FUTTERSTUECK', a, 'Ecken', int(gross[a]), 'Flaechen', stat[a][0], 'mit Gegenwand', stat[a][1], 'Futter', stat[a][2], 'Abstand Mittel %.4f' % (float(np.median(stat[a][3])) if stat[a][3] else 0), 'Rand', sum(1 for v in bm.verts if ins[v.index] == a and v.is_boundary))
print('FUTTER WEG', len(weg), 'von', len(bm.faces), 'Flaechen; Stuecke', sorted(gross.tolist(), reverse=True))
bmesh.ops.delete(bm, geom=weg, context='FACES')
bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
bm.verts.ensure_lookup_table(); bm.verts.index_update()
ins, gross = inseln(bm)   # Reste (Fetzen unter FETZEN Ecken) weg
FETZEN = int(os.environ.get('FETZEN', '100'))
fetzen = [v for v in bm.verts if gross[ins[v.index]] < FETZEN]
print('FETZEN WEG', len(fetzen), 'Ecken; Stuecke', sorted(gross.tolist(), reverse=True)[:12])
bmesh.ops.delete(bm, geom=fetzen, context='VERTS')
bm.to_mesh(kl.data); bm.free(); kl.data.update()


# ---------------------------------------------------------------- 4. Durchstich hinaus
def hinaus(o, rand, runden=4, bvh=None):
    bvh = bvh or BVH0
    n_weg = 0
    for r in range(runden):
        V = np.array([v.co for v in o.data.vertices]); K = np.zeros_like(V); hit = np.zeros(len(V), bool)
        for i, v in enumerate(V):
            co, n, fi, _ = bvh.find_nearest(Vector(v))
            if co is None: continue
            t = (Vector(v) - co).dot(n)
            r_ = RAND_KOPF if KOPF_F[fi] else RAND_HAND if HAND_F[fi] else rand
            if t < r_ and (Vector(v) - co).length < 0.25:
                K[i] = np.array(n * (r_ - t)); hit[i] = True
        if r == 0: n_weg = int(hit.sum())
        if not hit.any(): break
        # Verschiebung ueber die Nachbarn verteilen (keine Falten an der Grenze)
        bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
        K2 = K.copy()
        for _ in range(2):
            K3 = K2.copy()
            for v in bm.verts:
                ns = [e.other_vert(v).index for e in v.link_edges]
                if ns:
                    m = K2[ns].mean(0)
                    if np.linalg.norm(m) > np.linalg.norm(K3[v.index]): K3[v.index] = 0.5 * (K3[v.index] + m) if not hit[v.index] else K3[v.index]
            K2 = K3
        bm.free()
        o.data.vertices.foreach_set('co', (V + K2).ravel()); o.data.update()
    return n_weg


BVH0 = bvh
print('HINAUS', hinaus(kl, RAND), 'Ecken im Koerper (erste Runde)')

# ---------------------------------------------------------------- 4b. Verdecktes weg (2045, 08.12.)
# Was ganz unter einem anderen Stueck liegt (Kutte unter dem Schulterkragen, Aermelansatz, Kragen unter der Kapuze), sieht niemand,
# sticht aber in Bewegung durch (durchstich_1631 am Hals und an den Schultern). Ecke verdeckt: Strahl entlang der Normale trifft binnen
# DECK ein anderes grosses Stueck von innen, weiter als DECK_RAND von dessen offenem Rand. Flaechen nur aus verdeckten Ecken fallen weg.
DECK = float(os.environ.get('DECK', '0.10'))
DECK_RAND = float(os.environ.get('DECK_RAND', '0.02'))
bm = bmesh.new(); bm.from_mesh(kl.data); bm.verts.ensure_lookup_table(); bm.faces.ensure_lookup_table(); bm.normal_update()
ins, gross = inseln(bm)
bv_k = BVHTree.FromBMesh(bm)
rand_kd = {}
for a in range(len(gross)):
    rv = [v for v in bm.verts if ins[v.index] == a and v.is_boundary]
    t = KDTree(max(len(rv), 1))
    for j, v in enumerate(rv): t.insert(v.co, j)
    t.balance(); rand_kd[a] = (t, len(rv))
verdeckt = set(); DST = {}
for v in bm.verts:
    a = ins[v.index]
    if gross[a] < KLEIN: continue
    von = v.co + v.normal * 0.001; rest_ = DECK; loc = None
    for _ in range(4):   # durch eigene Falten und umgelegte Saeume (Innenseite) hindurch bis zur ersten Wand eines anderen Stuecks von innen
        loc, hn, fi, dist = bv_k.ray_cast(von, v.normal, rest_)
        if loc is None: break
        b = ins[bm.faces[fi].verts[0].index]
        if b != a and gross[b] >= KLEIN and hn.dot(v.normal) > 0: break
        von = loc + v.normal * 0.0005; rest_ -= dist + 0.0005; loc = None
        if rest_ <= 0: break
    if loc is None: continue
    k_ = (int(gross[a]), int(gross[b])); dstat = DST.setdefault(k_, [0, 0, 0, 0]); dstat[0] += 1
    if hn.dot(v.normal) <= 0: dstat[1] += 1; continue
    t, nr = rand_kd[b]
    if nr and t.find(loc)[2] < DECK_RAND: dstat[2] += 1; continue
    dstat[3] += 1
    verdeckt.add(v.index)
weg = [f for f in bm.faces if all(x.index in verdeckt for x in f.verts)]
print('VERDECKT je Paar (unten, oben): Treffer, Aussenseite, am Rand, verdeckt', DST)
print('VERDECKT WEG', len(weg), 'von', len(bm.faces), 'Flaechen,', len(verdeckt), 'Ecken')
bmesh.ops.delete(bm, geom=weg, context='FACES')
bm.to_mesh(kl.data); bm.free(); kl.data.update()

if os.environ.get('DUMP'):   # Pruefhilfe: Netz in der A-Haltung (Ecken, Dreiecke, Stueck je Dreieck) und Kaufkoerper als .npz
    bm = bmesh.new(); bm.from_mesh(kl.data); bmesh.ops.triangulate(bm, faces=bm.faces); bm.verts.ensure_lookup_table()
    ins, gross = inseln(bm)
    np.savez(os.environ['DUMP'], V=np.array([v.co for v in bm.verts]), T=np.array([[v.index for v in f.verts] for f in bm.faces]),
             I=np.array([ins[f.verts[0].index] for f in bm.faces]), G=gross, KV=KV, KT=np.array([t[:3] for t in KT]))
    bm.free()

# ---------------------------------------------------------------- 5. Gewichte vom Kaufkoerper
knamen = [b.name for b in arm.data.bones]
KW = np.zeros((len(KV), len(knamen)))
for k, (o, i) in enumerate(KO):
    gi = {g.index: g.name for g in o.vertex_groups}
    for e in o.data.vertices[i].groups:
        n = gi.get(e.group)
        if n in knamen: KW[k, knamen.index(n)] += e.weight
KW /= np.maximum(KW.sum(1, keepdims=True), 1e-9)
V = np.array([v.co for v in kl.data.vertices])
W = np.zeros((len(V), len(knamen)))
for i, v in enumerate(V):
    co, n, fi, _ = bvh.find_nearest(Vector(v))
    t = KT[fi]
    P = KV[t]; dd = np.linalg.norm(P - np.array(co), axis=1); w = 1 / np.maximum(dd, 1e-5); w /= w.sum()
    W[i] = w @ KW[t]
bm = bmesh.new(); bm.from_mesh(kl.data); bm.verts.ensure_lookup_table()
NB = [[e.other_vert(v).index for e in v.link_edges] for v in bm.verts]
bm.free()
# Lagen (zusammenhaengende Stuecke): das groesste (Kutte) nimmt die Gewichte vom Koerper, die anderen (Kapuzenkragen ueber den
# Schultern, Guertel, Strick) dort, wo sie naeher als NAH am Hauptstueck liegen, die des Hauptstuecks darunter: beide Lagen bewegen
# sich gleich und tauschen in Bewegung nicht (Pruefung kutte_haut_2031: Kutte vor dem Kragen an der Schulter, Guertel durch die Kutte)
insel = -np.ones(len(V), int); k = 0
for s0 in range(len(V)):
    if insel[s0] >= 0: continue
    st = [s0]; insel[s0] = k
    while st:
        i = st.pop()
        for j in NB[i]:
            if insel[j] < 0: insel[j] = k; st.append(j)
    k += 1
haupt = np.bincount(insel).argmax()
hk = KDTree(int((insel == haupt).sum()))
hi = np.nonzero(insel == haupt)[0]
for j, i in enumerate(hi): hk.insert(Vector(V[i]), j)
hk.balance()
aussen = 0
for i in np.nonzero(insel != haupt)[0]:
    _, j, d = hk.find(Vector(V[i]))
    if d < NAH: W[i] = W[hi[j]]; aussen += 1
print('LAGEN', k, 'Stuecke, Hauptstueck', len(hi), 'Ecken; aussen am Hauptstueck', aussen)
for _ in range(GLATT):
    W = 0.5 * W + 0.5 * np.array([W[n].mean(0) if n else W[i] for i, n in enumerate(NB)])
# 2045 (08.12.): Rock und Kapuze zogen Dreiecke lang (durchstich_1631 „Zug“: Rock 0,1-0,6 m zwischen den Beinen, Kapuze am Hals).
# Rock (alles unter der Hueftlinie ausser den Aermeln): Gewichte nach der Lage statt von der naechsten Beinflaeche: links/rechts weich
# ueber ROCK_BREIT, Oberschenkel -> Unterschenkel weich ums Knie, dazu ROCK_BECKEN Anteil Becken (die Beine darunter sind ausgeblendet,
# der Rock haengt und schwingt mit, statt an jedem Bein zu kleben). Kapuze (Stueck mit der hoechsten Ecke): KAPUZE_GLATT weitere Schritte.
ROCK_BREIT = float(os.environ.get('ROCK_BREIT', '0.35'))
ROCK_BECKEN = float(os.environ.get('ROCK_BECKEN', '0.6'))
ROCK_MITTE = float(os.environ.get('ROCK_MITTE', '0.6'))
ROCK_KNIE = float(os.environ.get('ROCK_KNIE', '0.5'))   # Hoehe, ueber die Ober- in Unterschenkel uebergeht
ROCK_BECKEN_BIS = float(os.environ.get('ROCK_BECKEN_BIS', '0.2'))
KAPUZE_GLATT = int(os.environ.get('KAPUZE_GLATT', '30'))


def weich(x): x = np.clip(x, 0.0, 1.0); return x * x * (3 - 2 * x)


if ROCK_BREIT > 0:
    zh = float(J_u['l-upper-leg'].z); zk = float(J_u['l-knee'].z); sl = 1.0 if J_u['l-upper-leg'].x > 0 else -1.0
    arm_k = [j for j, n in enumerate(knamen) if any(t in n for t in ('arm', 'hand', 'clavicle', 'index', 'middle', 'ring', 'pinky', 'thumb'))]
    bi = {n: knamen.index(knochen(n)) for n in ('pelvis', 'thigh_l', 'thigh_r', 'calf_l', 'calf_r')}
    n_rock = 0
    for i in range(len(V)):
        k = float(weich((zh - V[i, 2]) / 0.10))
        if k <= 0 or W[i, arm_k].sum() > 0.5: continue
        li = float(weich(0.5 + 0.5 * sl * V[i, 0] / ROCK_BREIT))
        un = float(weich(0.5 + (zk - V[i, 2]) / ROCK_KNIE))
        A = np.zeros(len(knamen))
        # Becken nur bis ROCK_BECKEN_BIS ueber dem Boden (weich): der Saum haengt ganz an den Beinen, sonst reicht er am Zwerg (kurze Beine) 24 cm unter den Boden (voelker_431)
        be = ROCK_BECKEN * (1.0 - float(weich((zh - V[i, 2]) / max(zh - ROCK_BECKEN_BIS, 1e-3))))
        A[bi['pelvis']] = be
        # ROCK_MITTE: Anteil, der dem Mittel beider Beine folgt (Drehen und Spreizen der Beine heben sich darin auf, die Laenge der Beine bleibt)
        li = ROCK_MITTE * 0.5 + (1 - ROCK_MITTE) * li
        for seite_, anteil in (('l', li), ('r', 1 - li)):
            A[bi['thigh_' + seite_]] += (1 - be) * anteil * (1 - un)
            A[bi['calf_' + seite_]] += (1 - be) * anteil * un
        W[i] = (1 - k) * W[i] + k * A; n_rock += 1
    print('ROCK', n_rock, 'Ecken nach Lage gewichtet')
kap_i = np.nonzero(insel == insel[int(np.argmax(V[:, 2]))])[0]
for _ in range(KAPUZE_GLATT):
    W[kap_i] = 0.5 * W[kap_i] + 0.5 * np.array([W[NB[i]].mean(0) if NB[i] else W[i] for i in kap_i])
# Kapuze nach der Hoehe: ueber dem Hals ganz am Kopf, der Ansatz auf den Schultern an Rumpf und Schultern (ohne Kopf und Hals), dazwischen
# weich ueber KAPUZE_BAND: der Ansatz bewegt sich wie Kragen und Umhang darunter (sonst drehte er mit dem Kopf und die Spangen des
# Umhangs stachen durch), und kein Dreieck wird am Hals lang gezogen
KAPUZE_BAND = float(os.environ.get('KAPUZE_BAND', '0'))
if KAPUZE_BAND > 0:
    zn = float(J_u['neck'].z); ik = knamen.index(knochen('Head')); ih = knamen.index(knochen('neck_01'))
    for i in kap_i:
        t = float(weich((V[i, 2] - (zn - 0.02)) / KAPUZE_BAND))
        u = W[i].copy(); u[ik] = 0.0; u[ih] = 0.0
        if u.sum() < 1e-6: u = np.zeros(len(knamen)); u[knamen.index(knochen('spine_03'))] = 1.0
        u /= u.sum()
        K = np.zeros(len(knamen)); K[ik] = 1.0
        W[i] = t * K + (1 - t) * u
# 2045 (09.12.): nach Rock und Kapuze noch einmal: Guertel und Strick wie das Hauptstueck darunter (der Rock ist jetzt anders gewichtet,
# durchstich_1631: Kutte durch den Guertel 12); und wo ein Stueck ein anderes deckt (Aermelansatz ueber dem Kragenrand, Strahl entlang
# der Normale bis MIT_WEIT), nimmt die gedeckte Ecke die Gewichte der Stelle darueber: beide bewegen sich gleich
ist_kap = np.zeros(len(V), bool); ist_kap[kap_i] = True
# Kutte, Kragen und Aermel folgen dem Kopf nicht (nur die Kapuze): Kopfanteil an den Hals, sonst zieht das Kopfdrehen den Kragen am Hals lang
KRAGEN_HALS = float(os.environ.get('KRAGEN_HALS', '0'))
ik_ = knamen.index(knochen('Head')); n_kopf = 0
for i in np.nonzero(~ist_kap & (W[:, ik_] > 0))[0]:
    W[i, knamen.index(knochen('neck_01'))] += KRAGEN_HALS * W[i, ik_]; W[i, ik_] *= 1 - KRAGEN_HALS; n_kopf += 1   # der Anteil geht an den Hals
n_g = 0
z_guertel = float(J_u['l-upper-leg'].z) + float(os.environ.get('MIT_HOCH', '0.15'))   # nur Guertel und Strick, nicht der Kragen
# nie die Aermel (achsel_1515: ein Aermelsaum mit Rumpfgewichten spannt Dreiecke vom Unterarm zum Rumpf)
arm_k2 = [j for j, n in enumerate(knamen) if any(t in n for t in ('arm', 'hand', 'index', 'middle', 'ring', 'pinky', 'thumb'))]   # ohne Schluesselbein: der Kragen auf der Schulter ist kein Aermel
# Aermel = ganzes Stueck, das im Mittel am Arm haengt (je Stueck, nicht je Ecke: der Kragen bleibt, wie er war)
arm_insel = {a_ for a_ in set(insel.tolist()) if a_ != haupt and W[insel == a_][:, arm_k2].sum(1).mean() > 0.5}
am_arm = np.array([a_ in arm_insel for a_ in insel])
print('AERMEL', len(arm_insel), 'Stuecke,', int(am_arm.sum()), 'Ecken')
hand_k = [j for j, n in enumerate(knamen) if any(t in n for t in ('lowerarm', 'hand', 'index', 'middle', 'ring', 'pinky', 'thumb'))]
for i in np.nonzero((insel != haupt) & ~ist_kap & ~am_arm & (V[:, 2] < z_guertel))[0]:
    _, j, d = hk.find(Vector(V[i]))
    if d < float(os.environ.get('NAH_GUERTEL', '0.10')): W[i] = W[hi[j]]; n_g += 1
MIT_WEIT = float(os.environ.get('MIT_WEIT', '0.03'))
n_m = 0
if MIT_WEIT > 0:
    kl.data.update()
    VN = [v.normal.copy() for v in kl.data.vertices]
    FT = [list(p_.vertices) for p_ in kl.data.polygons]
    neben = [t for t in FT if not ist_kap[t[0]]]   # auch das Hauptstueck (Kragen ueber dem Ruecken)
    bn = BVHTree.FromPolygons([Vector(v) for v in V], neben)
    W2 = W.copy(); fest = set()
    for i in np.nonzero((insel != haupt) & ~ist_kap)[0]:
        loc, hn, fi, dist = bn.ray_cast(Vector(V[i]) + VN[i] * 0.001, VN[i], MIT_WEIT)
        if loc is None or insel[neben[fi][0]] == insel[i]: continue
        if am_arm[i] and W[neben[fi]][:, arm_k2].sum(1).mean() < 0.5: continue   # Aermel nimmt keine Rumpfgewichte
        t = neben[fi]; dd = np.linalg.norm(V[t] - np.array(loc), axis=1); w = 1 / np.maximum(dd, 1e-5); w /= w.sum()
        wn = w @ W[t]
        if not am_arm[i]:   # Kragen unter dem weiten Aermel: nie Unterarm oder Hand (achsel_1515: Dreiecke vom Unterarm zum Rumpf)
            wn[hand_k] = 0.0
            if wn.sum() < 0.3: continue
            wn /= wn.sum()
        W2[i] = wn; n_m += 1; fest.add(int(i))
    W = W2
    # Uebergang: MIT_RING Reihen um die gedeckten Ecken weich angleichen (sonst zieht die Kante zwischen beiden Gewichten Dreiecke lang)
    reihe = {i: 0 for i in fest}; rand_ = list(fest)
    for r in range(1, int(os.environ.get('MIT_RING', '6')) + 1):
        neu_ = []
        for i in rand_:
            for j in NB[i]:
                if j not in reihe: reihe[j] = r; neu_.append(j)
        rand_ = neu_
    frei = [i for i in reihe if reihe[i] > 0 and not am_arm[i]]   # Aermel nicht mitglaetten: sonst wandert Unterarm in die Achsel (achsel_1515)
    for _ in range(int(os.environ.get('MIT_GLATT', '40'))):
        if not frei: break
        W[frei] = np.array([W[NB[i]].mean(0) for i in frei])
print('MIT: am Hauptstueck', n_g, '; unter einem anderen Stueck', n_m)
W[W < 0.02] = 0
W /= np.maximum(W.sum(1, keepdims=True), 1e-9)

# ---------------------------------------------------------------- 6. zurueck in die Ruhelage
PM = np.array([np.array(AW @ arm.pose.bones[n].matrix @ arm.data.bones[n].matrix_local.inverted() @ AW.inverted()) for n in knamen])
Vh = np.c_[V, np.ones(len(V))]
R = np.zeros_like(V)
for i in range(len(V)):
    M = np.tensordot(W[i], PM, 1)
    R[i] = (np.linalg.inv(M) @ Vh[i])[:3]
kl.data.vertices.foreach_set('co', R.ravel()); kl.data.update()
for pb in arm.pose.bones: pb.matrix_basis = Matrix.Identity(4)
bpy.context.view_layer.update()
for j, n in enumerate(knamen):
    idx = np.nonzero(W[:, j])[0]
    if len(idx) == 0: continue
    vg = kl.vertex_groups.new(name=n)
    for i in idx: vg.add([int(i)], float(W[i, j]), 'REPLACE')

# ---------------------------------------------------------------- 7. ausduennen, Bild
vorher = sum(len(p.vertices) - 2 for p in kl.data.polygons)
# Hauptstueck vor dem Ausduennen: Bezug, auf welcher Seite die anderen Lagen liegen
R0 = np.array([v.co for v in kl.data.vertices])
bvh_h0 = BVHTree.FromPolygons([Vector(v) for v in R0], [list(p.vertices) for p in kl.data.polygons if insel[p.vertices[0]] == haupt])
bpy.ops.object.select_all(action='DESELECT'); kl.select_set(True); bpy.context.view_layer.objects.active = kl
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode='OBJECT')
dec = kl.modifiers.new('aus', 'DECIMATE'); dec.ratio = min(1.0, ZIEL_DREIECKE / max(vorher, 1)); dec.use_collapse_triangulate = True
bpy.ops.object.modifier_apply(modifier=dec.name)

# 7b. Lagen nach dem Ausduennen wieder auseinander (Pruefung kutte_haut_2031: Guertel und Strick lagen nach dem Ausduennen in der Kutte):
# jede Ecke der anderen Stuecke bleibt auf ihrer Seite des Hauptstuecks (Seite gegen das Hauptstueck vor dem Ausduennen) und mindestens LAGE davon
bm = bmesh.new(); bm.from_mesh(kl.data); bm.verts.ensure_lookup_table()
NB2 = [[e.other_vert(v).index for e in v.link_edges] for v in bm.verts]
bm.free()
V2 = np.array([v.co for v in kl.data.vertices])
ins2 = -np.ones(len(V2), int); k = 0
for s0 in range(len(V2)):
    if ins2[s0] >= 0: continue
    st = [s0]; ins2[s0] = k
    while st:
        i = st.pop()
        for j in NB2[i]:
            if ins2[j] < 0: ins2[j] = k; st.append(j)
    k += 1
h2 = np.bincount(ins2).argmax()
bvh_h = BVHTree.FromPolygons([Vector(v) for v in V2], [list(p.vertices) for p in kl.data.polygons if ins2[p.vertices[0]] == h2])
geschoben = 0
for i in np.nonzero(ins2 != h2)[0]:
    v = Vector(V2[i])
    co0, n0, _, _ = bvh_h0.find_nearest(v)
    co, n, _, _ = bvh_h.find_nearest(v)
    if co is None or co0 is None or (v - co).length > NAH: continue
    s_ = 1.0 if (v - co0).dot(n0) >= 0 else -1.0
    t = (v - co).dot(n) * s_
    if t < LAGE:
        V2[i] = np.array(v + n * s_ * (LAGE - t)); geschoben += 1
kl.data.vertices.foreach_set('co', V2.ravel()); kl.data.update()
print('LAGEN NACH AUSDUENNEN', k, 'Stuecke,', geschoben, 'Ecken auf Abstand', LAGE)
# nach dem Ausduennen noch einmal hinaus, gegen den Kaufkoerper in der Ruhelage (Flaechen sind gleich, KOPF_F/HAND_F gelten)
KR = []
for o in koerper:
    V_, _ = netz_welt(o); KR += list(V_)
print('HINAUS RUHELAGE', hinaus(kl, RAND, 3, BVHTree.FromPolygons([Vector(v) for v in KR], KT)), 'Ecken')
# Kapuze weiter um die Kopfmitte, nach dem Kopfgewicht (glatt, ohne Falten): Spitzohren der Elfen, Ork- und Zwergenkopf sind
# groesser als der Kaufkopf des Menschen, an dem die Kapuze sitzt (kutte_haut_2031: je 1 Ecke durch die Kapuze)
KAPUZE_WEIT = float(os.environ.get('KAPUZE_WEIT', '1.15'))
vg = kl.vertex_groups.get('Head'); vn = kl.vertex_groups.get('neck_01')   # Hals mit: Kinn von Zwerg, Halbling, Ork am Kragen
if vg:
    c = AW @ arm.data.bones['Head'].head_local + Vector((0, 0, 0.06))
    V3 = np.array([v.co for v in kl.data.vertices])
    for v in kl.data.vertices:
        w_ = min(1.0, sum(g.weight for g in v.groups if g.group in (vg.index, vn.index if vn else -1)))
        if w_ > 0: V3[v.index] = np.array(c + (v.co - c) * (1 + (KAPUZE_WEIT - 1) * w_))
    kl.data.vertices.foreach_set('co', V3.ravel()); kl.data.update()
nachher = len(kl.data.polygons)
kl.data.shade_smooth()   # Bild am Rechner: flach schattierte Dreiecke gaben dunkle Rauten im Rock (obj ohne Glaettung)
for mat in kl.data.materials:
    if not mat or not mat.use_nodes: continue
    for nd in mat.node_tree.nodes:
        if nd.type == 'TEX_IMAGE' and nd.image:
            im = nd.image
            if max(im.size) > BILD: im.scale(BILD, BILD * im.size[1] // im.size[0])
            im.filepath_raw = os.path.join(ZIEL, '%s_%s.png' % (DATEI, G)); im.file_format = 'PNG'; im.save()
        if nd.type == 'BSDF_PRINCIPLED':
            nd.inputs['Roughness'].default_value = 1.0
            for k in ('Specular IOR Level', 'Specular'):
                if k in nd.inputs: nd.inputs[k].default_value = 0.0
            nd.inputs['Metallic'].default_value = 0.0
            for l in list(mat.node_tree.links):   # Normalbild weg (kein Glanz, Tusche aus dem Shader)
                if l.to_socket == nd.inputs.get('Normal'): mat.node_tree.links.remove(l)
mod = kl.modifiers.new('Armature', 'ARMATURE'); mod.object = arm
kl.parent = arm; kl.matrix_parent_inverse = arm.matrix_world.inverted()
for o in koerper: bpy.data.objects.remove(o)
bpy.ops.object.select_all(action='DESELECT'); kl.select_set(True); arm.select_set(True)
p = os.path.join(ZIEL, '%s_%s.glb' % (DATEI, G))
bpy.ops.export_scene.gltf(filepath=p, export_format='GLB', use_selection=True, export_animations=False, export_apply=False, export_skins=True)
print('KLEID_MH OK', KENNUNG, G, 'Dreiecke vorher', vorher, 'nachher', nachher, 'Datei', p, os.path.getsize(p))
