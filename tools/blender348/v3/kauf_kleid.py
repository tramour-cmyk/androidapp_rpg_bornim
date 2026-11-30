# 376.1 (Chef 27.10., 15:23): eine Kauffigur in unserer Kleidung. Koerper, Kopf, Haende und Geruest aus Quaternius' Universal Base
# Characters (gekauft, bornim-kaufmodelle; frei Superhero_Male_FullBody als Ersatz), Kleidung aus unserem Helden (held3-rig.blend nach
# rig.py/geruest.py: ein Netz, Kennung 'teil', Gewichte schon auf den UAL-Knochen). Ausgabe in der Ruhelage der Kauffigur (T-Pose),
# damit figurenprobe.gd die UAL-Bewegungen wie bei den anderen q_*-Figuren abspielt.
# Ablauf: (1) Kauffigur in unsere Ruhehaltung drehen (Arme haengend); (2) Kleidung je Knochen auf deren Laengen und Lagen; (3) Rest-
# unterschied der Koerper als Verschiebungsfeld von unserem Koerper auf die Kleidung (Lagen bleiben uebereinander); (4) wo der fremde
# Koerper noch durchsticht, Kleidung hinaus; (5) Koerperflaechen unter der Kleidung weg (sticht in Bewegung nicht durch); (6) Kleidung
# mit der Haltung aus (1) zurueck in deren Ruhelage (umgekehrte Hautbindung).
# Aufruf: OUT=<ordner mit held3-rig.blend> Q=<cc0> [KAUF=<ordner>] [KOPF=Regular_Male_OnlyHead] [HAAR=..] [BART=..] [FORM=rund] [HAUT=mittel] [STOPPELN=1]
#         [KENNUNG=q_tracht] [ZIEL=<ordner>] bl/bin/python -I kauf_kleid.py   -> <ZIEL>/<KENNUNG>.glb, <KENNUNG>.json
import bpy, bmesh, os, json, sys
import numpy as np
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

OUT = os.environ.get('OUT', '/home/user/q376/out')
ZIEL = os.environ.get('ZIEL', OUT)
KENNUNG = os.environ.get('KENNUNG', 'q_tracht')
Q = os.environ.get('Q', os.path.expanduser('~/cc0'))
KOERPER = os.environ.get('KOERPER', 'Superhero_Male_FullBody')
KOPF = os.environ.get('KOPF', '')            # leer: Kopf des Koerpers
HAAR = os.environ.get('HAAR', 'Hair_SimpleParted')
BART = os.environ.get('BART', '')
FARBE = os.environ.get('FARBE', 'braun')
FORM = os.environ.get('FORM', '')            # Kopfform (Chef 14:44, 19:40): Vorlage aus kopf.FORMEN und/oder Regler, „rund,nase=0.2“
HAUT = os.environ.get('HAUT', 'mittel')      # kopf.HAUT
STOPPELN = float(os.environ.get('STOPPELN', '1.0'))   # 0: glatt rasiert (Helfer 16:48: „ohne Bart“ mit Stoppeln)
os.makedirs(ZIEL, exist_ok=True)

# Teile unseres Helden, die Kleidung sind (Helm, Schild, Schwert, Scheide nicht: Kleidung, kein Geraet)
KLEID = {'belt', 'buckle', 'boots', 'chain', 'cuff', 'clasp', 'cloak', 'pants', 'sleeves', 'tabard', 'robe'}   # robe: Magier (trachten.json)
# 475: KLEID_MEHR=<teile> (Liste mit Komma): weitere Teile der Leute (Schuerze, Schal, Kopftuch, Reif, Sonne …, held_klassen.py LEUTE_KLEID)
KLEID |= {t for t in os.environ.get('KLEID_MEHR', '').split(',') if t}
# eng anliegend: Gewichte vom fremden Koerper darunter (bewegt sich wie er; mit unseren Gewichten stach er in jeder Haltung ausser
# der Probe durch, pruef_tracht.py); Wappenrock und Umhang behalten unsere (folgen den Oberschenkeln nur zum Teil)
ENG = {'belt', 'buckle', 'boots', 'chain', 'cuff', 'clasp', 'pants', 'sleeves'}
KOERPERTEILE = {'body', 'wristL', 'wristR', 'handL', 'handR'}
RAND = 0.004          # Kleidung mindestens so weit ueber dem fremden Koerper (m)
VERDECKT = float(os.environ.get('VERDECKT', '0.06'))   # Koerperecke, ueber der in dieser Entfernung Kleidung liegt, gilt als verdeckt (m)
WEG_AB = int(os.environ.get('WEG_AB', '1'))             # Flaeche weg ab so vielen verdeckten Ecken (0: alle; 1: Durchstechen halbiert, Tom 15:48)

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
QQ = {}
for wurzel in (Q, os.environ.get('KAUF', '')):
    if not wurzel: continue
    for wo, _, fs in sorted(os.walk(wurzel)):
        for f in sorted(fs):
            # Haare: „Rigged to Head Bone“ (Godot), wie quaternius.py
            if f.endswith('.gltf') and (f[:-5] not in QQ or 'Rigged' in wo and 'Godot' in wo): QQ[f[:-5]] = os.path.join(wo, f)


def np_welt(o):
    me = o.data
    co = np.empty(len(me.vertices) * 3); me.vertices.foreach_get('co', co)
    co = co.reshape(-1, 3)
    M = np.array(o.matrix_world)
    return co @ M[:3, :3].T + M[:3, 3]


def gewichte(o, namen):
    # dichte Gewichtsmatrix (Ecken x Knochen) ueber die Knochennamen; Gruppen ausser den Knochen fallen weg
    W = np.zeros((len(o.data.vertices), len(namen)))
    gi = {g.index: namen.index(g.name) for g in o.vertex_groups if g.name in namen}
    for v in o.data.vertices:
        for e in v.groups:
            j = gi.get(e.group)
            if j is not None: W[v.index, j] += e.weight
    s = W.sum(1, keepdims=True)
    return W / np.where(s > 0, s, 1)


# ---------------------------------------------------------------- 1. unser Held
bpy.ops.wm.open_mainfile(filepath=OUT + '/held3-rig.blend')
TEILNAMEN = json.load(open(OUT + '/teile.json'))
held = next(o for o in bpy.data.objects if o.type == 'MESH' and 'teil' in o.data.attributes)
rig = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
for a in [o for o in bpy.data.objects if o.type == 'ARMATURE']:
    a.data.pose_position = 'REST'
tl = np.zeros(len(held.data.vertices), dtype=int); held.data.attributes['teil'].data.foreach_get('value', tl)
tname = np.array([TEILNAMEN[i] for i in tl])
ist_kleid = np.isin(tname, list(KLEID)); ist_koerper = np.isin(tname, list(KOERPERTEILE))
print('HELD', held.name, len(tl), 'Ecken; Kleidung', int(ist_kleid.sum()), 'Koerper', int(ist_koerper.sum()))
# nur Kleidung behalten (Koerper fuer das Feld als Punkte mitnehmen)
VH = np.array([held.matrix_world @ v.co for v in held.data.vertices])
R_KN = [b.name for b in rig.data.bones]
WH = gewichte(held, R_KN)
R_MAT = {b.name: rig.matrix_world @ b.matrix_local for b in rig.data.bones}
R_LEN = {b.name: b.length * rig.matrix_world.to_scale()[1] for b in rig.data.bones}
hoehe_h = VH[:, 2].max() - VH[:, 2].min()
# Kleidung als eigenes Objekt: Kopie, Rest weg
bpy.ops.object.select_all(action='DESELECT')
kleid = held.copy(); kleid.data = held.data.copy(); bpy.context.scene.collection.objects.link(kleid); kleid.name = 'Kleid'
bm = bmesh.new(); bm.from_mesh(kleid.data); bm.verts.ensure_lookup_table()
bmesh.ops.delete(bm, geom=[bm.verts[i] for i in np.where(~ist_kleid)[0]], context='VERTS')
bm.to_mesh(kleid.data); bm.free()
VK0 = VH[ist_kleid]; WK = WH[ist_kleid]; ENG_K = np.isin(tname[ist_kleid], list(ENG))
VB0 = VH[ist_koerper]; WB = WH[ist_koerper]
for o in [o for o in bpy.data.objects if o not in (kleid,)]: bpy.data.objects.remove(o)

# ---------------------------------------------------------------- 2. Kauffigur
def importiere(p):
    vorher = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=p)
    neu = [o for o in bpy.data.objects if o not in vorher]
    for o in [o for o in neu if o.type == 'MESH' and o.name.startswith('Icosphere')]:
        neu.remove(o); bpy.data.objects.remove(o)
    return neu

kq = importiere(QQ[KOERPER])
qa = next(o for o in kq if o.type == 'ARMATURE'); qa.name = 'Armature'
qnetze = [o for o in kq if o.type == 'MESH']
qkoerper = max(qnetze, key=lambda o: len(o.data.vertices))
import quaternius as QT_   # nur Hilfen (an_geruest, nur_kopf, toene, kopf_pos); baut beim Import nichts, wenn FIGUREN=keine
for teil, name in [('kopf', KOPF), ('haar', HAAR)] + [('bart', b) for b in BART.split(',')]:   # BART: mehrere mit Komma
    if not name or name not in QQ: continue
    objs = importiere(QQ[name])
    a2 = next((o for o in objs if o.type == 'ARMATURE'), None)
    vs = (QT_.kopf_pos(qa) - QT_.kopf_pos(a2)) if a2 and 'Head' in a2.data.bones else Vector()
    if teil == 'kopf':   # Kopf tauschen: Kopf und Hals des Koerpers weg
        weg_o = [o for o in qnetze if o.name.startswith(('Eyes', 'Eyebrows'))]   # erst merken: entfernte Objekte sind nicht mehr lesbar
        qnetze = [o for o in qnetze if o not in weg_o]
        for o in weg_o: bpy.data.objects.remove(o)
        g = {vg.index: vg.name for vg in qkoerper.vertex_groups}
        bm = bmesh.new(); bm.from_mesh(qkoerper.data); bm.verts.ensure_lookup_table()
        weg = [bm.verts[v.index] for v in qkoerper.data.vertices if v.groups and g.get(max(v.groups, key=lambda x: x.weight).group) in ('Head',)]
        bmesh.ops.delete(bm, geom=weg, context='VERTS'); bm.to_mesh(qkoerper.data); bm.free()
    neu = [o for o in objs if o.type == 'MESH']
    QT_.an_geruest(objs, qa, vs)
    qnetze += neu
QT_.KOPIEN.clear()
for o in qnetze:
    if o.name.startswith(('Hair_', 'Eyebrows')) and FARBE in QT_.HAAR: QT_.toene(o, lambda n: True, QT_.HAAR[FARBE])   # FARBE=keine: Godot toent (held_klassen.py)
# gekauften Kopf formen (Ruhelage, vor dem Anpassen der Kleidung: der Kragen sitzt am geformten Hals), Haut toenen
import kopf as KO
MERK = KO.forme(qnetze, KO.form_aus(FORM), qkoerper)
KO.toene_haut(qkoerper, MERK, KO.HAUT[HAUT], STOPPELN, mat=lambda n: 'Regular' in n or 'Superhero' in n)
Q_KN = [b.name for b in qa.data.bones]

