# 2121 (b) Probe, nur Werkzeug: zerlegt die gebauten Dateien in modulare Teile, ohne neuen Bau.
#   grund_<G>.glb   Grundkörper je Geschlecht aus der Heldentracht BAUER_<G> (Kopf mit Formreglern, Augen, Brauen, Leib_* in Stücken)
#   teil_<G>_<NETZ>.glb  Kaufteile, die mehrere Personen gleich tragen (gleiche Lage, z. B. Ranger-Stiefel)
#   kleid_<MODELL>.glb   was nur die Person trägt (Kleid mit eigenem Bild)
#   modular.json    je Person: Teile, Leibstücke, die ihre Kleidung deckt (Anteil der Leib-Ecken, die in ihrer zugeschnittenen Haut fehlen)
# Aufruf im Spielrepo: D=godot/daten AUS=<ordner> PERSONEN=L_bram_M,L_gwenna_W bl/bin/python -I tools/messung_2121/zerlege.py
import bpy, json, os, sys
import numpy as np
from mathutils.kdtree import KDTree
D = os.environ.get('D', 'godot/daten'); AUS = os.environ['AUS']
PERSONEN = os.environ.get('PERSONEN', 'L_bram_M,L_gwenna_W').split(',')
GRUND = os.environ.get('GRUND', 'BAUER')
HAUT = ('RegularMale', 'Female_Regular')
GLEICH = ('Eyes', 'Eyebrows')
DECKT_AB = 0.5   # wie held_klassen.py DECKT_AB: Leibstück weg, wenn so viel davon in der Haut der Person fehlt
os.makedirs(AUS, exist_ok=True)

def leer():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def lade(p):
    bpy.ops.import_scene.gltf(filepath=p)
    return [o for o in bpy.data.objects]

def welt(o):
    dg = bpy.context.evaluated_depsgraph_get()
    co = np.empty(len(o.data.vertices) * 3); o.data.vertices.foreach_get('co', co)
    M = np.array(o.matrix_world)
    return co.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]

def speichere(p, behalten):
    arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
    for o in list(bpy.data.objects):
        if o.type == 'MESH' and o.name not in behalten: bpy.data.objects.remove(o)
    bpy.ops.object.select_all(action='DESELECT')
    for o in bpy.data.objects: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=p, export_format='GLB', use_selection=True, export_animations=False, export_apply=False,
                              export_skins=True, export_morph=True, export_morph_normal=True, export_vertex_color='ACTIVE')
    print('ZERLEGE', os.path.basename(p), round(os.path.getsize(p) / 1e6, 2), 'MB', sorted(behalten))

info = {'personen': {}, 'grund': {}, 'teile': {}}
geteilt = {}   # (G, Netzname) -> Personen
NAH = 0.0005

def haut_von(k):
    leer(); objs = lade(os.path.join(D, 'held_%s.bin' % k))
    return welt(next(o for o in objs if o.type == 'MESH' and o.name.startswith(HAUT)))

def baum(W):
    kd = KDTree(len(W))
    for i, w in enumerate(W): kd.insert(w, i)
    kd.balance(); return kd

# Kopf: nur die Ecken des Grundkopfs, die ALLE Kaufpersonen des Geschlechts in ihrer zugeschnittenen Haut haben (gemeinsamer Kopf, geteilt);
# der Rest (Hals, Nacken unter Kragen, Kapuze, Tuch) wird Leib_HALS und je Person zugeschnitten wie die Leibstücke
alle = [k[:-4] for k in os.listdir(D) if k.startswith('held_L_') and k.endswith('.bin')]
alle = sorted(k[5:] for k in alle)
for g in sorted({k[-1] for k in PERSONEN}):
    baeume = [baum(haut_von(k)) for k in alle if k.endswith('_' + g)]
    leer(); objs = lade(os.path.join(D, 'held_%s_%s.bin' % (GRUND, g)))
    kopf = next(o for o in objs if o.type == 'MESH' and o.name.startswith(HAUT))
    W = welt(kopf)
    gemein = np.array([all(b.find(w)[2] <= NAH for b in baeume) for w in W])
    import bmesh
    hals = kopf.copy(); hals.data = kopf.data.copy(); bpy.context.scene.collection.objects.link(hals)
    for o, weg in ((kopf, lambda f: not all(gemein[v.index] for v in f.verts)), (hals, lambda f: all(gemein[v.index] for v in f.verts))):
        bm = bmesh.new(); bm.from_mesh(o.data); bm.faces.ensure_lookup_table()
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if weg(f)], context='FACES')
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
        bm.to_mesh(o.data); bm.free()
    hals.name = 'Leib_HALS'; hals.data.name = 'Leib_HALS'
    print('KOPF', g, len(baeume), 'Personen: gemeinsam', len(kopf.data.vertices), 'Ecken, Hals', len(hals.data.vertices))
    leib = {o.name: welt(o) for o in bpy.data.objects if o.type == 'MESH' and o.name.startswith('Leib_')}
    behalten = [o.name for o in bpy.data.objects if o.type == 'MESH' and (o.name.startswith(('Leib_',) + HAUT + GLEICH))]
    info['grund'][g] = sorted(behalten)
    np.savez(os.path.join(AUS, 'leib_%s.npz' % g), **leib)
    speichere(os.path.join(AUS, 'grund_%s.glb' % g), behalten)

