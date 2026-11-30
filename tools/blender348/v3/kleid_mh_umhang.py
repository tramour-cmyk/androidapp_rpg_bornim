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
for i in range(len(W)):
    if kap[i] or (W[i, 1] - mitte_y) * hinten <= 0: continue
    w = Vector(W[i])
    if bv.ray_cast(w, Vector((0, hinten, 0)), UMHANG_HINTEN)[0] is None and bv.ray_cast(w, Vector((0, -hinten, 0)), UMHANG_HINTEN)[0] is None:
        continue
    h = bl.find_nearest(w)
    if h[0] is None: continue
    if strick[i]: D[i] = np.array(h[0] + h[1].normalized() * STRICK_AUF) - W[i]; n_c += 1; continue
    ziel = np.array(h[0] + h[1].normalized() * UMHANG_AUF)
    if np.linalg.norm(ziel - W[i]) > np.linalg.norm(D[i]): D[i] = ziel - W[i]; n_b += 1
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
if not kl.data.shape_keys: kl.shape_key_add(name='Basis', from_mix=False)
B = np.empty(len(W) * 3); kl.data.shape_keys.key_blocks['Basis'].data.foreach_get('co', B)
Mi = np.array(kl.matrix_world.inverted())
sk = kl.shape_key_add(name='unter_CLOAK', from_mix=False)
sk.data.foreach_set('co', (B.reshape(-1, 3) + D @ Mi[:3, :3].T).ravel())
print('UMHANG UNTER', kl.name, n_a + n_b + n_c + n_d, 'Ecken, davon auf den Koerper', n_b, 'Strick unter die Kutte', n_c, 'Messliste unter die Haut', n_d, 'von', int(strick.sum()), 'Kapuze ausgenommen', int(kap.sum()), 'Versatz Kopf', tuple(round(x, 3) for x in vs))
for o in he + um: bpy.data.objects.remove(o)
bpy.ops.object.select_all(action='DESELECT'); kl.select_set(True); arm.select_set(True)
bpy.ops.export_scene.gltf(filepath=AUS, export_format='GLB', use_selection=True, export_animations=False, export_apply=False, export_skins=True, export_morph=True)
print('KLEID_MH_UMHANG OK', AUS, 'Ecken/Flaechen vorher', vorher, 'nachher', (len(kl.data.vertices), len(kl.data.polygons)), os.path.getsize(AUS))