# ---------------------------------------------------------------- 3. Kauffigur in unsere Ruhehaltung
def kinder_zuerst(arm):
    aus = []
    def geh(b):
        aus.append(b.name)
        for c in b.children: geh(c)
    for b in arm.data.bones:
        if b.parent is None: geh(b)
    return aus

bpy.context.view_layer.objects.active = qa
bpy.ops.object.mode_set(mode='POSE')
for n in kinder_zuerst(qa):
    if n not in R_MAT or n == 'root': continue
    pb = qa.pose.bones[n]
    bpy.context.view_layer.update()
    cur = qa.matrix_world @ pb.matrix
    d_ist = (cur.to_3x3() @ Vector((0, 1, 0))).normalized()
    d_soll = (R_MAT[n].to_3x3() @ Vector((0, 1, 0))).normalized()
    dreh = d_ist.rotation_difference(d_soll).to_matrix().to_4x4()
    neu = Matrix.Translation(cur.translation) @ dreh @ Matrix.Translation(-cur.translation) @ cur
    pb.matrix = qa.matrix_world.inverted() @ neu
bpy.context.view_layer.update()
bpy.ops.object.mode_set(mode='OBJECT')
QP_MAT = {pb.name: qa.matrix_world @ pb.matrix for pb in qa.pose.bones}
QR_MAT = {b.name: qa.matrix_world @ b.matrix_local for b in qa.data.bones}
Q_LEN = {b.name: b.length for b in qa.data.bones}

dg = bpy.context.evaluated_depsgraph_get()
def welt_eval(o):
    oe = o.evaluated_get(dg); me = oe.to_mesh()
    V = np.array([o.matrix_world @ v.co for v in me.vertices]); F = [tuple(p.vertices) for p in me.polygons]
    oe.to_mesh_clear(); return V, F
QV, QF = welt_eval(qkoerper)
WQ = gewichte(qkoerper, Q_KN)   # vor dem Loeschen verdeckter Flaechen (gleiche Ecken wie QV)
qbvh = BVHTree.FromPolygons([Vector(v) for v in QV], QF)
hoehe_q = max(welt_eval(o)[0][:, 2].max() for o in qnetze) - QV[:, 2].min()
k_ganz = hoehe_q / hoehe_h
print('HOEHE held %.3f kauf %.3f -> %.3f' % (hoehe_h, hoehe_q, k_ganz))

# ---------------------------------------------------------------- 4. Kleidung je Knochen auf die Kauffigur (in deren Haltung)
def je_knochen(V, W):
    out = np.zeros_like(V)
    Vh = np.c_[V, np.ones(len(V))]
    for j, n in enumerate(R_KN):
        w = W[:, j]
        if not w.any(): continue
        if n in QP_MAT:
            s = Q_LEN[n] / max(R_LEN[n], 1e-6) if n != 'root' else k_ganz
            s = float(np.clip(s, 0.6 * k_ganz, 1.6 * k_ganz))
            T = QP_MAT[n] @ Matrix.Diagonal((k_ganz, s, k_ganz, 1.0)) @ R_MAT[n].inverted()
        else:   # Knochen nur bei uns (Schild, Scheide): mit dem Elternknochen
            p = rig_eltern.get(n)
            T = QP_MAT[p] @ Matrix.Scale(k_ganz, 4) @ R_MAT[p].inverted() if p in QP_MAT else Matrix.Scale(k_ganz, 4)
        out += w[:, None] * (Vh @ np.array(T).T)[:, :3]
    los = W.sum(1) == 0
    out[los] = V[los] * k_ganz
    return out
rig_eltern = {}
VK1 = je_knochen(VK0, WK); VB1 = je_knochen(VB0, WB)

def umhang_dbg(V, tag):
    # 376.1 (SCHALE_DBG=1): Strahlen von hinten auf den Umhang allein, wie oft trifft der erste Strahl die Innenseite (je 10 cm Hoehe)
    if os.environ.get('SCHALE_DBG') != '1' or 'cloak' not in TEILNAMEN: return
    _lt = tl[ist_kleid]; _ic = TEILNAMEN.index('cloak')
    fs = [f for f in KF0 if _lt[f[0]] == _ic]
    bv = BVHTree.FromPolygons([Vector(v) for v in V], fs); d = Vector((0, -1, 0)); h_ = {}
    for z in np.arange(0.4, 1.6, 0.01):
        for x in np.arange(-0.3, 0.3, 0.01):
            h = bv.ray_cast(Vector((x, 2, z)), d, 5)
            if h[0] is not None and h[1].dot(d) > 0: h_[round(float(z), 1)] = h_.get(round(float(z), 1), 0) + 1
    print('SCHALE DBG', tag, sum(h_.values()), dict(sorted(h_.items())))
KF0 = [tuple(p.vertices) for p in kleid.data.polygons]
umhang_dbg(VK0, 'unser'); umhang_dbg(VK1, 'je Knochen')

# ---------------------------------------------------------------- 5. Restunterschied der Koerper als Feld
D = np.zeros_like(VB1)
for i, v in enumerate(VB1):
    c, nrm, _, _ = qbvh.find_nearest(Vector(v))
    if c is not None: D[i] = np.array(c) - v
# glaetten ueber die Nachbarn im Raum (die Koerperteile sind getrennte Netze)
kdb = KDTree(len(VB1))
for i, v in enumerate(VB1): kdb.insert(Vector(v), i)
kdb.balance()
for _ in range(3):
    D2 = D.copy()
    for i, v in enumerate(VB1):
        nb = [j for _, j, _ in kdb.find_n(Vector(v), 12)]
        D2[i] = D[nb].mean(0)
    D = D2
VK2 = np.empty_like(VK1)
for i, v in enumerate(VK1):
    nb = kdb.find_n(Vector(v), 8)
    w = np.array([1.0 / max(d, 0.005) ** 2 for _, _, d in nb]); j = [j for _, j, _ in nb]
    VK2[i] = v + (w[:, None] * D[j]).sum(0) / w.sum()

# Helfer 20:2x (Kragen verdeckt Kinn und Mund, Kinn sticht durch): unser Kettenkragen reicht am Kaufkopf 2-3 cm ueber das Kinn,
# Schritt 7 drueckte dann das Kinn hinter den Kragen. Vorn (zum Kinn hin) weich unter die Kinnunterkante, hinten bleibt er hoch
iH = Q_KN.index('Head'); iN = Q_KN.index('neck_01') if 'neck_01' in Q_KN else iH
hals_y = float(QV[WQ[:, iN] > 0.5][:, 1].mean()) if (WQ[:, iN] > 0.5).any() else 0.0
vk = (WQ[:, iH] > 0.5) & (QV[:, 1] < hals_y - 0.04)
KINN_Z = float(QV[vk][:, 2].min()) if vk.any() else 1e9
# Prueferin 2 (20:33): weiches Abschneiden bei c riss den Kragen (Zacken, Haut durch): statt dessen der ganze Kragen ueber dem
# Halsansatz gleichmaessig gestaucht (Faktor je Ecke nach vorn/hinten), oben vorn KRAGEN_FREI unter dem Kinn. Pruefer 20:49 (Splitter
# auf Kinn und Hals): vor Schritt 6, damit was danach im Hals liegt, hinausgeschoben wird (nicht der Koerper zurueck)
c = KINN_Z - float(os.environ.get('KRAGEN_FREI', '0.015'))
vorn = np.clip((hals_y + 0.01 - VK2[:, 1]) / 0.08, 0, 1); vorn = vorn * vorn * (3 - 2 * vorn)
nahe = np.linalg.norm(VK2[:, :2] - np.array([0.0, hals_y]), axis=1) < 0.13
z = VK2[:, 2]
basis = float(QV[WQ[:, iN] > 0.3][:, 2].min()) if (WQ[:, iN] > 0.3).any() else c - 0.08   # Halsansatz
oben = float(z[nahe & (VK2[:, 1] < hals_y)].max()) if (nahe & (VK2[:, 1] < hals_y)).any() else c
f = 1.0 if oben <= c or os.environ.get('KRAGEN') == '0' else float(np.clip((c - basis) / max(oben - basis, 1e-3), 0.1, 1.0))   # KRAGEN=0: aus
rr = np.clip((np.linalg.norm(VK2[:, :2] - np.array([0.0, hals_y]), axis=1) - 0.09) / 0.06, 0, 1); rr = 1 - rr * rr * (3 - 2 * rr)
fz = 1.0 + vorn * rr * (f - 1.0)
neu_z = np.where(z > basis, basis + (z - basis) * fz, z)
print('KRAGEN gestaucht', int((np.abs(neu_z - z) > 0.002).sum()), 'Ecken, Kinn %.3f, Halsansatz %.3f, oben %.3f, Faktor vorn %.2f' % (KINN_Z, basis, oben, f))
umhang_dbg(VK2, 'Feld')
VK2_VOR = VK2.copy()   # 376.1 Halszacken: Lage vor Stauchen und Hinausschieben, zum Messen gekippter Flaechen (unten)
if os.environ.get('KANTE_DBG'):   # 376.1 Halszacken: Stauchen an der Oberkante je Winkel (Stufe bei +-50 Grad, kante.py)
    _w = np.degrees(np.arctan2(VK2[:, 0], -(VK2[:, 1] - hals_y)))
    for a0 in range(-70, 71, 5):
        q = nahe & (np.abs(_w - a0) < 2.5) & (z > basis)
        if q.any():
            i = np.where(q)[0][np.argmax(z[q])]
            print('KANTE_DBG %+d z %.0f -> %.0f mm, vorn %.2f rr %.2f fz %.2f, Abstand %.0f mm' % (a0, (z[i] - basis) * 1000, (neu_z[i] - basis) * 1000, vorn[i], rr[i], fz[i], np.linalg.norm(VK2[i, :2] - np.array([0.0, hals_y])) * 1000))
VK2[:, 2] = neu_z
# ---------------------------------------------------------------- 6. was noch im fremden Koerper liegt, hinaus
umhang_dbg(VK2, 'Kragen')
raus = 0
# 376.1 Urteil Tracht (Chef 01.11., 20:2x, Wachsoldat: Umhang „nicht richtig durchgaengig“): lagen beide Lagen des Umhangs im Kaufkoerper
# (Schultern), setzte dieser Schritt beide auf dieselbe Stelle (Koerper + RAND): keine Dicke, die Innenlage mal vorn (SCHALE_DBG=1, Strahlen
# von hinten auf den Umhang allein, Innenseite zuerst: vorher 9, danach 389). Umhang und Robe gehen darum als Ganzes: jede Ecke wird um
# die groesste noetige Verschiebung ihrer Nachbarn binnen SCHALE_R verschoben (beide Lagen gleich, die Dicke bleibt)
SCHALE_R = float(os.environ.get('SCHALE_R', '0.04'))   # Lagenpaare liegen nach GITTER bis 3 cm schraeg auseinander (0,015: 386, 0,04: 50)
_lt = tl[ist_kleid]
HUELLE = np.isin(_lt, [TEILNAMEN.index(t) for t in ('cloak', 'robe') if t in TEILNAMEN]) if SCHALE_R > 0 else np.zeros(len(VK2), bool)
_noetig = {}
for i, v in enumerate(VK2):
    c, nrm, _, _ = qbvh.find_nearest(Vector(v))
    if c is None: continue
    a = (Vector(v) - c).dot(nrm)
    if a < RAND:
        if HUELLE[i]: _noetig[i] = np.array(nrm) * (RAND - a)
        else: VK2[i] = np.array(c + nrm * RAND)
        raus += 1
