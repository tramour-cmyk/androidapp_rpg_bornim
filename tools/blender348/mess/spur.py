# Cäsar 13.12. (Weg C, Sokrates 06:27): Spur je Netz, um zu finden, wo der Heldenbau auf anderem Prozessor auseinanderläuft.
# Nur Prüfsummen und Zahlen, keine Modelldaten (Kaufdateien nie als Artefakt). Aufruf (Blender-Python):
#   bl/bin/python -I spur.py <datei oder ordner> ...   -> je Netz eine Zeile
#   SPUR <datei> <netz> v=<ecken> f=<flaechen> top=<aufbau> lage=<genau> lage4=<auf 0,1 mm> gew=<gewichte> uv=<uv>
# top: Flächen mit ihren Ecken (Reihenfolge zählt); lage4: Lagen auf 1e-4 m gerundet (fängt die letzte Stelle ab)
import hashlib, json, os, struct, sys
import numpy as np


def h(a):
    return hashlib.sha256(np.ascontiguousarray(a).tobytes()).hexdigest()[:10]


def zeile(datei, name, v, f, top, lage, gew, uv):
    print('SPUR %s %s v=%d f=%d top=%s lage=%s lage4=%s gew=%s uv=%s' % (
        datei, name.replace(' ', '_'), len(lage), f, h(top), h(lage), h(np.round(lage, 4) + 0.0), h(gew), h(uv)), flush=True)


TYP = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
ANZ = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}


def glb(p, kurz):
    x = open(p, 'rb').read()
    n = struct.unpack('<I', x[12:16])[0]
    j = json.loads(x[20:20 + n])
    b = x[20 + n + 8:]

    def acc(i):
        if i is None:
            return np.zeros(0)
        a = j['accessors'][i]
        k = ANZ[a['type']]
        if 'bufferView' not in a:
            return np.zeros((a['count'], k))
        v = j['bufferViews'][a['bufferView']]
        t = np.dtype(TYP[a['componentType']])
        st = v.get('byteStride', t.itemsize * k)
        o = v.get('byteOffset', 0) + a.get('byteOffset', 0)
        roh = np.frombuffer(b, np.uint8, count=st * (a['count'] - 1) + t.itemsize * k, offset=o) if a['count'] else np.zeros(0, np.uint8)
        return np.lib.stride_tricks.as_strided(roh.view(np.uint8), (a['count'], t.itemsize * k), (st, 1)).copy().view(t).reshape(a['count'], k)

    for m in j.get('meshes', []):
        for pi, pr in enumerate(m['primitives']):
            at = pr['attributes']
            ind = acc(pr.get('indices'))
            lage = acc(at.get('POSITION')).astype(np.float64)
            gew = np.concatenate([acc(at.get('JOINTS_0')).astype(np.float64), acc(at.get('WEIGHTS_0')).astype(np.float64)], axis=1) \
                if 'WEIGHTS_0' in at else np.zeros(0)
            zeile(kurz, '%s/%d' % (m.get('name'), pi), None, len(ind) // 3, ind, lage, gew, acc(at.get('TEXCOORD_0')))
            for ti, t in enumerate(pr.get('targets', [])):
                d = acc(t.get('POSITION')).astype(np.float64)
                zeile(kurz, '%s/%d/form%d' % (m.get('name'), pi, ti), None, 0, np.zeros(0), d, np.zeros(0), np.zeros(0))
    for s in j.get('skins', []):
        if 'inverseBindMatrices' in s:
            ib = acc(s['inverseBindMatrices']).astype(np.float64)
            zeile(kurz, 'haut_ibm', None, 0, np.zeros(0), ib.reshape(-1, 4), np.zeros(0), np.zeros(0))
    kn = np.array([n.get('translation', [0, 0, 0]) + n.get('rotation', [0, 0, 0, 1]) + n.get('scale', [1, 1, 1]) for n in j.get('nodes', [])])
    zeile(kurz, 'knoten', None, 0, np.zeros(0), kn.reshape(-1, 10) if len(kn) else np.zeros((0, 10)), np.zeros(0), np.zeros(0))


def blend(p, kurz):
    import bpy
    bpy.ops.wm.open_mainfile(filepath=p)
    for o in sorted(bpy.data.objects, key=lambda o: o.name):
        if o.type != 'MESH':
            continue
        me = o.data
        lage = np.zeros(len(me.vertices) * 3)
        me.vertices.foreach_get('co', lage)
        lage = lage.reshape(-1, 3)
        top = np.array([i for pg in me.polygons for i in (len(pg.vertices),) + tuple(pg.vertices)])
        rang = {n: i for i, n in enumerate(sorted(g.name for g in o.vertex_groups))}
        gn = {g.index: rang[g.name] for g in o.vertex_groups}
        gew = np.array([(vi, gn.get(g.group, -1), g.weight) for vi, v in enumerate(me.vertices) for g in v.groups], np.float64)
        uv = np.zeros(0)
        if me.uv_layers.active:
            uv = np.zeros(len(me.loops) * 2)
            me.uv_layers.active.data.foreach_get('uv', uv)
        zeile(kurz, o.name, None, len(me.polygons), top, lage, gew, uv)


for a in sys.argv[1:]:
    wurzel = os.path.dirname(a.rstrip('/'))
    dateien = [os.path.join(d, f) for d, _, fs in os.walk(a) for f in fs] if os.path.isdir(a) else [a]
    for p in sorted(dateien):
        kurz = os.path.relpath(p, wurzel)
        try:
            if p.endswith('.glb'):
                glb(p, kurz)
            elif p.endswith('.blend'):
                blend(p, kurz)
            elif p.endswith(('.json', '.png')):
                print('SPUR %s datei sha=%s' % (kurz, hashlib.sha256(open(p, 'rb').read()).hexdigest()[:10]), flush=True)
        except Exception as e:
            print('SPUR %s FEHLER %s' % (kurz, e), flush=True)
