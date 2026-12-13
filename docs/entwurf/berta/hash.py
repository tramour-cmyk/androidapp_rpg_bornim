# Inhalt einer .blend oder .glb je Objekt als Prüfsumme (Ecken, Flächen, UV, Gewichte), unabhängig von Zeitstempeln der Datei
import bpy, sys, hashlib, numpy as np
p = sys.argv[-1]
if p.endswith('.blend'): bpy.ops.wm.open_mainfile(filepath=p)
else:
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=p)
for o in sorted(bpy.data.objects, key=lambda o: o.name):
    if o.type != 'MESH': continue
    me = o.data; h = {}
    co = np.empty(len(me.vertices) * 3, dtype=np.float32); me.vertices.foreach_get('co', co); h['ecken'] = hashlib.md5(co.tobytes()).hexdigest()[:8]
    li = np.empty(len(me.loops), dtype=np.int32); me.loops.foreach_get('vertex_index', li); h['flaechen'] = hashlib.md5(li.tobytes()).hexdigest()[:8]
    if me.uv_layers:
        uv = np.empty(len(me.loops) * 2, dtype=np.float32); me.uv_layers[0].data.foreach_get('uv', uv); h['uv'] = hashlib.md5(uv.tobytes()).hexdigest()[:8]
    w = hashlib.md5()
    for v in me.vertices:
        for g in sorted(v.groups, key=lambda g: g.group): w.update(np.array([g.group, round(g.weight, 6)], dtype=np.float32).tobytes())
    h['gewichte'] = w.hexdigest()[:8]
    # sortierte Ecken: gleiche Form bei anderer Reihenfolge?
    s = np.sort(np.round(co.reshape(-1, 3), 5), axis=0); h['ecken_sortiert'] = hashlib.md5(s.tobytes()).hexdigest()[:8]
    print('HASH', o.name, len(me.vertices), len(me.polygons), ' '.join('%s=%s' % kv for kv in h.items()))