if HUELLE.any():
    _sch = np.where(HUELLE)[0]; _kd = KDTree(len(_sch))
    for i in _sch: _kd.insert(Vector(VK2[i]), int(i))
    _kd.balance(); _mit = 0; _neu = {}
    for i in _sch:
        nb = [k for _, k, _ in _kd.find_range(Vector(VK2[i]), SCHALE_R) if k in _noetig]
        if not nb: continue
        k = max(nb, key=lambda k: float(np.linalg.norm(_noetig[k])))
        _neu[i] = _noetig[k]; _mit += i not in _noetig
    for i, d in _neu.items(): VK2[i] = VK2[i] + d
    print('SCHALE HINAUS', len(_noetig), 'Ecken der Huelle im Koerper,', _mit, 'mitgeschoben')
print('KLEIDUNG HINAUS', raus, 'von', len(VK2))
umhang_dbg(VK2, 'hinaus')
# 475 Lauf 2 (Chef 04.11., 20:49: „mit irgendwelchen Verhüllungen im Gesicht … genau der gleiche Scheiß wie das letzte Mal“), am Rechner
# nachgestellt (Kopfbilder Garrick, Liska, Jorin, Morwen aus Lauf 1 nachgebaut): unsere Kopfteile aus held3 (Kapuze, Gugel, Helm,
# Ringpanzer am Helm, Kopftuch) sind fuer unseren Kopf gebaut und lagen am Kaufkopf binnen VERDECKT vor dem Gesicht; Schritt 7 nahm die
# Gesichtshaut darunter weg (Loch, durch das man ins Kopfinnere sieht) und schob Haut zurueck (Splitter), OHNE_TEIL loeschte die
# Teile erst danach. KOPF_FREI=1 (held_klassen.py, Leute): was im Kopf liegt (ueber dem Kinn, im Umkreis 17 cm um die Kopfmitte) und die
# OHNE-Teile fallen schon hier aus dem Abdeck-Test und spaeter aus dem Kleid; das Kopftuch bleibt, zaehlt aber nicht als Abdeckung
# (held_klassen.py kopfsitz setzt es auf den Kaufkopf)
KOPF_WEG = np.zeros(len(VK2), bool)
_kf_aus = np.zeros(len(VK2), bool)
if os.environ.get('KOPF_FREI') == '1':
    _nm = np.array([TEILNAMEN[i] for i in tl[ist_kleid]])
    _kmitte = QV[WQ[:, iH] > 0.5].mean(0)
    _tuch = np.isin(_nm, ['tuch', 'tuch_knoten', 'tuch_zipfel']); _bleibt = np.isin(_nm, ['circlet', 'circlet_stein'])
    _ohne = np.isin(_nm, [t for t in os.environ.get('OHNE_TEIL', '').split(',') if t])
    # hinter dem Hals bleibt der Kragen bis 4,5 cm ueber dem Kinn (Pruefer 21:29: gezackte Fetzen und Loecher am Kragen, wo er durchschnitten war)
    KOPF_WEG = (((VK2[:, 2] > KINN_Z + 0.005) & (np.linalg.norm(VK2 - _kmitte, axis=1) < 0.17)
                 & ((VK2[:, 1] < hals_y) | (VK2[:, 2] > KINN_Z + 0.045))) | _ohne) & ~_tuch & ~_bleibt
    _kf_aus = KOPF_WEG | _tuch | _bleibt
    print('KOPF FREI', {t: int((KOPF_WEG & (_nm == t)).sum()) for t in sorted(set(_nm[KOPF_WEG]))}, 'Ecken weg; Tuch', int(_tuch.sum()),
          'Ecken ohne Abdeck-Test')
# ---------------------------------------------------------------- 7. Koerper unter der Kleidung weg
kme = kleid.data
KF = [tuple(p.vertices) for p in kme.polygons]
kbvh = BVHTree.FromPolygons([Vector(v) for v in VK2], [f_ for f_ in KF if not _kf_aus[list(f_)].any()] or KF)
# 376.1 Halszacken (Helfer: graue Zacken vorn am Hals, Vorderseiten): Flaechen am Hals, die Stauchen (5) und Hinausschieben (6)
# umgedreht haben (Normale gegen vorher < 0), und solche, deren Ecken mehr als 1 cm auseinander geschoben wurden
def _nrm(P, f): return np.cross(P[f[1]] - P[f[0]], P[f[2]] - P[f[0]])
_hals = [f_ for f_ in KF if len(f_) >= 3 and all(np.linalg.norm(VK2_VOR[j, :2] - np.array([0.0, hals_y])) < 0.13 and VK2_VOR[j, 2] > basis for j in f_)]
_kipp = sum(1 for f_ in _hals if np.dot(_nrm(VK2_VOR, f_), _nrm(VK2, f_)) < 0)
_weit = sum(1 for f_ in _hals if max(np.linalg.norm(VK2[j] - VK2_VOR[j]) for j in f_) - min(np.linalg.norm(VK2[j] - VK2_VOR[j]) for j in f_) > 0.01)
print('KRAGEN GEKIPPT %d von %d Flaechen am Hals, verzogen %d' % (_kipp, len(_hals), _weit))
qn = np.array([v.normal for v in qkoerper.evaluated_get(dg).to_mesh().vertices]); qkoerper.evaluated_get(dg).to_mesh_clear()
# Normalen in Weltlage (Armature-Modifikator dreht sie mit; to_mesh liefert sie schon verformt)
verdeckt = np.zeros(len(QV), dtype=bool)
# sticht eine Ecke schon in dieser Haltung durch (Zehen durch die Stiefelspitze, Brust durch das Kettenhemd; pruef_tracht.py Ruhe):
# verdeckt, und sie geht hinter die Kleidung zurueck (umgerechnet in die Ruhelage mit den Gewichten des Koerpers)
S = {pb.name: np.array((qa.matrix_world @ pb.matrix) @ (qa.matrix_world @ pb.bone.matrix_local).inverted()) for pb in qa.pose.bones}
SA = np.stack([S[n] for n in Q_KN])                    # Knochen x 4 x 4
qmi = np.array(qkoerper.matrix_world.inverted().to_3x3())
rein = 0
# 2028 (Fund Prüfer 1654-Ü11, 25.11.: fast schwarze Flecken an Rowenas Handgelenken): in dieser Haltung hängen die Hände neben Rock und
# Schürze; der Strahl entlang der Normale traf sie binnen VERDECKT, Haut an Hand und Fingern fiel weg (Rowena: 564 Ecken, davon 9 unter dem
# Ärmel), ebenso die Haut des Unterarms bis ans Handgelenk unter dem Ärmelende; die Hand war ein löchriger, offener Schlauch. Hob die
# Person die Hand (Hüfte, Gürtel), sah man in sie hinein, die Tusche zog die Tiefensprünge schwarz nach (handgelenk_2028.gd). Haut an
# Hand, Fingern und Unterarm binnen HANDGELENK vor dem Handknochen bleibt darum immer; sticht sie durch Ärmel oder Stulpe (ARM_KLEID),
# geht sie wie bisher dahinter zurück. Alle anderen Ecken wie bisher
ARM_KLEID = ('sleeves', 'cuff')
HANDGELENK = float(os.environ.get('HANDGELENK', '0.05'))
_frei = np.array([Q_KN[int(WQ[i].argmax())].startswith(('hand_', 'thumb', 'index', 'middle', 'ring', 'pinky')) for i in range(len(QV))])
for _s in ('l', 'r'):
    if 'hand_' + _s not in QP_MAT or 'lowerarm_' + _s not in Q_KN: continue
    _hp = np.array(QP_MAT['hand_' + _s].translation)
    _frei |= (WQ.argmax(1) == Q_KN.index('lowerarm_' + _s)) & (np.linalg.norm(np.asarray(QV) - _hp, axis=1) < HANDGELENK)
_kfl = [f_ for f_ in KF if not _kf_aus[list(f_)].any()] or KF
_arm_f = [f_ for f_ in _kfl if TEILNAMEN[int(tl[ist_kleid][f_[0]])] in ARM_KLEID]
kbvh_arm = BVHTree.FromPolygons([Vector(v) for v in VK2], _arm_f) if _arm_f else None
_frei_n = 0
for i, v in enumerate(QV):
    n = Vector(qn[i]).normalized()
    bv = kbvh_arm if _frei[i] else kbvh
    if _frei[i]:
        _frei_n += kbvh.ray_cast(Vector(v) + n * 0.001, n, VERDECKT)[0] is not None
        if bv is None: continue
    elif bv.ray_cast(Vector(v) + n * 0.001, n, VERDECKT)[0] is not None: verdeckt[i] = True
    h2 = bv.ray_cast(Vector(v) - n * 0.001, -n, 0.04)
    if h2[0] is not None and h2[1].dot(n) > 0:
        verdeckt[i] |= not _frei[i]
        d = np.array(h2[0] - n * RAND) - v
        A = np.tensordot(WQ[i], SA, axes=1)[:3, :3]
        qkoerper.data.vertices[i].co += Vector(qmi @ (np.linalg.inv(A) @ d)); rein += 1
print('KOERPER ZURUECK', rein)
print('HAND FREI 2028', _frei_n, 'Ecken an Hand, Fingern und Handgelenk bleiben trotz Kleidung binnen VERDECKT (%d Ecken frei)' % int(_frei.sum()))
# Pruefer 21:17 (Hautsplitter am Oberarm in der Spielansicht), pruef_haut.py: am Oberarm liegt die Haut 0-7 mm auf oder vor Kettenhemd
# und Umhang; kein Strahl trifft, sie blieb und stach in der Bewegung durch. Unter der Kleidung (Rumpf, Oberarm, Oberschenkel) gilt auch
# als verdeckt, was naeher als VERDECKT_NAH an der Kleidung liegt; Kopf, Hals, Haende, Unterarme, Fuesse nicht (Raender von Kragen, Aermel, Stiefel)
NAH = float(os.environ.get('VERDECKT_NAH', '0.012'))
RUMPF = ('upperarm', 'clavicle', 'spine', 'pelvis', 'thigh')
nah = 0
for i, v in enumerate(QV):
    if verdeckt[i] or not any(Q_KN[int(WQ[i].argmax())].lower().startswith(r) for r in RUMPF): continue
    if kbvh.find_nearest(Vector(v), NAH)[0] is not None: verdeckt[i] = True; nah += 1
