# 2045 (Sokrates 29.11., 15:08, Weg A): Schritt 8 von kleid_mh.py nach dem Bau: Formschluessel „unter_CLOAK“ an der fertigen Kutte
# (Teil_<KENNUNG> in <datei>_<G>.glb), wie held_klassen.py umhang_unter (1569) fuer die Trachten. Godot setzt ihn, wenn ein fremdes
# Umhangteil haengt (heldfigur.gd kleide: fremd_platz CLOAK). Bild 2045-kutte-umhang: die Kutte stach an Schulter und Flanke durch
# den Umhang (durchstich_1631 KLOSTER_M+Umhang durch 27, Grenze 19).
#  (a) Ecke unter dem Umhang (entlang der Normale bis UMHANG_SUCH) oder bis UMHANG_DURCH davor: hinter ihn (UMHANG_LUFT)
#  (b) Ecke auf der Rueckseite, hinter oder vor der (bis UMHANG_HINTEN) der Umhang liegt: auf den Kaufkoerper (UMHANG_AUF), ausser der
#      Kapuze (Gewicht an Kopf und Hals): sie bleibt ueber dem Kopf, sonst faellt sie auf die Schultern
#  (c) Strick (Ecken im Bildstreifen des Stricks, STRICK_UV) auf der Rueckseite wie (b), aber unter die Kutte (STRICK_AUF unter der
#      Haut): mit UMHANG_AUF lag er 1-4 mm unter dem Umhang und stach in Stehen_2 am Ruecken durch (Pruefer 29.11., 18:45)
#  (d) Ecken aus der Messliste LISTE (umhang_kutte_2045.gd LISTE=1: in Stehen, Stehen_2, Gehen vor dem Umhang, Pruefer 30.11., 08:25:
#      Frau Saum hinten unten, Mann oberer Ruecken; der Schluessel galt nur in der Ruhelage): bis LISTE_VOR vorstehend, nicht Kapuze,
#      nicht vorn: unter die Haut (LISTE_AUF, tiefer um das Vorstehen, hoechstens bis vor die Knochenachse), Leib ist unter der Kutte ausgeblendet
# Umhang: Schrankteil UMHANG des Spiels (godot/daten/schrank_<G>_UMHANG.bin), Kopfknochen auf den der Kutte wie umhang_unter.
# Werte wie held_klassen.py; Messung 2045 (Punkte Kleidung vor dem Umhang, hinten seitlich, Stehen/Stehen_2): ohne Schluessel
# M 257/302, W 503/502; so 74/111, 112/112; alt Novizenkutte 68/88, 48/49; DURCH 0,10, LUFT 0,015, KAPUZE_GEWICHT 0,7 nicht besser.
# Aufruf: KUTTE=<mh_kutte_M.glb> HELD=<held_KLOSTER_M.bin> UMHANG=<schrank_M_UMHANG.bin> [LISTE=kutte_umhang_M.txt] [AUS=<datei>] bl/bin/python -I kleid_mh_umhang.py
import bpy, os
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

KUTTE = os.environ['KUTTE']
HELD = os.environ['HELD']
UMHANG = os.environ['UMHANG']
AUS = os.environ.get('AUS', KUTTE)
UMHANG_SUCH = float(os.environ.get('UMHANG_SUCH', '0.05'))    # wie held_klassen.py
UMHANG_DURCH = float(os.environ.get('UMHANG_DURCH', '0.06'))
UMHANG_LUFT = float(os.environ.get('UMHANG_LUFT', '0.008'))
UMHANG_HINTEN = float(os.environ.get('UMHANG_HINTEN', '0.5'))
UMHANG_AUF = float(os.environ.get('UMHANG_AUF', '0.006'))
KAPUZE = ('Head', 'neck_01')
STRICK_UV = tuple(float(x) for x in os.environ.get('STRICK_UV', '0,0.94,0.48,1').split(','))   # u0,v0,u1,v1 (Bild 2045 tex)
STRICK_AUF = float(os.environ.get('STRICK_AUF', '-0.005'))
LISTE = os.environ.get('LISTE', '')
LISTE_VOR = float(os.environ.get('LISTE_VOR', '0.10'))
LISTE_AUF = float(os.environ.get('LISTE_AUF', '-0.01'))
LISTE_VORN = float(os.environ.get('LISTE_VORN', '0.02'))   # so weit vor der Mitte (Richtung vorn) gilt die Ecke noch als hinten
KAPUZE_GEWICHT = float(os.environ.get('KAPUZE_GEWICHT', '0.3'))   # so viel Gewicht an Kopf und Hals: Ecke gehoert zur Kapuze, (b) laesst sie stehen


