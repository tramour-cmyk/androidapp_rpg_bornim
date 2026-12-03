# 1564 (Systemlösung Wasser; Chef 17.11., 12:22 zu 1563: „Teich in der Höhle am Ufer noch eckig und kantig“; Profil Welt „Ufer rund“):
# prüft jede gebaute Karte mit Wasser am Netz (GLB aus dorf.py, hoehle.py), ohne Bild.
#   (a) Anteil der Uferlinie auf einer Kachelkante (±2 cm): Ufer = Grenze sichtbares Wasser (Wasserfläche über dem Boden) zu Land
#       (Boden über dem Wasserspiegel), gerastert je Zentimeter; Grenze ANTEIL_MAX aus village gemessen (unten)
#   (b) jedes Steg- und Brückenende liegt auf Land (Boden über dem Wasserspiegel)
#   (c) kein Fuß von Baum, Schilf, Pfahl, Fels, Ding im Wasser
# (b), (c) aus <karte>-wasser.json (dorf.py, hoehle.py schreiben die Fußpunkte beim Bau), gemessen am Netz wie (a).
# Aufruf: python -I pruef_wasser.py <OUT> [karte …]   (ohne Karte: village forest deep_forest cave); Exit 1 bei rot.
# Ausgabe je Karte: WASSER1564 <karte> flaeche_cm2 ufer kante_anteil enden_nass/enden fuesse_nass/fuesse
import json, os, struct, sys
import numpy as np

TS = 116.0                     # cm je Kachel (dorf.py, hoehle.py)
TOL = 2.0                      # cm: Ufer „auf der Kachelkante“
# Grenze aus village gemessen (1564, 02.12., Stand c4578c29f): village 0,122, forest 0,110, deep_forest 0,075 (Zufall etwa 2 x 5/116 = 0,086;
# der Fluss im Dorf läuft entlang der Kachelzeilen, sein Ufer pendelt um die Kante); alt cave 1,000 (jede Uferstelle auf der Kante).
# Rot ab dem Doppelten des Dorfs.
ANTEIL_MAX = 0.25
DATEI = {'village': 'dorf'}