print('KOERPER NAH VERDECKT', nah)
bm = bmesh.new(); bm.from_mesh(qkoerper.data); bm.faces.ensure_lookup_table()
# Pruefer 21:0x (Vergleich k01-k04): am gestauchten Kragen liegen Halshaut und Kette gleich tief, Flaechen ab einer verdeckten Ecke
# weg gab Zinnen; am Hals (Kopf- und Halsgewicht) darum nur ganz verdeckte Flaechen weg, sonst WEG_AB
am_hals = (WQ[:, iH] + WQ[:, iN] + (WQ[:, Q_KN.index('neck_02')] if 'neck_02' in Q_KN else 0)) > 0.3 if f < 1.0 else np.zeros(len(QV), dtype=bool)
weg = [f_ for f_ in bm.faces if sum(verdeckt[v.index] for v in f_.verts) >= (len(f_.verts) if any(am_hals[v.index] for v in f_.verts) else (WEG_AB or len(f_.verts)))]
if os.environ.get('UNTER_MARKE') == '1':   # 431h: der Hals bleibt ganz (der Held kann den Oberkoerper ablegen; der Rest des Koerpers kommt
    _hals = (WQ[:, iH] + WQ[:, iN] + (WQ[:, Q_KN.index('neck_02')] if 'neck_02' in Q_KN else 0)) > 0.3
    weg = [f_ for f_ in weg if not any(_hals[v.index] for v in f_.verts)]   # aus held_klassen.py leib), Halszacken unten zieht ihn ein
bmesh.ops.delete(bm, geom=weg, context='FACES')
bm.to_mesh(qkoerper.data); bm.free()
print('KOERPER VERDECKT', int(verdeckt.sum()), 'von', len(QV), 'Ecken;', len(weg), 'Flaechen weg')
# 376.1 Halszacken: Halshaut, die nach dem Abbau bleibt und naeher als 1/2/4 mm an der Kette liegt (gleich tief: Flackern im Spiel)
_hh = [i for i in range(len(QV)) if am_hals[i] or (WQ[i, iN] > 0.3)]
_d = []
for i in _hh:
    h_ = kbvh.find_nearest(Vector(QV[i]), 0.01)
    if h_[0] is not None: _d.append(h_[3])
_d = np.array(_d) if _d else np.zeros(0)
print('HALS AN KETTE <1mm %d <2mm %d <4mm %d von %d Ecken' % ((_d < 0.001).sum(), (_d < 0.002).sum(), (_d < 0.004).sum(), len(_hh)))

# ---------------------------------------------------------------- 8. Kleidung zurueck in die Ruhelage der Kauffigur
WKq = np.zeros((len(VK2), len(Q_KN)))
for j, n in enumerate(R_KN):
    m = n if n in S else rig_eltern.get(n)
    if m in S: WKq[:, Q_KN.index(m)] += WK[:, j]
# 1535 Ursache (Chef 18.11., 21:47 zum Bild 16:58: „da ist kein Unterschied zwischen alt und neu … ein riesiges Krebsgeschwuer an der
# Seite“; Messung Tom 22:14 an Garrick, Ruhe_Trinken: die Flanke des Kittels unter der Achsel hing zu 100 % am Oberarm, die Haut darunter
# an spine_02/03): eng anliegende Kleidung nahm die Gewichte von der naechsten Koerperflaeche in unserer Haltung, und mit haengenden
# Armen liegt neben der Flanke die Innenseite des Oberarms naeher als der Rumpf (beim kraeftigen Koerper beruehren sie sich). Darum sucht
# jede Ecke in der Ruhelage der Kauffigur (T-Haltung, Arme weit vom Rumpf): mit unseren Gewichten dorthin zurueckgerechnet, dort die
# naechste Koerperflaeche. ARM_TRENNEN=0: wie vorher (Messung Garrick, gedehnte Flaeche Ruhe_Trinken 0,13 -> 0,03 m2, Stehen_2 0,21 -> 0,07)
# 2074 Ursache messen (Chef 18.11., 21:47 Flanke; Bild 29.11.: Loch/Schlitz am hängenden Arm, Bram, Garrick): je eng anliegender Ecke
# die nächste Körperfläche in unserer Haltung, ihre Normale (Ecken-Normalen qn) gegen die des Kleids; Nähte = Ecken an gleicher Stelle
kme.vertices.foreach_set('co', VK2.ravel()); kme.update()
_NK8 = np.empty(len(VK2) * 3); kme.vertices.foreach_get('normal', _NK8); _NK8 = _NK8.reshape(-1, 3)
_ENG_I = np.where(ENG_K)[0]
_naht = {}
for i in _ENG_I: _naht.setdefault(tuple(np.round(VK2[i] * 1e4).astype(int)), []).append(int(i))
_naht = [g for g in _naht.values() if len(g) > 1]
def _naechste(i):
    c, _, fi, d0 = qbvh.find_nearest(Vector(VK2[i]))
    if fi is None: return None, 0.0, 1e9
    ecken = list(QF[fi]); d = np.linalg.norm(QV[ecken] - np.array(c), axis=1)
    w = 1.0 / np.maximum(d, 1e-4); w = w / w.sum()
    nq = (w[:, None] * qn[ecken]).sum(0); nq /= max(np.linalg.norm(nq), 1e-9)
    return (w[:, None] * WQ[ecken]).sum(0), float(np.dot(nq, _NK8[i])), d0
def _ursache(W, tag):
    arm = W[:, _ARM_Q].sum(1)
    gegen = [i for i in _ENG_I if arm[i] > 0.5 and (_naechste(i)[1] < np.cos(np.radians(35)))]
    offen = sum(1 for g in _naht if np.abs(W[g] - W[g[0]]).sum(1).max() > 0.05)
    print('ARM URSACHE 2074 %s %s: %d eng anliegende Ecken mit Armanteil > 0,5, deren nächste Körperfläche über 35 Grad gegen die Kleidnormale zeigt '
          '(Arm-Innenseite statt Rumpf), davon unter dem Oberarmgelenk %d; Nähte %d, davon mit verschiedenen Gewichten (> 0,05) %d'
          % (tag, KENNUNG, len(gegen), sum(1 for i in gegen if VK2[i, 2] < min(QP_MAT[n].translation.z for n in ('upperarm_l', 'upperarm_r') if n in QP_MAT)), len(_naht), offen))
# 2074 Weg für alle (Chef 29.11., 12:11). Quelle: Abdrashitov u. a., „Robust Skin Weights Transfer via Weight Inpainting“, SIGGRAPH Asia
# 2023 Technical Communications (12.12.2023), S. 4: beim Übertragen von der nächsten Fläche „the vertices in the armpit area are split between
# being influenced by the torso bones and the arm bones“, beim Armheben reißt der Stoff; S. 2 Abschn. 3.1: Übertragung nur, wo Abstand und
# Normale passen, Abschn. 3.4: Bereiche per Maske eigens behandeln. Hier gemessen (ARM URSACHE): an der Flanke ist die nächste
# Fläche die Innenseite des hängenden Arms. Darum nimmt Kleid, das kein Armkleid ist (alles außer ARMKLEID), keine Gewichte von Armhaut:
# liegt seine nächste Körperfläche überwiegend am Arm (Armanteil der Fläche über ARM_HAUT), gilt die nächste Rumpffläche (Armanteil darunter).
# Ecken an gleicher Stelle (Nähte, Übergang Kittel/Ärmel) nehmen danach ihr Mittel, damit nichts klafft. KLEID_GEWICHT=naechste: wie main.
# Ersetzt die Regel je Figur aus 1535 (ARM_JE_FIGUR, T-Haltung) für alle Figuren.
_trennen = False   # 1535-Zusätze (Umhang am Rumpf, Dehnregel Oberarm) aus wie main
_ARM_Q = [k for k, nm in enumerate(Q_KN) if nm.startswith(('upperarm', 'lowerarm', 'hand', 'thumb', 'index', 'middle', 'ring', 'pinky'))]
ARMKLEID = ('sleeves', 'cuff')
ARM_HAUT = float(os.environ.get('ARM_HAUT', '0.5'))
_robust = os.environ.get('KLEID_GEWICHT', 'rumpf') != 'naechste'
_armw = WQ[:, _ARM_Q].sum(1)
_rf = [f_ for f_ in QF if _armw[list(f_)].mean() <= ARM_HAUT]
_bv_rumpf = BVHTree.FromPolygons([Vector(v) for v in QV], _rf)
_teil8 = np.array([TEILNAMEN[int(t)] for t in tl[ist_kleid]])
_WKm = WKq.copy()   # Gewichte wie main (nur naechste Flaeche)
# Übergang zur Achsel (Kerbe am Ärmelansatz, Bild Wiebke 29.11., 15:22): voll Rumpf bis Oberarmgelenk - RUMPF_VOLL, darüber bis
# - RUMPF_NULL gleitend zu den Gewichten der nächsten Fläche (in der Achsel geht der Stoff mit dem Arm, Quelle S. 4)
_gel2 = min(QP_MAT[n].translation.z for n in ('upperarm_l', 'upperarm_r'))
_ru1 = float(os.environ.get('RUMPF_VOLL', '0')); _ru0 = float(os.environ.get('RUMPF_NULL', '-1'))
_n_rumpf = 0; _umg = []
# Nur wo die Armfläche gegen das Kleid zeigt (Winkel der Normalen über ARM_WINKEL, Quelle S. 2 Abschn. 3.1: 35 Grad); vorn an der
# Brust zeigt die Vorderseite des Oberarms wie das Kleid, dort bleibt die nächste Fläche (sonst Stufe quer über die Brust)
ARM_WINKEL = float(os.environ.get('ARM_WINKEL', '0'))
for i in _ENG_I:
    c, fn_, fi, _ = qbvh.find_nearest(Vector(VK2[i]))
    if fi is None: continue
    ecken = list(QF[fi]); d = np.linalg.norm(QV[ecken] - np.array(c), axis=1)
    w = 1.0 / np.maximum(d, 1e-4); _WKm[i] = (w[:, None] * WQ[ecken]).sum(0) / w.sum()
    WKq[i] = _WKm[i]
    _gegen = ARM_WINKEL <= 0 or float(np.dot(_NK8[i], np.array(fn_))) < np.cos(np.radians(ARM_WINKEL))
    _t = float(np.clip((_gel2 - _ru0 - VK2[i, 2]) / max(_ru1 - _ru0, 1e-3), 0.0, 1.0)) if _ru1 > 0 else 1.0
    if _robust and _teil8[i] not in ARMKLEID and ((_armw[ecken].mean() > ARM_HAUT and _gegen) or (_ru1 > 0 and 0.0 < _t < 1.0)):
        c, _, fi, _ = _bv_rumpf.find_nearest(Vector(VK2[i]))
        if fi is None: continue
        ecken = list(_rf[fi]); d = np.linalg.norm(QV[ecken] - np.array(c), axis=1)
        w = 1.0 / np.maximum(d, 1e-4)
        WKq[i] = _t * (w[:, None] * WQ[ecken]).sum(0) / w.sum() + (1.0 - _t) * _WKm[i]; _n_rumpf += 1; _umg.append(int(i))
