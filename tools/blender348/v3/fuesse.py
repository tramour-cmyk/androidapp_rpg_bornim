# Paula 10.12. (Chef 18:34: „dass halt eben ein kleiner Eimer nicht hier einen 3 Meter Radius sperrt“): misst am gebauten Ort, was in
# jeder Kachel eines Kleinteils (karten.json kacheln „kleinteil“) wirklich steht, und schreibt es als „fuesse“ in die Karte
# (Kachel -> Bits je Zelle, fuss_raster mal fuss_raster, zeilenweise von Nordwest; gelesen von godot/skripte/karte.gd).
# Belegt ist eine Zelle, wenn ein Dreieck des Orts zwischen fuss_hoehe[0] und fuss_hoehe[1] ueber Grund (z 0) in ihr liegt
# (Dreiecke dicht abgetastet, auch duenne Waesche). Kacheln ohne Treffer bekommen keinen Eintrag und sperren weiter ganz
# (das Ding kommt dann aus Godot, nicht aus dem Modell). Aufruf nach dem Bau (godot/daten/<datei>.bin):
#   bl/bin/python -I tools/blender348/v3/fuesse.py village=dorf forest=forest deep_forest=deep_forest cave=cave inn=inn shop=shop elder=elder temple=temple
# danach python3 tools/karten/karten.py form godot/daten/karten.json (macht das Skript selbst)
import bpy, json, math, os, shutil, subprocess, sys
import numpy as np

REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
KARTEN = os.path.join(REPO, 'godot', 'daten', 'karten.json')
TS = 1.16
alle = json.load(open(KARTEN, encoding='utf-8'))
N = int(alle['fuss_raster']); AB, KOPF = (float(x) for x in alle['fuss_hoehe'])
klein = {c for c, k in alle['kacheln'].items() if k.get('kleinteil') and not k['begehbar']}
leer = []
for arg in sys.argv[sys.argv.index('--') + 1 if '--' in sys.argv else 1:]:
    kid, datei = arg.split('=')
    karte = alle['karten'][kid]; zeilen = karte['zeilen']
    ziel = {(c, r) for r, z in enumerate(zeilen) for c, ch in enumerate(z) if ch in klein}
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(REPO, 'godot', 'daten', datei + '.bin'))
    zellen = {t: np.zeros((N, N), bool) for t in ziel}
    dg = bpy.context.evaluated_depsgraph_get()
    for ob in bpy.context.scene.objects:
        if ob.type != 'MESH': continue
        me = ob.evaluated_get(dg).to_mesh(); me.calc_loop_triangles()
        if not me.loop_triangles: ob.evaluated_get(dg).to_mesh_clear(); continue
        co = np.array([ob.matrix_world @ v.co for v in me.vertices]); tri = np.array([t.vertices[:] for t in me.loop_triangles])
        ob.evaluated_get(dg).to_mesh_clear()
        P = co[tri]                                   # (n, 3, 3) Blender: x Osten, y Norden (-Zeile), z oben
        zmin, zmax = P[:, :, 2].min(1), P[:, :, 2].max(1)
        P = P[(zmax >= AB) & (zmin <= KOPF)]
        for a, b, c in P:
            lo = np.minimum(np.minimum(a, b), c); hi = np.maximum(np.maximum(a, b), c)
            c0, c1 = int(math.floor(lo[0] / TS)), int(math.floor(hi[0] / TS)); r0, r1 = int(math.floor(-hi[1] / TS)), int(math.floor(-lo[1] / TS))
            if not any((x, y) in zellen for x in range(c0, c1 + 1) for y in range(r0, r1 + 1)): continue
            n = max(2, int(math.ceil(max(np.linalg.norm(b - a), np.linalg.norm(c - a), np.linalg.norm(c - b)) / (TS / N / 3))))
            i, j = np.meshgrid(np.arange(n + 1), np.arange(n + 1)); m = i + j <= n
            u, w = i[m] / n, j[m] / n
            q = a + np.outer(u, b - a) + np.outer(w, c - a)
            q = q[(q[:, 2] >= AB) & (q[:, 2] <= KOPF)]
            X = q[:, 0] / TS; Y = -q[:, 1] / TS
            for x, y in zip(X, Y):
                t = (int(math.floor(x)), int(math.floor(y)))
                if t in zellen: zellen[t][min(N - 1, int((y - t[1]) * N)), min(N - 1, int((x - t[0]) * N))] = True
    fu = {'_': 'gemessen mit tools/blender348/v3/fuesse.py am gebauten Ort (%s.bin); nicht von Hand aendern' % datei}
    for (c, r) in sorted(ziel, key=lambda t: (t[1], t[0])):
        z = zellen[(c, r)]
        if not z.any(): leer.append('%s %d/%d %s' % (kid, c, r, zeilen[r][c])); continue
        bits = np.packbits(z.flatten()); fu['%d,%d' % (c, r)] = bits.tobytes().hex()
        print('FUSS %s %d/%d %s %3d von %d Zellen' % (kid, c, r, zeilen[r][c], z.sum(), N * N))
    karte['fuesse'] = fu
json.dump(alle, open(KARTEN, 'w', encoding='utf-8'), ensure_ascii=False)
subprocess.run([shutil.which('python3') or sys.executable, os.path.join(REPO, 'tools', 'karten', 'karten.py'), 'form', KARTEN], check=True)   # am Windows-Rechner gibt es kein python3
for l in leer: print('LEER (sperrt ganz, Ding nicht im Modell)', l)
