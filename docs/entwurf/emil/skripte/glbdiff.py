# glbdiff.py <a.glb> <b.glb>: JSON- und BIN-Teil vergleichen, POSITION-Abweichung je Netz
import sys, json, struct, numpy as np
def lies(p):
    d = open(p, 'rb').read(); o = 12; j = b = None
    while o < len(d):
        n, t = struct.unpack('<II', d[o:o+8]); c = d[o+8:o+8+n]; o += 8 + n
        if t == 0x4E4F534A: j = json.loads(c)
        else: b = c
    return j, b
def acc(j, b, i):
    a = j['accessors'][i]; bv = j['bufferViews'][a['bufferView']]
    n = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}[a['type']]
    dt = {5126: 'f4', 5123: 'u2', 5125: 'u4', 5121: 'u1'}[a['componentType']]
    o = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    return np.frombuffer(b, dtype=dt, count=a['count'] * n, offset=o).reshape(-1, n)
ja, ba = lies(sys.argv[1]); jb, bb = lies(sys.argv[2])
print('JSON gleich', ja == jb, 'BIN gleich', ba == bb, len(ba), len(bb))
gr = 0.0
for ma, mb in zip(ja['meshes'], jb['meshes']):
    for pa, pb in zip(ma['primitives'], mb['primitives']):
        A = acc(ja, ba, pa['attributes']['POSITION']); B = acc(jb, bb, pb['attributes']['POSITION'])
        if A.shape != B.shape: print('ECKENZAHL', ma['name'], A.shape, B.shape); continue
        d = float(np.abs(A - B).max()); gr = max(gr, d)
        if d > 0: print('LAGE', ma['name'], '%.2e m' % d, int((np.abs(A - B).max(1) > 0).sum()), 'von', len(A))
print('groesste Abweichung %.2e m' % gr)