# Kerbe am Ärmelansatz (Bild Wiebke 29.11., 15:22; Messbild 30.11.: Stufe quer über die Brust, oben Kleid mit Oberarmanteil von der
# Schulterhaut, darunter umgestellte Ecken ohne): zwischen umgestellten Ecken und ihren eng anliegenden Nachbarn (RUMPF_RING Ringe)
# RUMPF_GLATT Runden Nachbarmittel, damit das Gewicht übergeht statt springt (Quelle S. 2, Abschn. 3.3: Gewichte glätten statt springen)
_gl2 = int(os.environ.get('RUMPF_GLATT', '0'))
if _robust and _gl2 and _n_rumpf:
    _nb2 = [set() for _ in range(len(VK2))]
    for f_ in KF:
        for a_ in f_:
            if ENG_K[a_] and _teil8[a_] not in ARMKLEID: _nb2[a_].update(b_ for b_ in f_ if b_ != a_ and ENG_K[b_] and _teil8[b_] not in ARMKLEID)
    _zone2 = set(_umg)
    for _ in range(int(os.environ.get('RUMPF_RING', '3'))): _zone2 = _zone2.union(*[_nb2[i] for i in _zone2])
    for _ in range(_gl2):
        _w = WKq.copy()
        for i in _zone2:
            if _nb2[i]: _w[i] = 0.5 * WKq[i] + 0.5 * WKq[list(_nb2[i])].mean(0)
        WKq = _w
    print('ARM RUMPF GLATT 2074 %d Ecken, %d Runden' % (len(_zone2), _gl2))
_n_naht = 0
if _robust:
    for g_ in _naht:
        if np.abs(WKq[g_] - WKq[g_[0]]).sum(1).max() > 1e-6:
            WKq[g_] = WKq[g_].mean(0); _n_naht += 1
print('ARM RUMPF 2074 %d eng anliegende Ecken (kein Armkleid) nehmen die nächste Rumpffläche statt Armhaut; %d Nähte gemittelt' % (_n_rumpf, _n_naht))
_ursache(_WKm, 'main')
_ursache(WKq, 'Zweig')
leer = WKq.sum(1) == 0
WKq[leer, Q_KN.index('pelvis')] = 1.0
WKq /= WKq.sum(1, keepdims=True)
# Pruefer 20:49 (Kettensplitter auf Kinn und Hals): die Kragenecken erbten am Kinn Gewichte des Kopfs, drehten mit ihm (UAL, Kopf
# heben in figurenprobe.gd) und stachen ins Gesicht; Kleidung haengt hoechstens am Hals
iKopf = Q_KN.index('Head'); iHals = Q_KN.index('neck_02') if 'neck_02' in Q_KN else Q_KN.index('neck_01')
print('KLEIDUNG AM KOPF', int((WKq[:, iKopf] > 1e-3).sum()), 'Ecken, an den Hals')
WKq[:, iHals] += WKq[:, iKopf]; WKq[:, iKopf] = 0.0
# Helfer 16:48 (hinten Kettenhemd und Rock durch den Mantel; pruef_tracht.py: in jeder Bewegung 17-46 Ecken je Bild): Wappenrock
# und Umhang haben unsere Gewichte, das Kettenhemd die des Koerpers, in Bewegung laufen sie auseinander. Ueber der Huefte folgen sie
# darum der Lage darunter (deren Gewichte an der Stelle, die der Strahl nach innen trifft), darunter gleitend die eigenen (Saum frei)
FOLGT_AB = float(os.environ.get('FOLGT_AB', '0.05')); FOLGT_BREIT = float(os.environ.get('FOLGT_BREIT', '0.17'))
FOLGT = [('tabard', ('chain', 'sleeves')), ('robe', ('chain', 'sleeves')), ('cloak', ('tabard', 'robe', 'chain', 'belt', 'buckle', 'sleeves', 'clasp') + tuple(t for t in os.environ.get('UMHANG_FOLGT', 'pants').split(',') if t))]
# 376.1 (pruef_flecken.py, Rennen von hinten: Hose am Gesaess 2-3 cm durch den Umhang): der Umhang folgt auch der Hose, bis UMHANG_FOLGT_AB unter der Huefte
FOLGT_AB_U = float(os.environ.get('UMHANG_FOLGT_AB', '0.15'))
LTk = tl[ist_kleid]; TID = {n: i for i, n in enumerate(TEILNAMEN)}
kme.vertices.foreach_set('co', VK2.ravel()); kme.update()
NK2 = np.empty(len(VK2) * 3); kme.vertices.foreach_get('normal', NK2); NK2 = NK2.reshape(-1, 3)
hz = QP_MAT['pelvis'].translation.z
gefolgt = {}
for a_teil, unter in FOLGT:
    ids = [TID[u] for u in unter if u in TID]
    fl = [j for j, f in enumerate(KF) if LTk[f[0]] in ids]
    if a_teil not in TID or not fl: continue
    bv = BVHTree.FromPolygons([Vector(v) for v in VK2], [KF[j] for j in fl])
    n_ok = 0
    for i in np.where(LTk == TID[a_teil])[0]:
        a = float(np.clip((VK2[i, 2] - (hz - (FOLGT_AB_U if a_teil == 'cloak' else FOLGT_AB))) / FOLGT_BREIT, 0, 1)); a = a * a * (3 - 2 * a)
        if a <= 0: continue
        n = Vector(NK2[i])
        h = bv.ray_cast(Vector(VK2[i]) - n * 0.001, -n, 0.06)
        if h[0] is None:
            h = bv.find_nearest(Vector(VK2[i]), 0.04)
            if h[0] is None: continue
        ecken = list(KF[fl[h[2]]]); d = np.linalg.norm(VK2[ecken] - np.array(h[0]), axis=1)
        w = 1.0 / np.maximum(d, 1e-4); neu = (w[:, None] * WKq[ecken]).sum(0) / w.sum()
        WKq[i] = (1 - a) * WKq[i] + a * neu; n_ok += 1
    gefolgt[a_teil] = n_ok
WKq /= WKq.sum(1, keepdims=True)
print('LAGEN FOLGEN', gefolgt)
# 376.1 (SCHALE_DBG Ruhelage: Umhang am Saum, Knie- und Wadenhoehe, Innenlage vorn): die Gewichte beider Lagen von Umhang und Robe kamen je
# Ecke aus unserem Geruest und wichen am Saum voneinander ab (Oberschenkel); zurueck in die Ruhelage und in jeder Bewegung liefen die Lagen
# dann auseinander und kreuzten sich. Jede Ecke des Umhangs nimmt das Mittel der Umhangecken binnen SCHALE_R (beide Lagen gleich); Robe nicht
# (SCHALE_GEW=cloak,robe: Innenseite der Robe sichtbar 1618 -> 3526, die Robe folgt beiden Oberschenkeln, das Mittel vermischte sie)
_GEW = np.isin(_lt, [TEILNAMEN.index(t) for t in os.environ.get('SCHALE_GEW', 'cloak').split(',') if t in TEILNAMEN])
if (HUELLE & _GEW).any():
    _sch = np.where(HUELLE & _GEW)[0]; _kd = KDTree(len(_sch))
    for i in _sch: _kd.insert(Vector(VK2[i]), int(i))
    _kd.balance(); _W = WKq.copy()
    for i in _sch:
        nb = [k for _, k, _ in _kd.find_range(Vector(VK2[i]), SCHALE_R)]
        _W[i] = WKq[nb].mean(0)
    WKq = _W / _W.sum(1, keepdims=True)
    print('SCHALE GEWICHTE', len(_sch), 'Ecken gemittelt')
# 463 (Pruefer Film 23:03: „roter Aermel schneidet seitlich durch den Umhang, Oberarm, Ellbogen“; Lauf 41366192062, pruef_tracht ORT:
# sleeves>cloak schon in Ruhe, 1,1-1,3 m hoch, hinten, beide Seiten, 5-25 mm tief): der Umhang liegt hinten am Oberarm nicht ueber dem
# Aermel, und er folgt dem Arm nicht (der Strahl nach innen trifft den Ruecken, nicht den Arm; FOLGT). Darum (1) jede Umhangecke binnen
# ARM_R am Aermel mindestens ARM_LUFT m vor die Aermelflaeche (entlang deren Normale), (2) bis ARM_GEW der Aermelgewichte (naeher mehr,
# Oberarm schiebt den Umhang). Beide Lagen gleich: je Ecke die staerkste Verschiebung und Gewichtung binnen SCHALE_R (wie SCHALE GEWICHTE)
# Lauf 41368485277 (ARM_LUFT 0,012, ARM_GEW 0,6): schlechter, darum aus (ARM_LUFT=0): sleeves>cloak Ruhe Mann 104 -> 104, Frau 48 -> 112,
# Gehen 256 -> 215, 238 -> 233; Flecken Mann chain 368 -> 4865, sleeves 1372 -> 2903; in Ruhe liegt der Durchstoss jetzt auf 1,4 m (Schulter)
# Versuch 2 (Lauf 41374143498, nur Aermelgewichte ARM_GEW 0,6, ARM_LUFT 0): kaum Wirkung (Ruhe 104/48 unveraendert, Flecken mehr).
# Ursache (Tom 02.11., 03:2x): beide Versuche liefen auf VK3, der Kleidung schon zurueck in der T-Pose der Kauffigur; dort liegen die Arme
# waagerecht, der Umhang beruehrt den Aermel nur an der Schulter (darum Durchstoss danach auf 1,4 m). Jetzt auf VK2, in unserer Haltung mit
# haengenden Armen, wo der Aermel hinten am Ellbogen durch den Umhang sticht, vor der Rueckrechnung in die Ruhelage (Gewichte gelten mit)
# Lauf 41377342833 (auf VK2, 12 mm, 60 %): Ruhe Mann sleeves>cloak 104 -> 32, Frau 48 -> 56; in Bewegung kaum anders (Gehen 231/222 statt
# 256/238, Idle 283/469, Jog 235/301); Flecken Kette Mann 368 -> 2893. Der Arm schwingt in Bewegung in den Umhang, den die Form in Ruhe
# nicht erreicht: darum wieder aus (ARM_LUFT=0.012 ARM_GEW=0.6 zum Nachstellen); naechster Ansatz im Zeichnen (Umhang gewinnt die Tiefe)
ARM_LUFT = float(os.environ.get('ARM_LUFT', '0')); ARM_GEW = float(os.environ.get('ARM_GEW', '0')); ARM_R = float(os.environ.get('ARM_R', '0.06'))
if (ARM_LUFT > 0 or ARM_GEW > 0) and 'cloak' in TEILNAMEN and 'sleeves' in TEILNAMEN:
    _ic = TEILNAMEN.index('cloak'); _is = TEILNAMEN.index('sleeves')
    _sf = [f for f in KF if _lt[f[0]] == _is]
    kme.vertices.foreach_set('co', VK2.ravel()); kme.update()   # Normalen wie normalen() unten (dort erst spaeter definiert)
    _NA = np.empty(len(VK2) * 3); kme.vertices.foreach_get('normal', _NA); _NA = _NA.reshape(-1, 3)
    _bv = BVHTree.FromPolygons([Vector(v) for v in VK2], _sf)
    _cl = np.where(_lt == _ic)[0]
    _dv = np.zeros((len(VK2), 3)); _a = np.zeros(len(VK2)); _neu = {}
    for i in _cl:
        h = _bv.find_nearest(Vector(VK2[i]), ARM_R)
        if h[0] is None: continue
        ecken = list(_sf[h[2]]); d = np.linalg.norm(VK2[ecken] - np.array(h[0]), axis=1)
        n = Vector(_NA[ecken].mean(0)).normalized()   # Normale der Aermelecken (nach aussen wie pruef_tracht), nicht die Wicklung der Flaeche
        sd = (Vector(VK2[i]) - h[0]).dot(n)
        if ARM_LUFT > 0 and -0.035 < sd < ARM_LUFT: _dv[i] = np.array(n) * (ARM_LUFT - sd)   # tiefer als 3,5 cm: kein Umhang am Aermel
        w = 1.0 / np.maximum(d, 1e-4); _neu[i] = (w[:, None] * WKq[ecken]).sum(0) / w.sum()
        a = float(np.clip(1.0 - h[3] / ARM_R, 0, 1)); _a[i] = ARM_GEW * a * a * (3 - 2 * a)
    _kd = KDTree(len(_cl))
    for i in _cl: _kd.insert(Vector(VK2[i]), int(i))
    _kd.balance()
    _dv2 = _dv.copy(); _W = WKq.copy(); n_auf = n_gew = 0
    for i in _cl:
        nb = [k for _, k, _ in _kd.find_range(Vector(VK2[i]), SCHALE_R)]
        kv = max(nb, key=lambda k: float(np.linalg.norm(_dv[k]))); _dv2[i] = _dv[kv]; n_auf += bool(np.linalg.norm(_dv[kv]) > 0)
        ka = max(nb, key=lambda k: _a[k])
        if _a[ka] > 0 and ka in _neu: _W[i] = (1 - _a[ka]) * WKq[i] + _a[ka] * _neu[ka]; n_gew += 1
    tief = float(np.linalg.norm(_dv, axis=1).max()) if len(_cl) else 0.0
    VK2 = VK2 + _dv2; WKq = _W / _W.sum(1, keepdims=True)
    print('UMHANG UEBER AERMEL', n_auf, 'Ecken vor (hoechstens %.1f cm), %d folgen dem Arm (bis %.0f %%)' % (tief * 100, n_gew, ARM_GEW * 100))