def importiere(p):
    vorher = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=p)
    return [o for o in bpy.data.objects if o not in vorher]


def welt(o):   # Ecken in Weltlage, Ruhelage (ohne Formschluessel)
    M = np.array(o.matrix_world)
    V = np.array([v.co for v in o.data.vertices])
    return V @ M[:3, :3].T + M[:3, 3]


def bvh(objs, versatz=Vector()):
    P, F = [], []
    for o in objs:
        n = len(P)
        P += [Vector(v) + versatz for v in welt(o)]
        F += [[n + i for i in p.vertices] for p in o.data.polygons]
    return BVHTree.FromPolygons(P, F) if F else None


def kopf(arm): return arm.matrix_world @ arm.data.bones['Head'].head_local


bpy.ops.wm.read_factory_settings(use_empty=True)
ku = importiere(KUTTE)
arm = next(o for o in ku if o.type == 'ARMATURE')
kl = next(o for o in ku if o.type == 'MESH' and o.name.startswith('Teil_'))
vorher = (len(kl.data.vertices), len(kl.data.polygons))
he = importiere(HELD)
leib = [o for o in he if o.type == 'MESH' and o.name.startswith('Leib_')]
um = importiere(UMHANG)
ua = next((o for o in um if o.type == 'ARMATURE'), None)
umn = [o for o in um if o.type == 'MESH' and not o.name.startswith('Icosphere')]
vs = (kopf(arm) - kopf(ua)) if ua and 'Head' in ua.data.bones else Vector()
bv = bvh(umn, vs)
bl = bvh(leib)
mitte_y = float(np.mean(np.concatenate([welt(o)[:, 1] for o in leib])))
hinten = 1.0 if float(np.mean(np.concatenate([welt(o)[:, 1] for o in umn]))) + vs.y > mitte_y else -1.0

W = welt(kl)
Mn = np.array(kl.matrix_world.to_3x3().inverted().transposed())
N = np.array([v.normal for v in kl.data.vertices]) @ Mn.T
N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
gi = {kl.vertex_groups[n].index for n in KAPUZE if n in kl.vertex_groups}
kap = np.array([sum(g.weight for g in v.groups if g.group in gi) >= KAPUZE_GEWICHT for v in kl.data.vertices])
if os.environ.get('KAPUZE_STUECK', '1') == '1':   # 2045 (08.12.): Kapuze = das Stueck mit der hoechsten Ecke, nicht nach Gewicht (der Kragen am Hals blieb sonst stehen und stach durch den Umhang)
    nbk = [[] for _ in range(len(W))]
    for e in kl.data.edges: nbk[e.vertices[0]].append(e.vertices[1]); nbk[e.vertices[1]].append(e.vertices[0])
    # Ecken an gleicher Stelle (Naehte der Textur) gehoeren zusammen
    ort = {}
    for i in range(len(W)): ort.setdefault(tuple(np.round(W[i] * 20000).astype(int)), []).append(i)
    for l in ort.values():
        for j in l[1:]: nbk[l[0]].append(j); nbk[j].append(l[0])
    kap = np.zeros(len(W), bool); st = [int(np.argmax(W[:, 2]))]; kap[st[0]] = True
    while st:
        i = st.pop()
        for j in nbk[i]:
            if not kap[j]: kap[j] = True; st.append(j)
    # nur ueber dem Halsgelenk: der Ansatz der Kapuze auf den Schultern geht wie die Kutte unter den Umhang (er lag ueber den Spangen
    # des Umhangs, die in Bewegung durchstachen)
    if 'neck_01' in arm.data.bones:
        kap &= W[:, 2] > (arm.matrix_world @ arm.data.bones['neck_01'].head_local).z + float(os.environ.get('KAPUZE_AB', '0.03'))
D = np.zeros_like(W); n_a = 0; n_b = 0; n_c = 0
uvl = kl.data.uv_layers.active.data
strick = np.zeros(len(W), bool)
for p in kl.data.polygons:
    for li, vi in zip(p.loop_indices, p.vertices):
        u, v = uvl[li].uv
        if STRICK_UV[0] <= u <= STRICK_UV[2] and STRICK_UV[1] <= v <= STRICK_UV[3]: strick[vi] = True
for i in range(len(W)):
    w = Vector(W[i]); nv = Vector(N[i])
    h = bv.ray_cast(w + nv * 0.0005, nv, UMHANG_SUCH)
    if h[0] is not None and h[3] < UMHANG_LUFT: D[i] = -N[i] * (UMHANG_LUFT - h[3]); n_a += 1; continue
    if h[0] is not None: continue
    h = bv.ray_cast(w - nv * 0.0005, -nv, UMHANG_DURCH)
    if h[0] is not None: D[i] = -N[i] * (h[3] + UMHANG_LUFT); n_a += 1