for k in PERSONEN:
    g = k[-1]
    leer(); objs = lade(os.path.join(D, 'held_%s.bin' % k))
    ms = [o for o in objs if o.type == 'MESH']
    haut = next(o for o in ms if o.name.startswith(HAUT))
    H = welt(haut)
    kd = KDTree(len(H))
    for i, w in enumerate(H): kd.insert(w, i)
    kd.balance()
    leib = dict(np.load(os.path.join(AUS, 'leib_%s.npz' % g)))
    deckt = {}
    for n, W in leib.items():
        fehlt = np.mean([kd.find(w)[2] > 0.002 for w in W])
        deckt[n] = round(float(fehlt), 3)
    kauf = [o.name for o in ms if o.name.startswith(('Male_', 'Female_')) and not o.name.startswith(HAUT)]
    kleid = [o.name for o in ms if o.name not in kauf and o is not haut and not o.name.startswith(GLEICH) and o.name != 'Icosphere']
    # Zuschnitt: Leibstücke, die die Kleidung nur zum Teil deckt, je Person aus dem Grundkörper geschnitten (nur die Ecken, die in
    # ihrer Haut liegen), am Skelett der Person; das ganze Stück im Grundkörper bleibt dann aus
    arm = next(o for o in objs if o.type == 'ARMATURE')
    vor = set(bpy.data.objects.keys())
    bpy.ops.import_scene.gltf(filepath=os.path.join(AUS, 'grund_%s.glb' % g))
    neu = [bpy.data.objects[n] for n in set(bpy.data.objects.keys()) - vor]
    import bmesh
    zu = []
    for o in neu:
        if o.type != 'MESH' or o.name.split('.')[0] not in leib: continue
        f = deckt_vorab = np.mean([kd.find(w)[2] > 0.002 for w in welt(o)])
        if not (0.02 < f < 0.98): continue
        W = welt(o)
        bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
        bmesh.ops.delete(bm, geom=[bm.verts[i] for i, w in enumerate(W) if kd.find(w)[2] > 0.002], context='VERTS')
        bm.to_mesh(o.data); bm.free()
        n = 'Zuschnitt_' + o.name.split('.')[0][5:]
        o.name = n; o.data.name = n
        mw = o.matrix_world.copy(); o.parent = arm; o.matrix_world = mw
        for m in o.modifiers:
            if m.type == 'ARMATURE': m.object = arm
        zu.append(n)
    for o in neu:
        if o.name not in zu and o.name in bpy.data.objects: bpy.data.objects.remove(o)
    kleid += zu
    info['personen'][k] = {'kleid': kleid, 'teile': kauf, 'leib_fehlt': deckt,
                           'leib_weg': sorted(n for n, f in deckt.items() if f > 0.02)}
    print('LEIB', k, deckt)
    speichere(os.path.join(AUS, 'kleid_%s.glb' % k), kleid)
    for t in kauf:
        geteilt.setdefault((g, t), []).append(k)
        p = os.path.join(AUS, 'teil_%s_%s.glb' % (g, t))
        if not os.path.exists(p):
            leer(); lade(os.path.join(D, 'held_%s.bin' % k)); speichere(p, [t])
        info['teile']['%s_%s' % (g, t)] = sorted(set(info['teile'].get('%s_%s' % (g, t), []) + [k]))
json.dump(info, open(os.path.join(AUS, 'modular.json'), 'w'), indent=1, ensure_ascii=False)
print('ZERLEGE OK', json.dumps(info, ensure_ascii=False))