# 656 (Chef 08.11., 14:52: „wo die ganzen Beulen herkommen in dem Mantel. Vor allem unter dem Schlagarm“; nachgesehen an den Siegerposen,
# Lauf 300 Bild 2 und 3: hebt der Schwertarm, hebt sich der Umhang darunter wie ein Fluegel bis zum Ellbogen): ueber FOLGT nahm der Umhang
# an Schulter und Seite die Gewichte des Aermels, also von Ober- und Unterarm. Armgewichte am Umhang gehen an das Schluesselbein derselben
# Seite, nur auf der Schulterhoehe (bis UMHANG_ARM_BIS unter dem Schultergelenk) bleibt ein Rest, der die Schulter mitnimmt; der Aermel
# liegt im Bild ohnehin hinter dem Umhang (463, toon.gdshader UV2). Vor der Rueckrechnung in die Ruhelage, damit die Form in unserer
# Haltung bleibt. UMHANG_ARM=1: wie vorher
if 'cloak' in TID and os.environ.get('UMHANG_ARM', '') != '1':
    _ic = TID['cloak']; _bis = float(os.environ.get('UMHANG_ARM_BIS', '0.04'))
    _finger = ('thumb', 'index', 'middle', 'ring', 'pinky')
    _n_arm = 0
    for _seite in ('l', 'r'):
        _arm = [k for k, nm in enumerate(Q_KN) if nm.endswith('_' + _seite) and nm.startswith(('upperarm', 'lowerarm', 'hand') + _finger)]
        _sch = 'clavicle_' + _seite
        if _sch not in Q_KN or not _arm or 'upperarm_' + _seite not in QP_MAT: continue
        _js = Q_KN.index(_sch); _sz = QP_MAT['upperarm_' + _seite].translation.z
        # 1535 (Chef 18.11., 15:33, Garrick in der Ruhe: „zieht sich da auch wieder irgendwas von der Jacke … so einen Faden“; Messung
        # durchstich_1631 an Build 299: Umhang Garrick an der Huefte 1,0-1,1 m mit Schluesselbein 0,7, Stehen_2 67 gedehnte Dreiecke):
        # tief unter der Schulter wirkt das Schluesselbein als Hebel, der Umhang zieht in Faeden zur Schulter. Darum dort an den Rumpf
        # (spine_03), von der Schulter bis UMHANG_RUMPF darunter allmaehlich
        _br = sorted(n for n in Q_KN if n.lower().startswith('spine'))
        _jr = Q_KN.index(_br[-1]) if _br else _js
        _rb = float(os.environ.get('UMHANG_RUMPF', '0.25')) if _trennen else 0.0
        for i in np.where(LTk == _ic)[0]:
            w_arm = float(WKq[i, _arm].sum())
            if w_arm < 1e-4: continue
            k_ = float(np.clip((_sz - VK2[i, 2]) / max(_bis, 1e-3), 0.0, 1.0))   # 0 auf der Schulter, 1 ab _bis darunter
            r_ = float(np.clip((_sz - VK2[i, 2] - _bis) / max(_rb, 1e-3), 0.0, 1.0)) if _rb > 0 else 0.0   # Anteil Rumpf statt Schluesselbein
            WKq[i, _js] += w_arm * k_ * (1.0 - r_); WKq[i, _jr] += w_arm * k_ * r_; WKq[i, _arm] *= (1.0 - k_); _n_arm += 1
    WKq = WKq / WKq.sum(1, keepdims=True)
    print('UMHANG OHNE ARM', _n_arm, 'Ecken (Armgewichte an das Schluesselbein)')
VK3 = np.empty_like(VK2)
for i, v in enumerate(VK2):
    A = np.tensordot(WKq[i], SA, axes=1)
    VK3[i] = (np.linalg.inv(A) @ np.r_[v, 1.0])[:3]
# 1515 Runde 2 (Chef 17.11., 21:45: „die Aussage, dass der breite weiße Streifen weg sei, ist falsch“): einzelne Saumecken des
# Kettenhemds an der Huefte trugen am Ende das Gewicht des Daumens (Wache W: 13 Flaechen Oberschenkel-Daumen); in unserer Haltung liegt
# die Hand neben dem Oberschenkel, zurueck in der T-Haltung sassen die Ecken am Daumen, die Flaechen spannten 70 cm von der Huefte zur
# Hand, im Hauptmenue als breiter heller Streifen zum Schild. ACHSEL_LANG fing sie nicht (nur Unterarm/Hand an Becken/Rumpf). Regel fuer
# alle Kleider (1535): eine Ecke mit Gewicht an Unterarm, Hand oder Finger, deren Kante in der Ruhelage mehr als DEHN_MAX lang und mehr
# als DEHN_FAKTOR mal so lang wird wie in unserer Haltung, nimmt das Mittel ihrer ungedehnten Nachbarn und wird neu zurueckgerechnet
DEHN_MAX = float(os.environ.get('DEHN_MAX', '0.12')); DEHN_FAKTOR = float(os.environ.get('DEHN_FAKTOR', '3'))
_fing = ('thumb', 'index', 'middle', 'ring', 'pinky')
# 1535 (Messung Tom 22:46, Garrick Stehen_2 gedehnte Flaeche 0,16 -> 0,08 m2): auch Ecken am Oberarm, deren Kante in der Ruhelage reisst
# (Achselecken, die mit dem Oberarm in die T-Haltung gedreht wurden); DEHN_OBERARM=0 wie vorher
_armk = [k for k, nm in enumerate(Q_KN) if nm.startswith(('lowerarm_', 'hand_') + _fing + (('upperarm_',) if _trennen and os.environ.get('DEHN_OBERARM', '1') == '1' else ()))]
_nb = [set() for _ in range(len(VK2))]
for f_ in KF:
    for j_ in range(len(f_)):
        a_, b_ = f_[j_], f_[(j_ + 1) % len(f_)]; _nb[a_].add(b_); _nb[b_].add(a_)
_n_dehn = 0
for _runde in range(30):   # Borin: ganze Saumstuecke am Daumen, jede Runde heilt einen Ring vom Rand her
    _schlecht = set()
    for i in np.where(WKq[:, _armk].sum(1) > 0.3)[0] if _armk else []:
        for k in _nb[i]:
            l3 = float(np.linalg.norm(VK3[i] - VK3[k])); l2 = float(np.linalg.norm(VK2[i] - VK2[k]))
            if l3 > DEHN_MAX and l3 > DEHN_FAKTOR * max(l2, 1e-4): _schlecht.add(int(i)); break
    if not _schlecht: break
    for i in _schlecht:
        gut = [k for k in _nb[i] if k not in _schlecht]
        if not gut: continue
        WKq[i] = WKq[gut].mean(0); WKq[i] /= WKq[i].sum()
        A = np.tensordot(WKq[i], SA, axes=1)
        VK3[i] = (np.linalg.inv(A) @ np.r_[VK2[i], 1.0])[:3]; _n_dehn += 1
print('HAND GEDEHNT 1515', _n_dehn, 'Ecken neu gewichtet (Runden %d)' % (_runde + 1))
umhang_dbg(VK3, 'Ruhelage')
for pb in qa.pose.bones:
    pb.matrix_basis = Matrix()
bpy.context.view_layer.update()

# Kleidung: Lage, Gruppen auf die Knochen der Kauffigur
kleid.parent = None; kleid.matrix_world = Matrix()
# Lagen in der Ruhelage: wer in der Probehaltung unter einer anderen Lage lag (Strahl entlang der Normale trifft sie binnen 8 cm)
# und in Ruhe vor ihr liegt (Wappenrock unsere Gewichte, Kettenhemd die des Koerpers), geht wieder hinter sie
LT = tl[ist_kleid]
def normalen(V):
    kme.vertices.foreach_set('co', V.ravel()); kme.update()
    n = np.empty(len(V) * 3); kme.vertices.foreach_get('normal', n); return n.reshape(-1, 3)
def je_teil(V):
    return {t: BVHTree.FromPolygons([Vector(v) for v in V], [f for f in KF if LT[f[0]] == t]) for t in set(LT.tolist())}
NP = normalen(VK2); BP = je_teil(VK2)
UNTER = {}
for i in range(len(VK2)):
    best = None
    for t, bv in BP.items():
        if t == LT[i]: continue
        h = bv.ray_cast(Vector(VK2[i] + NP[i] * 0.001), Vector(NP[i]), 0.08)
        if h[0] is not None and (best is None or h[3] < best[1]): best = (t, h[3])
    if best and not HUELLE[i]: UNTER[i] = best[0]   # 376.1: die Innenlage von Umhang und Robe „liegt unter“ Wappenrock und Kette (Normale zum Koerper); zurueck schob sie vor die Aussenlage (SCHALE_DBG Ende: Huefte 1 -> 47)
zurueck = 0
for _ in range(2):
    NR = normalen(VK3); BR = je_teil(VK3)
    for i, t in UNTER.items():
        n = Vector(NR[i])
        h = BR[t].ray_cast(Vector(VK3[i]) - n * 0.001, -n, 0.03)
        if h[0] is not None and h[1].dot(n) > 0:
            VK3[i] = np.array(h[0] - n * RAND); zurueck += 1