auf = np.zeros(len(W), bool)   # Ecke liegt unter dem Umhang (Schritt b, c)
hoehe = np.full(len(W), 9.0)   # Umhang ueber der Haut an dieser Ecke (m)
UMHANG_IN = float(os.environ.get('UMHANG_IN', '0.05'))
UMHANG_UEBER = float(os.environ.get('UMHANG_UEBER', '0.30'))
for i in range(len(W)):
    if kap[i]: continue
    w = Vector(W[i])
    h = bl.find_nearest(w)
    if h[0] is None: continue
    # 2045 (08.12.): ueberall, wo ueber der Haut darunter der Umhang liegt (Strahl von der Haut entlang ihrer Normale bis UMHANG_UEBER),
    # nicht nur am Ruecken: Schulterring und Rock an der Huefte stachen in Bewegung durch den Umhang (durchstich_1631)
    # Hoehe des Umhangs ueber der Haut (negativ: er schneidet schon in der Ruhelage in die Schulter): Strahl von aussen zur Haut und UMHANG_IN darunter
    hn_ = h[1].normalized()
    tr_ = bv.ray_cast(h[0] + hn_ * UMHANG_UEBER, -hn_, UMHANG_UEBER + UMHANG_IN)
    ueber = tr_[0] is not None
    if ueber: hoehe[i] = UMHANG_UEBER - tr_[3]
    if not ueber and bv.ray_cast(w, (h[0] - w).normalized(), max((h[0] - w).length, 0.001))[0] is not None: ueber = True   # Umhang zwischen Ecke und Haut (weiter Rock ueber dem Umhangzipfel)
    ruecken = (W[i, 1] - mitte_y) * hinten > 0 and (bv.ray_cast(w, Vector((0, hinten, 0)), UMHANG_HINTEN)[0] is not None or bv.ray_cast(w, Vector((0, -hinten, 0)), UMHANG_HINTEN)[0] is not None)
    if not (ueber or ruecken): continue
    auf[i] = True
    if strick[i]: D[i] = np.array(h[0] + h[1].normalized() * STRICK_AUF) - W[i]; n_c += 1; continue
    ziel = np.array(h[0] + h[1].normalized() * min(UMHANG_AUF, hoehe[i] - UMHANG_LUFT))
    if np.linalg.norm(ziel - W[i]) > np.linalg.norm(D[i]): D[i] = ziel - W[i]; n_b += 1
# 2045 (08.12.): was den Umhang in der Ruhelage noch deckt (Strahl von jeder Umhangecke entlang ihrer Normale bis UMHANG_DECKT trifft die
# Kutte von innen: weiter Rock ueber dem Umhangzipfel, Aermel ueber dem Umhangrand), ebenfalls darunter: erst auf die Haut, in den
# naechsten Runden je UMHANG_SCHRITT tiefer
UMHANG_DECKT = float(os.environ.get('UMHANG_DECKT', '0.08'))
UMHANG_SCHRITT = float(os.environ.get('UMHANG_SCHRITT', '0.015'))
UP, UN = [], []
SEITE = float(os.environ.get('SEITE', '-1'))
for o in [o for o in um if o.type == 'MESH']:   # alle Netze des Umhangs, auch die Spangen
    Mo = np.array(o.matrix_world.to_3x3().inverted().transposed())
    UP += [Vector(v) + vs for v in welt(o)]; UN += [Vector(np.array(v.normal) @ Mo.T).normalized() for v in o.data.vertices]
TRI = [list(p.vertices) for p in kl.data.polygons]
n_e = 0; extra = np.zeros(len(W))
for runde in range(4):
    P = W + D
    bk = BVHTree.FromPolygons([Vector(v) for v in P], TRI)
    treffer = set()
    for up, un_ in zip(UP, UN):
        loc, hn, fi, dist = bk.ray_cast(up + un_ * 0.001, un_, UMHANG_DECKT)
        if loc is None or hn.dot(un_) * SEITE <= 0: continue
        treffer.update(j for j in TRI[fi] if not kap[j])
    if not treffer: break
    for i in treffer:
        h = bl.find_nearest(Vector(W[i]))
        if h[0] is None: continue
        if auf[i]: extra[i] += UMHANG_SCHRITT
        auf[i] = True
        D[i] = np.array(h[0] + h[1].normalized() * (min(UMHANG_AUF, hoehe[i] - UMHANG_LUFT) - extra[i])) - W[i]
    n_e += len(treffer)
