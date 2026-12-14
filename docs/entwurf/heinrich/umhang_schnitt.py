# Heinrich 14.12. (Probe Gestaltungsfrage, nicht main): Umhang anders schneiden. Arbeitet auf der fertigen Schrankdatei
# godot/daten/schrank_<G>_UMHANG.bin (glb): laesst Ecken des Netzes Teil_UMHANG nach einer Regel weg (Ruheform des Menschen, m:
# x seitlich, links vom Helden positiv; y Hoehe; z vorn positiv) und schreibt Ecken, Formschluessel und Flaechen neu ans Ende des Puffers.
# Aufruf: python3 umhang_schnitt.py <ein.bin> <aus.bin> <schnitt>   schnitt: taille | kragen | links
import sys, json, struct
import numpy as np
ein, aus, schnitt = sys.argv[1:4]
b = open(ein, 'rb').read()
n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); o0 = 20 + n + 8
blen = struct.unpack('<I', b[20 + n:24 + n])[0]; puf = bytearray(b[o0:o0 + blen])
TYP = {5121: ('u1', 1), 5123: ('<u2', 2), 5125: ('<u4', 4), 5126: ('<f4', 4)}; ANZ = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}
def lies(ai):
    a = j['accessors'][ai]; v = j['bufferViews'][a['bufferView']]; t, g = TYP[a['componentType']]; k = ANZ[a['type']]
    assert v.get('byteStride', g * k) == g * k and 'sparse' not in a
    return np.frombuffer(puf, dtype=t, count=a['count'] * k, offset=v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(a['count'], k).copy()
def schreib(ai, D, ziel=None):
    global puf
    a = j['accessors'][ai]; t, g = TYP[a['componentType']]
    while len(puf) % 4: puf.append(0)
    bv = {'buffer': 0, 'byteOffset': len(puf), 'byteLength': D.size * g}
    if ziel: bv['target'] = ziel
    puf += D.astype(t).tobytes(); j['bufferViews'].append(bv)
    a['bufferView'] = len(j['bufferViews']) - 1; a.pop('byteOffset', None); a['count'] = len(D)
    if 'min' in a: a['min'] = [float(x) for x in D.min(0)]; a['max'] = [float(x) for x in D.max(0)]
REGEL = {
    'taille': lambda V: V[:, 1] >= 0.98,                      # kurzer Umhang bis zur Taille
    'kragen': lambda V: V[:, 1] >= 1.22,                      # Schulterkragen bis unter die Schulterblaetter
    'links':  lambda V: V[:, 0] >= -0.07,                     # Halbumhang ueber die linke Schulter (Schildseite), Schwertarm frei
}[schnitt]
for nd in j['nodes']:
    if 'mesh' not in nd or 'UMHANG' not in nd['name']: continue
    for pr in j['meshes'][nd['mesh']]['primitives']:
        V = lies(pr['attributes']['POSITION']); F = lies(pr['indices']).reshape(-1, 3)
        b_ = REGEL(V)
        # Spange und alles ueber dem Schluesselbein bleibt ganz
        b_ |= V[:, 1] >= 1.40
        Fk = F[b_[F].all(1)]
        nutz = np.zeros(len(V), bool); nutz[Fk.ravel()] = True
        neu = np.cumsum(nutz) - 1
        for k, ai in pr['attributes'].items(): schreib(ai, lies(ai)[nutz], 34962)
        for t_ in pr.get('targets', []):
            for k, ai in t_.items(): schreib(ai, lies(ai)[nutz], 34962)
        ia = j['accessors'][pr['indices']]; ia['componentType'] = 5125
        schreib(pr['indices'], neu[Fk].reshape(-1, 1), 34963)
        print('SCHNITT %s %s: Ecken %d -> %d, Flaechen %d -> %d' % (schnitt, nd['name'], len(V), int(nutz.sum()), len(F), len(Fk)))
while len(puf) % 4: puf.append(0)
j['buffers'][0]['byteLength'] = len(puf)
js = json.dumps(j, separators=(',', ':')).encode()
while len(js) % 4: js += b' '
out = b'glTF' + struct.pack('<II', 2, 12 + 8 + len(js) + 8 + len(puf)) + struct.pack('<I', len(js)) + b'JSON' + js + struct.pack('<I', len(puf)) + b'BIN\x00' + bytes(puf)
open(aus, 'wb').write(out)