print('LAGEN ZURUECK', zurueck, 'von', len(UNTER), 'bedeckten Ecken')
# Pruefer 21:12 (Vergleich mit/ohne Umhang, ohne Kettenhemd): die Schulterspitzen des Kettenhemds stachen durch den Umhang; Umhang und
# Spangen ueber der Brust UMHANG_AUF m nach aussen (8 mm: weg). OHNE_TEIL=<teil> laesst einen Teil weg (nur zur Ursachensuche)
UA = float(os.environ.get('UMHANG_AUF', '0.008'))
if UA > 0 and 'cloak' in TEILNAMEN:
    NR = normalen(VK3); cz = QR_MAT['spine_03'].translation.z if 'spine_03' in QR_MAT else 1.3
    m = np.isin(LT, [TEILNAMEN.index(t) for t in ('cloak', 'clasp') if t in TEILNAMEN]) & (VK3[:, 2] > cz - 0.05)
    VK3[m] += NR[m] * UA * np.clip((VK3[m, 2:3] - (cz - 0.05)) / 0.1, 0, 1)
    print('UMHANG AUF', int(m.sum()), 'Ecken')
umhang_dbg(VK3, 'Ende')
# 2074 Ursache Flanke (Messung flanke_2074.gd am Stand 646af8316: Kleid in der Ruhelage 6-9 cm seitlich über der Rumpfhaut): eng
# anliegende Ecken im Rumpfband der Ruhelage (Hüfte + 8 cm bis Oberarmgelenk - 6 cm, ohne Umhang), die seitlich mehr als 3 cm über der
# Haut des Kaufkörpers liegen; je Teil Zahl, mittlerer Armanteil, und wie viele davon in unserer Haltung (Arme hängend) näher am Arm als am Rumpf lagen
_QR8 = np.array([(np.linalg.inv(np.tensordot(WQ[k], SA, axes=1)) @ np.r_[QV[k], 1.0])[:3] for k in range(len(QV))])   # Kaufkörper vor dem Abbau, in Ruhelage
_rumpf8 = WQ[:, [k for k, nm in enumerate(Q_KN) if nm.startswith(('spine', 'pelvis'))]].sum(1) > 0.5
_mx8 = 0.5 * (QP_MAT['upperarm_l'].translation.x + QP_MAT['upperarm_r'].translation.x)
_zo8 = min(QP_MAT[n].translation.z for n in ('upperarm_l', 'upperarm_r')) - 0.06; _zu8 = QP_MAT['pelvis'].translation.z + 0.08
def _flanke8(V, W, tag):
    raus = {}
    for i in np.where(ENG_K & (V[:, 2] > _zu8) & (V[:, 2] < _zo8))[0]:
        sch = (_QR8[:, 2] > V[i, 2] - 0.02) & (_QR8[:, 2] < V[i, 2] + 0.02) & _rumpf8 & (np.sign(_QR8[:, 0] - _mx8) == np.sign(V[i, 0] - _mx8))
        if not sch.any(): continue
        ueber = abs(V[i, 0] - _mx8) - np.abs(_QR8[sch, 0] - _mx8).max()
        if ueber > 0.03:
            r = raus.setdefault(TEILNAMEN[int(LT[i])], [0, 0.0, 0.0])
            r[0] += 1; r[1] += float(W[i, _ARM_Q].sum()); r[2] = max(r[2], float(ueber))
    print('ARM URSACHE 2074 %s %s Flanke Ruhelage: %s' % (tag, KENNUNG, ', '.join('%s %d Ecken über 3 cm über der Haut (bis %.1f cm, Armanteil im Mittel %.2f)'
          % (t, r[0], r[2] * 100, r[1] / r[0]) for t, r in sorted(raus.items())) or 'keine Ecke über 3 cm'))
_flanke8(VK3, WKq, 'vorher')
# 2074 Flanke in der Ruhelage (Messung: Kittel nach dem Gewichtswechsel noch 3-14 cm seitlich über der Rumpfhaut, Garrick 141, Bram 152
# Ecken): in unserer Haltung füllt unser Hemd den Raum zwischen Rumpf und hängendem Arm (dort vom Arm verdeckt); mit Rumpfgewichten bleibt
# es beim Armheben als Wulst an der Seite stehen. Eng anliegendes Kleid, das kein Armkleid ist und überwiegend am Rumpf hängt, rückt in der
# Ruhelage (Arme weit weg) zwischen Hüfte + 8 cm und Oberarmgelenk - 7 cm seitlich auf höchstens FLANKE_LUFT über die Rumpfhaut derselben
# Höhe und Seite; bis 4 cm darüber weich auslaufend (Übergang zum Ärmel). FLANKE_LUFT=0: aus
FLANKE_LUFT = float(os.environ.get('FLANKE_LUFT', '0.015'))
FLANKE_TEILE = tuple(os.environ.get('FLANKE_TEILE', 'chain').split(','))   # Rumpfkleid (Kittel, Kettenhemd); Gürtel und Hose bleiben
_n_fl = 0; _n_ae = 0; _gel8 = _zo8 + 0.06
_fl1 = float(os.environ.get('FLANKE_VOLL', '0.07')); _fl0 = float(os.environ.get('FLANKE_NULL', '0.03'))   # Stauchen voll bis Oberarmgelenk - _fl1, aus ab - _fl0   # Oberarmgelenk
if _robust and FLANKE_LUFT > 0:
    # gestaucht statt abgeschnitten (abgeschnitten legten sich Vorder- und Rückseite übereinander, Innenseite sichtbar): je Höhe (±2 cm) und
    # Seite wird der seitliche Abstand zwischen 70 % der Hautbreite und dem äußersten Kleid linear auf 70 % bis Haut + FLANKE_LUFT abgebildet
    FLANKE_AERMEL = float(os.environ.get('FLANKE_AERMEL', '0'))
    _kae = np.where(np.isin(_teil8, ARMKLEID) & (VK3[:, 2] > _zu8) & (VK3[:, 2] < _gel8 - _fl0))[0] if FLANKE_AERMEL > 0 else np.array([], int)
    _kan = np.where(ENG_K & np.isin(_teil8, FLANKE_TEILE) & (VK3[:, 2] > _zu8) & (VK3[:, 2] < _gel8 - _fl0) & (WKq[:, _ARM_Q].sum(1) < float(os.environ.get('FLANKE_ARM', '0.5'))))[0]
    # Haut- und Kleidbreite je cm Höhe und Seite, über ±FLANKE_GLATT gemittelt (sprang die Abbildung von Höhe zu Höhe, klappten Dreiecke um)
    _neu8 = VK3.copy(); _gl8 = float(os.environ.get('FLANKE_GLATT', '0.05'))
    _zz = np.arange(_zu8 - 0.1, _gel8 + 0.1, 0.01)
    for sd in (-1.0, 1.0):
        _ks = _kan[np.sign(VK3[_kan, 0] - _mx8) == sd]
        _hs = _rumpf8 & (np.sign(_QR8[:, 0] - _mx8) == sd)
        h_z = np.array([np.abs(_QR8[_hs & (np.abs(_QR8[:, 2] - z) < 0.02), 0] - _mx8).max(initial=-1.0) for z in _zz])
        a_z = np.array([np.abs(VK3[_ks[np.abs(VK3[_ks, 2] - z) < 0.02], 0] - _mx8).max(initial=-1.0) for z in _zz])
        glatt = lambda y: np.array([np.nanmean(y[np.abs(_zz - z) <= _gl8]) if np.isfinite(y[np.abs(_zz - z) <= _gl8]).any() else np.nan for z in _zz])
        h_z[h_z < 0] = np.nan; a_z[a_z < 0] = np.nan
        h_z = glatt(h_z); a_z = glatt(a_z)
        for i in _ks:
            haut_ = np.interp(VK3[i, 2], _zz, h_z); aussen = np.interp(VK3[i, 2], _zz, a_z)
            if not (np.isfinite(haut_) and np.isfinite(aussen)): continue
            grenze = haut_ + FLANKE_LUFT; ab = 0.7 * haut_; x_ = abs(VK3[i, 0] - _mx8)
            if aussen <= grenze or x_ <= ab: continue
            k_ = float(np.clip((_gel8 - _fl0 - VK3[i, 2]) / (_fl1 - _fl0), 0.0, 1.0))   # 1 bis Oberarmgelenk - 7 cm, 0 bei - 3 cm
            x_neu = ab + (x_ - ab) * (grenze - ab) / (aussen - ab)
            _neu8[i, 0] = _mx8 + sd * (x_ + (x_neu - x_) * k_); _n_fl += 1
        # 2074 Ärmelansatz (Sokrates 29.11., 16:05; Bild Wiebke 15:22: Kerbe im Kittel neben dem hängenden Oberarm, Bram): der Ärmel
        # setzt in der Ruhelage am alten Rand des Kittels an; rückt nur der Kittel, klafft unter der Achsel die Kerbe. Ärmelecken derselben
        # Höhe und Seite bis FLANKE_AERMEL außerhalb des alten Kittelrands rücken um denselben Weg wie der Rand, nach außen auslaufend
        for i in _kae[np.sign(VK3[_kae, 0] - _mx8) == sd]:
            haut_ = np.interp(VK3[i, 2], _zz, h_z); aussen = np.interp(VK3[i, 2], _zz, a_z)
            if not (np.isfinite(haut_) and np.isfinite(aussen)): continue
            grenze = haut_ + FLANKE_LUFT; ab = 0.7 * haut_; x_ = abs(VK3[i, 0] - _mx8)
            if aussen <= grenze or x_ <= ab or x_ >= aussen + FLANKE_AERMEL: continue
            k_ = float(np.clip((_gel8 - _fl0 - VK3[i, 2]) / (_fl1 - _fl0), 0.0, 1.0))
            ab_ = float(np.clip((aussen + FLANKE_AERMEL - x_) / FLANKE_AERMEL, 0.0, 1.0))
            x_neu = ab + (min(x_, aussen) - ab) * (grenze - ab) / (aussen - ab) if x_ < aussen else grenze
            weg = (x_neu - min(x_, aussen)) * (1.0 if x_ < aussen else ab_)
            _neu8[i, 0] = _mx8 + sd * (x_ + weg * k_); _n_ae += 1
    if os.environ.get('FLANKE_DBG'):
        _d = np.linalg.norm(_neu8 - VK3, axis=1); _st = {}
        for f_ in KF:
            for j_ in range(len(f_)):
                a_, b_ = f_[j_], f_[(j_ + 1) % len(f_)]
                dd = abs(_d[a_] - _d[b_]); l_ = float(np.linalg.norm(VK3[a_] - VK3[b_]))
                if dd > 0.02:
                    key = (str(_teil8[a_]), str(_teil8[b_]), int(round((VK3[a_, 2] - _gel8) * 100 / 2)) * 2)
                    r = _st.setdefault(key, [0, 0.0]); r[0] += 1; r[1] = max(r[1], dd)
        for k_ in sorted(_st): print('FLANKE DBG', k_, _st[k_])
        np.savez(os.environ['FLANKE_DBG'] + '/' + KENNUNG + '.npz', alt=VK3, neu=_neu8, teil=_teil8, arm=WKq[:, _ARM_Q].sum(1), eng=ENG_K, kf=np.array([f_[:3] for f_ in KF]), qr=_QR8, rumpf=_rumpf8, mx=_mx8, gel=_gel8, zu=_zu8)
    VK3 = _neu8
