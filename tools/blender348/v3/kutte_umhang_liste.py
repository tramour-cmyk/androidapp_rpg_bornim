# 2045 (Pruefer 30.11., 08:25): Messung umhang_kutte_2045.gd LISTE=1 (Zeilen „VORN …“ in MESS) -> Blender-Eckennummern der gemessenen
# Kutte KUTTE (Ruhelage mit unter_CLOAK, wie Godot sie misst), vereinigt mit LISTE (je Ecke groesstes Vorstehen); kleid_mh_umhang.py
# Schritt (d) liest LISTE. Ablauf: messen, Liste, Neubau aus der Kutte ohne Schluessel, wieder messen, bis keine Ecke neu ist.
# Aufruf: G=M|W KUTTE=<mh_kutte_G.glb> MESS=<ausgabe.txt> LISTE=<kutte_umhang_G.txt> bl/bin/python -I kutte_umhang_liste.py
import bpy, os, re
import numpy as np
G = os.environ['G']; LI = os.environ['LISTE']
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.environ['KUTTE'])
kl = next(o for o in bpy.data.objects if o.type == 'MESH' and o.name.startswith('Teil_'))
M = np.array(kl.matrix_world); U = np.array([v.co for v in kl.data.shape_keys.key_blocks['unter_CLOAK'].data]) @ M[:3, :3].T + M[:3, 3]
alt = {}
if os.path.exists(LI):
    for l in open(LI):
        if l.strip() and not l.startswith('#'): i, v = l.split(); alt[int(i)] = float(v)
gem = {}
for l in open(os.environ['MESS']):
    if not l.startswith('VORN ' + G.lower() + ' '): continue
    k = re.search(r'ruhe \(([-\d.e]+), ([-\d.e]+), ([-\d.e]+)\)', l).groups()
    gem[k] = max(gem.get(k, 0.0), float(l.split()[5]))
neu = 0
for (x, y, z), vor in gem.items():
    p = np.array([float(x), -float(z), float(y)])   # Godot (y oben, z vorn) -> Blender
    d = np.linalg.norm(U - p, axis=1); i = int(np.argmin(d))
    if d[i] > 0.001: continue
    if i not in alt: neu += 1
    alt[i] = max(alt.get(i, 0.0), vor)
with open(LI, 'w') as f:
    f.write('# 2045: Ecken der Kutte (Blender-Nummer), die in Stehen/Stehen_2/Gehen vor dem Umhang lagen, groesstes Vorstehen in m (umhang_kutte_2045 LISTE=1, kutte_umhang_liste.py)\n')
    for i in sorted(alt): f.write('%d %.3f\n' % (i, alt[i]))
print('LISTE', G, len(alt), 'Ecken, neu', neu)
