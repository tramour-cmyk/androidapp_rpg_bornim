# Heinrich 14.12. (Probe, nicht main; Auftrag /mnt/project-files/heinrich/passform-auftrag.md): Kauftracht geht mit der Haut.
# Arbeitet auf einer fertigen Heldendatei (godot/daten/held_<VOLK>_<TRACHT>_<G>.bin, glb): schreibt fuer die Netze der Kauftracht
# (Namensteil NETZE) die Knochengewichte der Haut darunter (naechster Punkt auf Leib_* und Kopf, Gewichte ueber das Dreieck gemittelt),
# dieselbe Regel wie kauf_kleid.py ENG fuer das Kettenhemd. Nur JOINTS_0/WEIGHTS_0 werden an Ort und Stelle ueberschrieben, alles
# andere bleibt Byte fuer Byte (gepaarter Vergleich). NAH/WEIT (m): bis NAH ueber der Haut ganz Hautgewichte, bis NAH+WEIT weich zu
# den eigenen; NAH=9 = alle Ecken ganz von der Haut.
# Aufruf: ~/bl/bin/python -I haut_gewichte.py <ein.bin> <aus.bin> [NETZE=Peasant] [NAH=0.02] [WEIT=0.04]
import sys, json, struct
import numpy as np
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

ein, aus = sys.argv[1], sys.argv[2]
opt = dict(a.split('=') for a in sys.argv[3:])
NETZE = opt.get('NETZE', 'Peasant').split(','); NAH = float(opt.get('NAH', '0.02')); WEIT = float(opt.get('WEIT', '0.04'))
b = bytearray(open(ein, 'rb').read())
n = struct.unpack('<I', b[12:16])[0]; j = json.loads(bytes(b[20:20 + n])); bin0 = 20 + n + 8
TYP = {5121: ('u1', 1), 5123: ('<u2', 2), 5125: ('<u4', 4), 5126: ('<f4', 4)}; ANZ = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}

def sicht(ai):
    a = j['accessors'][ai]; v = j['bufferViews'][a['bufferView']]; t, g = TYP[a['componentType']]; k = ANZ[a['type']]
    assert v.get('byteStride', g * k) == g * k and 'sparse' not in a
    o = bin0 + v.get('byteOffset', 0) + a.get('byteOffset', 0)
    return np.frombuffer(b, dtype=t, count=a['count'] * k, offset=o).reshape(a['count'], k), o, t

def netze():
    for nd in j['nodes']:
        if 'mesh' in nd:
            assert not any(k in nd for k in ('translation', 'rotation', 'scale', 'matrix')), nd.get('name')
            for pr in j['meshes'][nd['mesh']]['primitives']: yield nd['name'], pr

NJ = len(j['skins'][0]['joints'])
def dicht(pr):
    J = sicht(pr['attributes']['JOINTS_0'])[0]; W = sicht(pr['attributes']['WEIGHTS_0'])[0]
    D = np.zeros((len(J), NJ)); np.add.at(D, (np.repeat(np.arange(len(J)), 4), J.ravel()), W.ravel().astype(float)); return D

# Haut: Leib_* und Kopf (…_Regular…)
HV, HW, HF = [], [], []; ab = 0
for name, pr in netze():
    if name.startswith('Leib_') or '_Regular' in name or 'Superhero' in name:
        V = sicht(pr['attributes']['POSITION'])[0]; F = sicht(pr['indices'])[0].reshape(-1, 3)
        HV.append(V.astype(float)); HW.append(dicht(pr)); HF.append(F.astype(int) + ab); ab += len(V)
HV = np.concatenate(HV); HW = np.concatenate(HW); HF = np.concatenate(HF)
baum = BVHTree.FromPolygons([Vector(v) for v in HV], [tuple(int(x) for x in f) for f in HF])
print('HAUT', len(HV), 'Ecken', len(HF), 'Dreiecke')

for name, pr in netze():
    if not any(t in name for t in NETZE): continue
    V = sicht(pr['attributes']['POSITION'])[0].astype(float); E = dicht(pr); N = np.zeros_like(E); d = np.zeros(len(V))
    for i, p in enumerate(V):
        c, _, fi, di = baum.find_nearest(Vector(p))
        e = HF[fi]; a, bb, cc = HV[e]; c = np.array(c)
        # baryzentrisch
        v0, v1, v2 = bb - a, cc - a, c - a
        d00, d01, d11, d20, d21 = v0 @ v0, v0 @ v1, v1 @ v1, v2 @ v0, v2 @ v1; nen = d00 * d11 - d01 * d01
        if abs(nen) < 1e-14: w = np.array([1.0, 0, 0])
        else:
            y = (d11 * d20 - d01 * d21) / nen; z = (d00 * d21 - d01 * d20) / nen; w = np.clip([1 - y - z, y, z], 0, 1); w /= w.sum()
        N[i] = w @ HW[e]; d[i] = di
    al = np.clip((d - NAH) / max(WEIT, 1e-6), 0, 1)[:, None]
    W = (1 - al) * N + al * E
    idx = np.argsort(-W, axis=1)[:, :4]; Wt = np.take_along_axis(W, idx, 1); Wt /= np.maximum(Wt.sum(1, keepdims=True), 1e-9)
    idx = np.where(Wt > 0, idx, 0)
    Ja, oj, tj = sicht(pr['attributes']['JOINTS_0']); Wa, ow, tw = sicht(pr['attributes']['WEIGHTS_0'])
    b[oj:oj + Ja.nbytes] = idx.astype(tj).tobytes(); b[ow:ow + Wa.nbytes] = Wt.astype(tw).tobytes()
    print('GEWICHTE %s: %d Ecken, ganz Haut %d, Uebergang %d, eigene %d; Abstand Mittel %.1f cm, groesster %.1f cm; mittlere Aenderung %.3f'
          % (name, len(V), int((al < 0.001).sum()), int(((al >= 0.001) & (al < 0.999)).sum()), int((al >= 0.999).sum()), d.mean() * 100, d.max() * 100, np.abs(W - E).sum(1).mean() / 2))
open(aus, 'wb').write(b)