print('ARM FLANKE 2074 %d Ecken in der Ruhelage auf die Rumpfhaut (+%.1f cm), %d Ärmelecken am Ansatz mit' % (_n_fl, FLANKE_LUFT * 100, _n_ae))
_flanke8(VK3, WKq, 'Zweig')
kme.vertices.foreach_set('co', VK3.ravel())
# 1515 (Chef 17.11., 07:32, Hauptmenü: „weißes Etwas“ vor dem Schild der Wachsoldatin): lange Flächen des Kettenhemds spannten in der
# Ruhe der Kauffigur (T-Haltung) vom Ärmelsaum am Ellbogen bis an die Seite des Rumpfs (Messung tests/achsel_1515.gd: Dreiecke mit Ecken
# an Unterarm und Rumpf, 20-30 cm lang); ging der Arm vom Körper weg, wurden sie als heller Streifen vom Gürtel zum Arm sichtbar. Flächen,
# deren Ecken (größtes Gewicht) an Unterarm oder Hand und zugleich an Becken/Rumpf hängen und die länger als ACHSEL_LANG sind, fallen weg
ACHSEL_LANG = float(os.environ.get('ACHSEL_LANG', '0.12'))
_dom = WKq.argmax(1)
_arm = np.isin(_dom, [Q_KN.index(n) for n in Q_KN if n.startswith(('lowerarm_', 'hand_'))])
_rumpf = np.isin(_dom, [Q_KN.index(n) for n in Q_KN if n == 'pelvis' or n.startswith('spine')])
_bm = bmesh.new(); _bm.from_mesh(kme); _bm.verts.ensure_lookup_table()
_weg = []
for f_ in _bm.faces:
    ix_ = [v.index for v in f_.verts]
    if not (_arm[ix_].any() and _rumpf[ix_].any()): continue
    P_ = VK3[ix_]
    if max(np.linalg.norm(P_[i] - P_[(i + 1) % len(P_)]) for i in range(len(P_))) > ACHSEL_LANG: _weg.append(f_)
bmesh.ops.delete(_bm, geom=_weg, context='FACES_ONLY')
_bm.to_mesh(kme); _bm.free()
print('ACHSEL 1515', len(_weg), 'lange Flaechen Arm-Rumpf weg')
for g in list(kleid.vertex_groups): kleid.vertex_groups.remove(g)
for j, n in enumerate(Q_KN):
    idx = np.where(WKq[:, j] > 1e-3)[0]
    if not len(idx): continue
    g = kleid.vertex_groups.new(name=n)
    for i in idx: g.add([int(i)], float(WKq[i, j]), 'REPLACE')
for m in list(kleid.modifiers): kleid.modifiers.remove(m)
kleid.parent = qa
md = kleid.modifiers.new('Armature', 'ARMATURE'); md.object = qa
# 376.1 Magier: OHNE_TEIL=pants (Liste mit Komma; trachten.json „ohne“): unter der Robe stach die Hose im Lauf durch (pruef_tracht.py Jog 36)
ohne = [t for t in os.environ.get('OHNE_TEIL', '').split(',') if t in TEILNAMEN]
if ohne or KOPF_WEG.any():   # 475 Lauf 2: dazu was im Kopf liegt (KOPF_FREI)
    bm = bmesh.new(); bm.from_mesh(kme); bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.verts[i] for i in np.where(np.isin(LT, [TEILNAMEN.index(t) for t in ohne]) | KOPF_WEG)[0]], context='VERTS')
    bm.to_mesh(kme); bm.free(); print('OHNE', ohne, 'Kopf', int(KOPF_WEG.sum()), 'Ecken')
# 376.1 Urteil Tracht (Chef 01.11., 20:2x, Wachsoldat: „da kommt immer ein Farbstreifen durch den Umhang durch“): die hintere Bahn des
# Wappenrocks folgt den Oberschenkeln, der Umhang nicht; sie stach auf Gesaesshoehe 1-2 cm durch (pruef_flecken.py, Strahl von hinten:
# Wappenrock vor dem Umhang, in jeder Bewegung, auch ohne Abbau). Unter dem Umhang sieht sie niemand: mit Umhang faellt sie weg
if 'cloak' in TEILNAMEN and 'tabard' in TEILNAMEN and os.environ.get('RUECKBAHN') != '1':
    bm = bmesh.new(); bm.from_mesh(kme); bm.verts.ensure_lookup_table(); LT2 = np.zeros(len(kme.vertices), dtype=int)
    kme.attributes['teil'].data.foreach_get('value', LT2)
    py = QR_MAT['pelvis'].translation.y if 'pelvis' in QR_MAT else 0.0
    hinten = [v for v in bm.verts if LT2[v.index] == TEILNAMEN.index('tabard') and v.co.y > py]
    bmesh.ops.delete(bm, geom=hinten, context='VERTS'); bm.to_mesh(kme); bm.free()
    print('RUECKBAHN WEG', len(hinten), 'Ecken')
# 463 (Chef 01.11., 20:3x: „der Umhang wieder überall durchschimmert … DAUERPROBLEM“): wie der Koerper unter der Kleidung (7) fallen auch
# Unterlagen weg, die eine Oberlage in der Ruhelage binnen 3 cm laengs ihrer Normale deckt; sonst stechen sie in Bewegung durch
# (Umhang liegt 5-25 mm am Arm). Gemessen mit pruef_flecken WEG, Laeufe 41442266720, 41445338659: nur Aermel weg, dann sticht die Kette
# durch (Wache Mann 624 -> 1414); Aermel und Kette weg: Wache Mann 6909 -> 5701, Frau 5441 -> 4940, Aermel 2958 -> 1118, keine Loecher.
# UNTER_WEG=<teil>:<oben+oben>:<m>&… (leer: aus)
# 463 Messlauf 41517895812 (pruef_flecken WEG1..5, am gebauten Modell mit RUECK 0,04): Robe unter Guertel weg Robe Mann 12347 -> 10707,
# Frau 17382 -> 15058; Hose und Guertel unter dem Umhang weg Wache Frau 4832 -> 4208, Mann 5844 -> 5556; Aermel und Kette 5 statt 3 cm
# Wache Mann 5556 -> 4367 (Aermel 1353 -> 387), Frau 4208 -> 4131; keine Loecher dazu. Stiefel unter der Robe und Haut unter Kette und
# Kragen: kaum Wirkung (Robe Stiefel 1130 -> 1067), nicht eingebaut. „:beide“ hinten: auch Oberlage hinter der Flaeche (Guertel in der Robe)
# 1653 (Thessa, durchstich_1631 Kleid#15/#16>Kleid#14 1,5 m): die Spangen (held3 'clasp') sitzen halb im Umhang und stachen in
# Bewegung durch ihn; ihre Hälfte unter dem Umhang weg. 1654 (Rowena, Kleid#0>Kleid#9 0,9 m): an der Hüfte lag der Rock (robe) über
# den Rändern der Schürze (apron), braune Zacken auf der Schürze; Rock unter und über der Schürze binnen 3 cm weg (die Schürze deckt dort)
UNTER_WEG = os.environ.get('UNTER_WEG', 'sleeves:chain+cloak+robe:0.05&chain:cloak:0.05&pants:cloak+robe+tabard:0.03&belt:cloak:0.03'
                           '&robe:belt+buckle+cuff:0.03:beide&sleeves:cuff:0.03&clasp:cloak:0.08&robe:apron:0.03:beide&chain:apron:0.03:beide')
if UNTER_WEG:
    LT3 = np.zeros(len(kme.vertices), dtype=int); kme.attributes['teil'].data.foreach_get('value', LT3)
    _W = [kleid.matrix_world @ v.co for v in kme.vertices]; _N = kleid.matrix_world.to_3x3()
    unter_weg = set()
    unter_von = {}   # 431h UNTER_MARKE=1: Flaeche -> Teil darueber (statt weg; held_klassen.py zeigt sie, wenn das Teil darueber fehlt)
    for _a in [x for x in UNTER_WEG.split('&') if x]:
        _t, _o, _m = _a.split(':')[:3]; _m = float(_m); _beide = _a.endswith(':beide')
        if _t not in TEILNAMEN: continue
        _ti = TEILNAMEN.index(_t); _oi = [TEILNAMEN.index(x) for x in _o.split('+') if x in TEILNAMEN]
        _ob = [p_ for p_ in kme.polygons if LT3[p_.vertices[0]] in _oi]
        if not _ob: continue
        _bv = BVHTree.FromPolygons(_W, [tuple(p_.vertices) for p_ in _ob])
        _n0 = len(unter_weg)
        for p_ in kme.polygons:
            if LT3[p_.vertices[0]] != _ti: continue
            c_ = sum((_W[i] for i in p_.vertices), Vector()) / len(p_.vertices)
            n_ = (_N @ p_.normal).normalized()
            _h = _bv.ray_cast(c_ + n_ * 0.0005, n_, _m)
            if _h[0] is None and _beide: _h = _bv.ray_cast(c_ - n_ * 0.0005, -n_, _m)
            if _h[0] is not None:
                unter_weg.add(p_.index)
                unter_von.setdefault(p_.index, int(LT3[_ob[_h[2]].vertices[0]]) + 1)
        print('UNTER WEG', _a, len(unter_weg) - _n0, 'Flaechen')
    if unter_weg and os.environ.get('UNTER_MARKE') == '1':
        at = kme.attributes.new('unter_von', 'INT', 'FACE')
        uv_ = np.zeros(len(kme.polygons), dtype=np.int32)
        for i_, t_ in unter_von.items(): uv_[i_] = t_
        at.data.foreach_set('value', uv_)
        print('UNTER MARKE', len(unter_von), 'Flaechen')
    elif unter_weg:
        bm = bmesh.new(); bm.from_mesh(kme); bm.faces.ensure_lookup_table()
        bmesh.ops.delete(bm, geom=[bm.faces[i] for i in sorted(unter_weg)], context='FACES'); bm.to_mesh(kme); bm.free()

dr = sum(len(o.data.polygons) for o in qnetze + [kleid])
info = {'kennung': KENNUNG, 'koerper': KOERPER, 'kopf': KOPF or KOERPER, 'haar': HAAR, 'bart': BART, 'form': KO.form_aus(FORM), 'haut': HAUT, 'stoppeln': STOPPELN, 'farbe': FARBE,
        'hoehe_m': round(float(hoehe_q), 3), 'kleidung_hinaus': raus, 'koerper_verdeckt': int(verdeckt.sum()), 'flaechen': dr}
json.dump(info, open(os.path.join(ZIEL, KENNUNG + '.json'), 'w'), indent=1, ensure_ascii=False)
bpy.ops.object.select_all(action='DESELECT')
for o in [qa, kleid] + qnetze: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(ZIEL, KENNUNG + '.glb'), export_format='GLB', use_selection=True,
                          export_animations=False, export_apply=False, export_skins=True, export_vertex_color='ACTIVE')   # 376.1: Kettenmarke (alpha) in COLOR_0 wie rig.py; sonst zweite Schicht, Godot liest COLOR nur aus der ersten
print('KAUFKLEID OK', KENNUNG, info)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ZIEL, KENNUNG + '.blend'))   # fuer pruef_tracht.py (Kennung 'teil')
