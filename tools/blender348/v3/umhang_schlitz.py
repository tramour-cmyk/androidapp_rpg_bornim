# Dora 13.12. (Probe Umhang mit Armschlitzen, sokrates/dora-auftrag.md, Frage C der Vorlage; nicht main): der Umhang bekommt dort
# Oeffnungen, wo Arm und Aermel in den Bewegungen durch ihn stechen. Die Stellen sind gemessen, nicht geschaetzt
# (godot/tests/schlitz_mess.gd: alle Bewegungen, je Ecke des Umhangs die Zahl der Bilder mit Durchstich), Daten in umhang_schlitz.json
# (Ruhelage, Godot-Achsen, je Geschlecht). Geschnitten wird am Umhang der Wachtracht (Kleid_CLOAK) vor teil_ablegen, damit der
# Schrank-Umhang (Teil_UMHANG) dieselben Schlitze hat (ein Stueck, ein Schnitt). SCHLITZ=1 schaltet die Probe an.
import os, json
import bmesh
from mathutils import Vector
from mathutils.kdtree import KDTree

HIER = os.path.dirname(os.path.abspath(__file__))
AN = os.environ.get('SCHLITZ', '0') == '1'


def schlitze(netze, g):
    if not AN: return 0
    d = json.load(open(os.path.join(HIER, 'umhang_schlitz.json')))
    e = d['geschlecht'].get(g)
    if not e: print('SCHLITZ ohne Daten', g); return 0
    ab = max(1, int(round(d['ab_anteil'] * e['bilder'])))
    P = [Vector((x, -z, y)) for x, y, z, n in e['punkte'] if n >= ab]   # Godot (Y oben) -> Blender (Z oben)
    if not P: return 0
    kd = KDTree(len(P))
    for i, p in enumerate(P): kd.insert(p, i)
    kd.balance()
    weg_ges = 0
    for o in [o for o in netze if o.type == 'MESH' and o.name.split('.')[0] == 'Kleid_CLOAK']:
        mw = o.matrix_world
        # gemessen wurde am ausgegebenen Umhang, den teil_ablegen danach noch an den Seiten weitet (held_klassen.umhang_weiten): fuer
        # den Vergleich die Weitung voruebergehend anwenden, dann zurueck
        import sys
        hk = sys.modules['__main__']
        alt = [v.co.copy() for v in o.data.vertices]
        altk = [[x.co.copy() for x in kb.data] for kb in o.data.shape_keys.key_blocks] if o.data.shape_keys else []
        hk.umhang_weiten([o])
        W = {v.index: mw @ v.co for v in o.data.vertices}
        for v, c in zip(o.data.vertices, alt): v.co = c
        if o.data.shape_keys:
            for kb, cs in zip(o.data.shape_keys.key_blocks, altk):
                for x, c in zip(kb.data, cs): x.co = c
        o.data.update()
        kv = KDTree(len(W))
        for i, w in W.items(): kv.insert(w, i)
        kv.balance()
        ab_ = sorted(kv.find(p)[2] for p in P)
        print('SCHLITZ Abstand Messpunkt zum Netz: Median %.4f m, 90 %% %.4f m' % (ab_[len(ab_) // 2], ab_[9 * len(ab_) // 10]))
        mark = {i for i, w in W.items() if kd.find(w)[2] <= d['nah_m']}
        bm = bmesh.new(); bm.from_mesh(o.data)
        weg = [f for f in bm.faces if sum(v.index in mark for v in f.verts) >= d['ecken_je_flaeche']]
        bmesh.ops.delete(bm, geom=weg, context='FACES')
        lose = [v for v in bm.verts if not v.link_faces]
        bmesh.ops.delete(bm, geom=lose, context='VERTS')
        bm.to_mesh(o.data); bm.free(); o.data.update()
        print('SCHLITZ %s %s: %d Ecken markiert, %d Flaechen weg (ab %d von %d Bildern)' % (o.name, g, len(mark), len(weg), ab, e['bilder']))
        weg_ges += len(weg)
    return weg_ges
