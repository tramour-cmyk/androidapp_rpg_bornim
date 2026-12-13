# Abstand zweier Bauten je Netz: jede Ecke von A zur nächsten Ecke von B (mm)
import bpy, sys, numpy as np
from mathutils.kdtree import KDTree
def lade(p):
    if p.endswith('.blend'): bpy.ops.wm.open_mainfile(filepath=p)
    else:
        bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=p)
    r = {}
    for o in bpy.data.objects:
        if o.type == 'MESH':
            co = np.empty(len(o.data.vertices) * 3, dtype=np.float32); o.data.vertices.foreach_get('co', co)
            M = np.array(o.matrix_world); r[o.name] = co.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]
    return r
a = lade(sys.argv[-2]); b = lade(sys.argv[-1])
for n in sorted(a):
    if n not in b: print('ABST', n, 'fehlt'); continue
    kd = KDTree(len(b[n]))
    for i, w in enumerate(b[n]): kd.insert(w, i)
    kd.balance()
    d = np.array([kd.find(w)[2] for w in a[n]]) * 1000
    i = int(d.argmax())
    print('ABST %s: %d/%d Ecken, über 0,1 mm %d, über 1 mm %d, über 5 mm %d, größter %.1f mm bei (%.2f, %.2f, %.2f)' % (n, len(a[n]), len(b[n]), (d > 0.1).sum(), (d > 1).sum(), (d > 5).sum(), d.max(), *a[n][i]))