print('UMHANG GEDECKT', n_e, 'Ecken in', runde + 1, 'Runden')
# 2045 (08.12.): der Umhang (fuer die Wachtracht gebaut) schneidet in Bewegung in Schulter und Oberarm; Kutte auf der Haut stach dort
# weiter durch. Verdeckte Ecken (Schritt b), die mehr als einen Ring vom sichtbaren Rest entfernt sind, deshalb unter die Haut
# (UMHANG_TIEF, hoechstens bis 5 mm vor die Knochenachse; der Leib unter der Kutte ist ausgeblendet). Regel statt Messliste (d).
UMHANG_TIEF = float(os.environ.get('UMHANG_TIEF', '0'))
nb_ = [set() for _ in range(len(W))]
for e in kl.data.edges: nb_[e.vertices[0]].add(e.vertices[1]); nb_[e.vertices[1]].add(e.vertices[0])
ring = np.where(auf, 99, 0)   # Ringe vom sichtbaren Rest: 0 nicht verdeckt, 1 erste verdeckte Reihe ...
for r in range(1, 4):
    for i in np.nonzero(ring >= r)[0]:
        if any(ring[j] == r - 1 for j in nb_[i]): ring[i] = r
if UMHANG_TIEF > 0:
    n_t = 0
    for i in np.nonzero(ring >= 2)[0]:
        h = bl.find_nearest(Vector(W[i]))
        gw = max(((g.weight, kl.vertex_groups[g.group].name) for g in kl.data.vertices[i].groups), default=(0, ''))[1]
        tief = UMHANG_TIEF * min(1.0, (ring[i] - 1) / 2.0)
        if gw in arm.data.bones:
            bo = arm.data.bones[gw]; a_ = arm.matrix_world @ bo.head_local; b_ = arm.matrix_world @ bo.tail_local
            t = max(0.0, min(1.0, (h[0] - a_).dot(b_ - a_) / max((b_ - a_).length_squared, 1e-9)))
            tief = min(tief, max(0.0, (h[0] - (a_ + (b_ - a_) * t)).length - 0.005))
        tief = max(tief, UMHANG_LUFT - hoehe[i]) if hoehe[i] < 9 else tief
        tief = max(tief, extra[i] - UMHANG_AUF)
        D[i] = np.array(h[0] - h[1].normalized() * tief) - W[i]; n_t += 1
    print('UMHANG TIEF', n_t, 'Ecken unter die Haut')
n_d = 0
if LISTE and os.path.exists(LISTE):
    for l in open(LISTE):
        if not l.strip() or l.startswith('#'): continue
        i, vor = int(l.split()[0]), float(l.split()[1])
        if vor > LISTE_VOR or kap[i] or (W[i, 1] - mitte_y) * hinten < -LISTE_VORN: continue
        h = bl.find_nearest(Vector(W[i]))
        if h[0] is None: continue
        # so tief unter die Haut, wie die Ecke vorstand (+ 1 cm), hoechstens bis 5 mm vor die Knochenachse (Umhang schneidet in den Oberarm)
        gw = max(((g.weight, kl.vertex_groups[g.group].name) for g in kl.data.vertices[i].groups), default=(0, ''))[1]
        tief = -LISTE_AUF
        if gw in arm.data.bones:
            bo = arm.data.bones[gw]; a = arm.matrix_world @ bo.head_local; b = arm.matrix_world @ bo.tail_local
            t = max(0.0, min(1.0, (h[0] - a).dot(b - a) / max((b - a).length_squared, 1e-9)))
            tief = max(tief, min(vor + 0.01, (h[0] - (a + (b - a) * t)).length - 0.005))
        D[i] = np.array(h[0] - h[1].normalized() * tief) - W[i]; n_d += 1