def lies_glb(pfad):
    """{Name: (Ecken N x 3 in cm, Dreiecke M x 3)} je Knoten mit Netz, in Welt-Lage: x = Spalte * Kachel, y = Zeile * Kachel, z hoch"""
    b = open(pfad, 'rb').read()
    assert b[:4] == b'glTF'
    n = struct.unpack_from('<I', b, 12)[0]; js = json.loads(b[20:20 + n]); o = 20 + n
    bl = struct.unpack_from('<I', b, o)[0]; binb = b[o + 8:o + 8 + bl]
    def acc(i):
        a = js['accessors'][i]; v = js['bufferViews'][a['bufferView']]
        typ = {5126: np.float32, 5125: np.uint32, 5123: np.uint16, 5121: np.uint8}[a['componentType']]
        k = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]
        assert 'byteStride' not in v or v['byteStride'] == k * np.dtype(typ).itemsize
        s = v.get('byteOffset', 0) + a.get('byteOffset', 0)
        return np.frombuffer(binb, typ, a['count'] * k, s).reshape(-1, k) if k > 1 else np.frombuffer(binb, typ, a['count'], s)
    def mat(nd):
        M = np.eye(4)
        if 'matrix' in nd: return np.array(nd['matrix']).reshape(4, 4).T
        t = nd.get('translation', [0, 0, 0]); x, y, z, w = nd.get('rotation', [0, 0, 0, 1]); s = nd.get('scale', [1, 1, 1])
        R = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                      [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                      [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
        M[:3, :3] = R * np.array(s); M[:3, 3] = t
        return M
    out = {}
    def geh(i, P):
        nd = js['nodes'][i]; M = P @ mat(nd)
        if 'mesh' in nd:
            V = []; F = []; k = 0
            for pr in js['meshes'][nd['mesh']]['primitives']:
                p = acc(pr['attributes']['POSITION']).astype(np.float64)
                p = (M @ np.c_[p, np.ones(len(p))].T).T[:, :3]
                V.append(p); F.append(acc(pr['indices']).reshape(-1, 3).astype(np.int64) + k); k += len(p)
            V = np.concatenate(V); F = np.concatenate(F)
            out[nd.get('name', str(i))] = (np.c_[V[:, 0], V[:, 2], V[:, 1]] * 100.0, F)      # glTF (x, y hoch, z = Zeile) -> (x, Zeile, Höhe) in cm
        for c in nd.get('children', []): geh(c, M)
    for i in js['scenes'][js.get('scene', 0)]['nodes']: geh(i, np.eye(4))
    return out

class Hoehen:
    """Dreiecke einer Art (Boden oder Wasser) je Kachel; Höhe an Rasterpunkten (höchstes Dreieck), NaN wo keins"""
    def __init__(self, netze):
        self.T = np.concatenate([V[F] for V, F in netze]) if netze else np.zeros((0, 3, 3))
        self.kach = {}
        lo = np.floor(self.T[:, :, :2].min(1) / TS).astype(int); hi = np.floor(self.T[:, :, :2].max(1) / TS).astype(int)
        for k in range(len(self.T)):
            for c in range(lo[k, 0], hi[k, 0] + 1):
                for r in range(lo[k, 1], hi[k, 1] + 1): self.kach.setdefault((c, r), []).append(k)
    def raster(self, x0, y0, nx, ny, kacheln):
        """Höhe auf Zellmitten (x0 + i + 0,5, y0 + j + 0,5) cm, i < nx, j < ny"""
        H = np.full((ny, nx), np.nan)
        ids = sorted({k for t in kacheln for k in self.kach.get(t, [])})
        for k in ids:
            a, b, c = self.T[k]
            i0 = max(0, int(np.floor(min(a[0], b[0], c[0]) - x0 - 0.5))); i1 = min(nx, int(np.ceil(max(a[0], b[0], c[0]) - x0 + 0.5)))
            j0 = max(0, int(np.floor(min(a[1], b[1], c[1]) - y0 - 0.5))); j1 = min(ny, int(np.ceil(max(a[1], b[1], c[1]) - y0 + 0.5)))
            if i0 >= i1 or j0 >= j1: continue
            px, py = np.meshgrid(x0 + np.arange(i0, i1) + 0.5, y0 + np.arange(j0, j1) + 0.5)
            z = self._bary(a, b, c, px, py)
            if z is None: continue
            sub = H[j0:j1, i0:i1]
            H[j0:j1, i0:i1] = np.where(np.isnan(sub), z, np.fmax(sub, z))
        return H
    @staticmethod
    def _bary(a, b, c, px, py):
        d = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(d) < 1e-9: return None                         # senkrecht (Böschungskante, Sinterwand): keine Bodenhöhe
        l1 = ((b[1] - c[1]) * (px - c[0]) + (c[0] - b[0]) * (py - c[1])) / d
        l2 = ((c[1] - a[1]) * (px - c[0]) + (a[0] - c[0]) * (py - c[1])) / d
        l3 = 1 - l1 - l2; e = -1e-6
        return np.where((l1 >= e) & (l2 >= e) & (l3 >= e), l1 * a[2] + l2 * b[2] + l3 * c[2], np.nan)
    def an(self, x, y):
        H = self.raster(x - 0.5, y - 0.5, 1, 1, [(int(np.floor(x / TS)), int(np.floor(y / TS)))])
        return H[0, 0]

def pruefe(out, karte):
    glb = os.path.join(out, DATEI.get(karte, karte) + '.glb')
    netze = lies_glb(glb)
    boden = [v for n, v in netze.items() if n.startswith(('Dorf_Boden', 'Grund_'))]
    wasser = [v for n, v in netze.items() if 'Wasser' in n]
    assert boden and wasser, '%s: Boden %d, Wasser %d Netze' % (karte, len(boden), len(wasser))
    B = Hoehen(boden); W = Hoehen(wasser)
    # gezählt bis RAND_WEIT hinter dem Kartenrand (dort schwarz, nebel.gd RAND_SCHWARZ); dahinter enden Wasser und Boden des Baus gerade
    info = json.load(open(os.path.join(out, DATEI.get(karte, karte) + '-info.json')))
    rw = info.get('rand_weit', 0) if info.get('rand_kacheln') else 0
    def sichtbar(c, r): return -rw <= c < info['spalten'] + rw and -rw <= r < info['zeilen'] + rw
    flaeche = 0; paare = 0; kante = 0
    for (c, r) in sorted(t for t in W.kach if sichtbar(*t)):
        x0, y0 = c * TS - 1, r * TS - 1; n = int(TS) + 2                  # eine Zelle Rand je Seite für die Nachbarn
        nb = [(c + i, r + j) for i in (-1, 0, 1) for j in (-1, 0, 1)]
        hb = B.raster(x0, y0, n, n, nb); hw = W.raster(x0, y0, n, n, nb)
        nass = ~np.isnan(hw) & (np.isnan(hb) | (hb < hw))
        land = ~np.isnan(hb) & ~nass
        flaeche += int(nass[1:-1, 1:-1].sum())
        # Paare nass/Land: das linke bzw. untere Glied liegt in dieser Kachel (jedes Paar genau einmal)
        xs = x0 + np.arange(n) + 0.5; ys = y0 + np.arange(n) + 0.5
        for (ja, jb, ia, ib, ax) in ((slice(1, -1), slice(1, -1), slice(1, -1), slice(2, None), 0), (slice(1, -1), slice(2, None), slice(1, -1), slice(1, -1), 1)):
            a = nass[ja, ia]; b_ = nass[jb, ib]; la = land[ja, ia]; lb = land[jb, ib]
            g = (a & lb) | (la & b_)
            if not g.any(): continue
            jj, ii = np.nonzero(g)
            if ax == 0: mx = xs[1:-1][ii] + 0.5; my = ys[1:-1][jj]
            else: mx = xs[1:-1][ii]; my = ys[1:-1][jj] + 0.5
            dx = np.abs((mx + TS / 2) % TS - TS / 2); dy = np.abs((my + TS / 2) % TS - TS / 2)
            paare += len(jj); kante += int(((dx <= TOL) | (dy <= TOL)).sum())
    anteil = kante / max(1, paare)
    # (b), (c): Fußpunkte aus dem Bau
    pj = os.path.join(out, karte + '-wasser.json')
    enden = fuesse = None; en = fn = 0; beisp = []
    if os.path.exists(pj):
        d = json.load(open(pj))
        def nass_an(x, y):
            yb = -y                                               # Blender y (Norden +) -> Raster y = Zeile * Kachel
            zb = B.an(x, yb); zw = W.an(x, yb)
            return not np.isnan(zw) and (np.isnan(zb) or zb < zw), zb, zw
        enden = d.get('enden', []); fuesse = d.get('fuesse', [])
        for art, x, y in enden:
            n_, zb, zw = nass_an(x, y)
            if n_: en += 1; beisp.append('Ende %s bei Kachel %.2f/%.2f: Boden %.1f, Wasser %.1f cm' % (art, x / TS, -y / TS, zb, zw))
        for art, x, y in fuesse:
            n_, zb, zw = nass_an(x, y)
            if n_: fn += 1; beisp.append('Fuß %s bei Kachel %.2f/%.2f: Boden %.1f, Wasser %.1f cm' % (art, x / TS, -y / TS, zb, zw))
    rot = []
    if anteil > ANTEIL_MAX: rot.append('a')
    if enden is None: rot.append('b,c ohne %s' % os.path.basename(pj))
    else:
        if en: rot.append('b')
        if fn: rot.append('c')
    print('WASSER1564 %s flaeche_cm2 %d ufer %d (a) kante_anteil %.3f (Grenze %.2f) (b) enden_nass %s (c) fuesse_nass %s %s'
          % (karte, flaeche, paare, anteil, ANTEIL_MAX, '%d/%d' % (en, len(enden)) if enden is not None else '-',
             '%d/%d' % (fn, len(fuesse)) if fuesse is not None else '-', 'ROT ' + ' '.join(rot) if rot else 'gruen'))
    for z in beisp[:int(os.environ.get('BEISPIELE', '12'))]: print('  ' + z)
    return not rot

if __name__ == '__main__':
    out = sys.argv[1]
    karten = sys.argv[2:] or ['village', 'forest', 'deep_forest', 'cave']
    ok = [pruefe(out, k) for k in karten]
    print('WASSER1564 %d Karten, %d rot' % (len(ok), ok.count(False)))
    sys.exit(0 if all(ok) else 1)