# Tiefe je Ecke, ab der sie ins Netz _R geht: UMHANG_REST_RING Reihen, am Aermel (Ober-/Unterarm ueber die Haelfte) schon UMHANG_REST_ARM
# (durchstich_1631 Mann mit Umhang, Stehen_2: Aermelansatz an der Schulter stach durch den Umhang, 22 statt hoechstens 21)
arm_g = [g.index for g in kl.vertex_groups if 'upperarm' in g.name or 'lowerarm' in g.name]
arm_w = np.array([sum(g.weight for g in v.groups if g.group in arm_g) for v in kl.data.vertices])
grenz = np.where(arm_w > 0.5, int(os.environ.get('UMHANG_REST_ARM', '1')), int(os.environ.get('UMHANG_REST_RING', '2')))
# Kontrolle: Umhangecken, die die fertige Kutte (mit Schluessel) in der Ruhelage noch deckt, und Kuttenecken, die der Umhang deckt
P = W + D
bk = BVHTree.FromPolygons([Vector(v) for v in P], [t for t in TRI if not all(ring[v] >= grenz[v] for v in t)])
rest_k = 0; rest_kap = 0; deck_f = set()
SICHT = [t for t in TRI if not all(ring[v] >= grenz[v] for v in t)]
for runde in range(8):   # bis nichts Sichtbares (ausser der Kapuze) mehr eine Umhangecke deckt
    SICHT = [t for t in SICHT if tuple(t) not in deck_f]
    bk = BVHTree.FromPolygons([Vector(v) for v in P], SICHT)
    neu_f = 0; rest_kap = 0
    for up, un_ in zip(UP, UN):
        loc, hn, fi, dist = bk.ray_cast(up + un_ * 0.001, un_, UMHANG_DECKT)
        if loc is None or hn.dot(un_) * SEITE <= 0: continue
        if runde == 0: rest_k += 1
        if all(kap[j] for j in SICHT[fi]): rest_kap += 1
        else: deck_f.add(tuple(SICHT[fi])); neu_f += 1   # Flaeche am Rand, die den Umhang trotz Schluessel noch deckt: auch ins Netz _R
    if neu_f == 0: break
print('UMHANG REST: Umhangecken unter der sichtbaren Kutte', rest_k, 'davon unter der Kapuze', rest_kap, '; Flaechen dazu ins Netz _R', len(deck_f))
if not kl.data.shape_keys: kl.shape_key_add(name='Basis', from_mix=False)
B = np.empty(len(W) * 3); kl.data.shape_keys.key_blocks['Basis'].data.foreach_get('co', B)
Mi = np.array(kl.matrix_world.inverted())
sk = kl.shape_key_add(name='unter_CLOAK', from_mix=False)
sk.data.foreach_set('co', (B.reshape(-1, 3) + D @ Mi[:3, :3].T).ravel())
# 2045 (09.12.): was mehr als UMHANG_REST_RING Reihen tief unter dem Umhang liegt, wird ein eigenes Netz „<Teil>_R“; das Spiel blendet
# es mit Umhang aus (heldfigur.gd MH_SCHRANK „unter_weg“). Unter die Haut gedrueckt stach es in Bewegung weiter durch den Umhang
# (er schneidet in Schulter und Oberarm) und deckte seine Spangen. Die Reihen am Rand bleiben mit dem Schluessel auf der Haut.
UMHANG_REST_RING = int(os.environ.get('UMHANG_REST_RING', '2'))
rest_n = ''
if UMHANG_REST_RING > 0:
    tief_f = [p.index for p in kl.data.polygons if all(ring[v] >= grenz[v] for v in p.vertices) or tuple(p.vertices) in deck_f]
    if tief_f:
        vorher_o = set(bpy.data.objects)
        bpy.ops.object.select_all(action='DESELECT'); kl.select_set(True); bpy.context.view_layer.objects.active = kl
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_mode(type='FACE'); bpy.ops.mesh.select_all(action='DESELECT'); bpy.ops.object.mode_set(mode='OBJECT')
        for fi in tief_f: kl.data.polygons[fi].select = True
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.separate(type='SELECTED'); bpy.ops.object.mode_set(mode='OBJECT')
        rest_o = next(o for o in bpy.data.objects if o not in vorher_o)
        rest_o.name = kl.name + '_R'; rest_o.data.name = kl.name + '_R'; rest_n = rest_o.name
    print('UMHANG NETZ', rest_n, len(tief_f), 'Flaechen tief unter dem Umhang')
print('UMHANG UNTER', kl.name, n_a + n_b + n_c + n_d, 'Ecken, davon auf den Koerper', n_b, 'Strick unter die Kutte', n_c, 'Messliste unter die Haut', n_d, 'von', int(strick.sum()), 'Kapuze ausgenommen', int(kap.sum()), 'Versatz Kopf', tuple(round(x, 3) for x in vs))
for o in he + um: bpy.data.objects.remove(o)
bpy.ops.object.select_all(action='DESELECT'); kl.select_set(True); arm.select_set(True)
if rest_n: bpy.data.objects[rest_n].select_set(True)
bpy.ops.export_scene.gltf(filepath=AUS, export_format='GLB', use_selection=True, export_animations=False, export_apply=False, export_skins=True, export_morph=True)
print('KLEID_MH_UMHANG OK', AUS, 'Ecken/Flaechen vorher', vorher, 'nachher', (len(kl.data.vertices), len(kl.data.polygons)), os.path.getsize(AUS))
