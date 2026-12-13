# Dora 13.12. (Auftrag sokrates/dora-auftrag.md, Probe, nicht main): Bindung an einen Bezugskoerper. Jedes Kleidungsstueck wird einmal
# an den Koerper geheftet (je Ecke: naechstes Dreieck des Koerpers, Lage darin, Abstand entlang seiner Normale, Rest in seiner Ebene).
# Volk und Statur sind Formen dieses Koerpers (gleiche Ecken, andere Lage); das Kleid wird aus der Bindung fuer jede Form neu gerechnet.
# Abstaende bleiben in Metern (ein Umhang 20 cm hinter dem Ruecken bleibt 20 cm dahinter, statt mit der Dicke des Knochens zu wachsen).
# Ecken weit vom Koerper (loses Tuch) glaetten ihre Verschiebung ueber die Nachbarn im Kleid, damit benachbarte Ecken, die an
# verschiedene Koerperteile geheftet sind (Umhang zwischen den Beinen), nicht auseinanderreissen.
# Ersetzt in der Probe: held_voelker.lose_nachziehen (LOSE_R), statur() an der Kleidung und die Knochenabbildung G der Schrankteile.
import os
import numpy as np
import bpy
from mathutils.bvhtree import BVHTree

NAH = float(os.environ.get('BINDUNG_NAH', '0.03'))     # m: bis zu diesem Abstand gilt die Bindung der Ecke ganz
WEIT = float(os.environ.get('BINDUNG_WEIT', '0.10'))   # m: ab NAH+WEIT wird die Verschiebung so stark wie moeglich geglaettet
GLATT = float(os.environ.get('BINDUNG_GLATT', '0.9'))  # hoechster Anteil der Nachbarn
RUNDEN = int(os.environ.get('BINDUNG_RUNDEN', '30'))
# Gegenprobe Statur (Sokrates 13.12., 03:18): 1 = in einer Form (Statur) waechst der Abstand zum Koerper mit der Groesse des
# Dreiecks mit (Wurzel der Flaeche gegen die Basis desselben Koerpers); 0 = Abstand fest in Metern
MIT = os.environ.get('BINDUNG_MIT', '0') == '1'
# Gegenprobe Lagen (Dora 13.12.): 'feld' = jede Kleidecke folgt dem gewichteten Mittel der Verschiebung der FELD_K naechsten
# Koerperecken (Lagen an derselben Stelle bekommen fast dieselbe Verschiebung, keine Kreuzung an Achsel und Schritt);
# 'dreieck' = naechstes Dreieck mit Abstand entlang der Normale (bisher)
ART = os.environ.get('BINDUNG_ART', 'dreieck')
FELD_K = int(os.environ.get('BINDUNG_FELD_K', '16'))


def _mw(o):
    return np.array(o.matrix_world)


def _co(o, key=None):
    """Weltlage der Ecken: Basis oder Formschluessel key (fehlt er am Netz: Basis)."""
    n = len(o.data.vertices)
    P = np.empty(n * 3)
    ks = o.data.shape_keys
    if key and ks and key in ks.key_blocks:
        ks.key_blocks[key].data.foreach_get('co', P)
    elif ks:
        ks.reference_key.data.foreach_get('co', P)
    else:
        o.data.vertices.foreach_get('co', P)
    M = _mw(o)
    return P.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]


def _setze(o, P, key=None):
    """Weltlage P als Basis (key None) oder Formschluessel key schreiben."""
    M = np.linalg.inv(_mw(o))
    L = (P @ M[:3, :3].T + M[:3, 3]).ravel()
    ks = o.data.shape_keys
    if key is None:
        o.data.vertices.foreach_set('co', L)
        if ks: ks.reference_key.data.foreach_set('co', L)
    else:
        if not ks: o.shape_key_add(name='Basis', from_mix=False)
        kb = o.data.shape_keys.key_blocks.get(key) or o.shape_key_add(name=key, from_mix=False)
        kb.data.foreach_set('co', L)
    o.data.update()


def _keys(o):
    ks = o.data.shape_keys
    return [kb.name for kb in ks.key_blocks if kb != ks.reference_key] if ks else []


class Koerper:
    """Die Koerpernetze als ein Dreiecksnetz (Reihenfolge der Netze fest), je Form (Basis oder Schluessel)."""
    def __init__(self, netze):
        self.netze = list(netze)
        T, b = [], 0
        for o in self.netze:
            o.data.calc_loop_triangles()
            t = np.empty(len(o.data.loop_triangles) * 3, dtype=np.int64)
            o.data.loop_triangles.foreach_get('vertices', t)
            T.append(t.reshape(-1, 3) + b); b += len(o.data.vertices)
        self.T = np.concatenate(T)
        self.n = b
        self.formen = sorted({k for o in self.netze for k in _keys(o)})
        self._z = [(o.name, len(o.data.vertices)) for o in self.netze]

    def V(self, key=None):
        return np.concatenate([_co(o, key) for o in self.netze])

    def zeichen(self):
        return self._z

    def speichern(self, p):
        # Form des Koerpers als Datei (Basis und alle Schluessel), z. B. der fertige Volkskoerper fuer den Schrank
        d = {'T': self.T, 'namen': np.array([z[0] for z in self._z]), 'anzahl': np.array([z[1] for z in self._z]),
             'formen': np.array(self.formen), 'V__basis': self.V()}
        for f in self.formen: d['V_' + f] = self.V(f)
        np.savez_compressed(p, **d)


class KoerperDatei:
    # wie Koerper, aus Koerper.speichern
    def __init__(self, p):
        d = np.load(p)
        self.T = d['T']; self.formen = [str(x) for x in d['formen']]
        self._z = list(zip([str(x) for x in d['namen']], [int(x) for x in d['anzahl']]))
        self.n = int(sum(x[1] for x in self._z))
        self._V = {None: d['V__basis']}
        for f in self.formen: self._V[f] = d['V_' + f]

    def V(self, key=None):
        return self._V.get(key, self._V[None])

    def zeichen(self):
        return self._z


def _rahmen(V, T, tri):
    a, b, c = V[T[tri, 0]], V[T[tri, 1]], V[T[tri, 2]]
    n = np.cross(b - a, c - a)
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
    e1 = b - a
    e1 /= np.maximum(np.linalg.norm(e1, axis=1, keepdims=True), 1e-12)
    e2 = np.cross(n, e1)
    return a, b, c, n, e1, e2


def heften(P, V, T, bvh=None):
    """Bindung der Punkte P an das Netz (V, T): Dreieck, baryzentrische Lage, Abstand entlang der Normale, Rest in der Ebene."""
    if bvh is None: bvh = BVHTree.FromPolygons(V.tolist(), T.tolist(), all_triangles=True)
    tri = np.empty(len(P), dtype=np.int64); loc = np.empty_like(P)
    for i, p in enumerate(P):
        l, _, f, _ = bvh.find_nearest(p)
        tri[i] = f; loc[i] = l
    a, b, c, n, e1, e2 = _rahmen(V, T, tri)
    # baryzentrisch (loc liegt im Dreieck oder auf seinem Rand)
    v0, v1, v2 = b - a, c - a, loc - a
    d00 = (v0 * v0).sum(1); d01 = (v0 * v1).sum(1); d11 = (v1 * v1).sum(1); d20 = (v2 * v0).sum(1); d21 = (v2 * v1).sum(1)
    den = np.maximum(d00 * d11 - d01 * d01, 1e-18)
    bv = (d11 * d20 - d01 * d21) / den; bw = (d00 * d21 - d01 * d20) / den
    bary = np.stack([1 - bv - bw, bv, bw], 1)
    r = P - (bary[:, :1] * a + bary[:, 1:2] * b + bary[:, 2:] * c)
    off = np.stack([(r * e1).sum(1), (r * e2).sum(1), (r * n).sum(1)], 1)
    return {'tri': tri, 'bary': bary, 'off': off}


def _groesse(V, T, tri):
    a, b, c = V[T[tri, 0]], V[T[tri, 1]], V[T[tri, 2]]
    return np.sqrt(np.maximum(np.linalg.norm(np.cross(b - a, c - a), axis=1), 1e-14))


def feld_heften(P, V, kd):
    idx = np.empty((len(P), FELD_K), dtype=np.int64); w = np.empty((len(P), FELD_K))
    for i, p in enumerate(P):
        r = kd.find_n(p, FELD_K)
        idx[i] = [x[1] for x in r]
        d = np.array([x[2] for x in r])
        w[i] = 1.0 / (d + 0.005) ** 2
    w /= w.sum(1, keepdims=True)
    return {'idx': idx, 'w': w, 'v0': V[idx], 'off': np.zeros((len(P), 3)) + np.linalg.norm(P - V[idx[:, 0]], axis=1)[:, None]}


def lesen(bd, V, T, Vbasis=None):
    if 'idx' in bd:
        # Verschiebung der Koerperecken gegen ihre Lage beim Heften, gewichtet; Lage = Punkt beim Heften + Verschiebung
        return bd['p0'] + (bd['w'][:, :, None] * (V[bd['idx']] - bd['v0'])).sum(1)
    a, b, c, n, e1, e2 = _rahmen(V, T, bd['tri'])
    br = bd['bary']; o = bd['off']
    if Vbasis is not None:
        # Verhaeltnis jetzt gegen das Verhaeltnis beim Heften (Kleid an einer Statur des Koerpers geheftet: dort schon mitgewachsen)
        r = _groesse(V, T, bd['tri']) / _groesse(Vbasis, T, bd['tri']) / bd.get('r0', 1.0)
        o = o.copy(); o[:, 2] *= np.clip(r, 0.5, 2.0)
    return br[:, :1] * a + br[:, 1:2] * b + br[:, 2:] * c + o[:, :1] * e1 + o[:, 1:2] * e2 + o[:, 2:] * n


def _gleich(P, tol=1e-4):
    # Gruppen gleicher Lage (Naehte: Ecken doppelt an derselben Stelle); Rueckgabe Gruppennummer je Ecke
    _, inv = np.unique(np.round(P / tol).astype(np.int64), axis=0, return_inverse=True)
    return inv.ravel()


def _nachbarn(o):
    E = np.empty(len(o.data.edges) * 2, dtype=np.int64); o.data.edges.foreach_get('vertices', E)
    E = E.reshape(-1, 2)
    # Naehte: Ecken an gleicher Stelle gelten als verbunden (sonst reisst das Kleid an der Naht auf)
    inv = _gleich(_co(o))
    order = np.argsort(inv, kind='stable'); g = inv[order]
    gl = order[1:][g[1:] == g[:-1]]; vor = order[:-1][g[1:] == g[:-1]]
    return np.concatenate([E, np.stack([vor, gl], 1)]) if len(gl) else E


def glaetten(o, U, abstand):
    """Verschiebung U je Ecke ueber die Kanten des Kleids glaetten; nahe Ecken (Abstand zum Koerper bis NAH) bleiben fest."""
    a = np.clip((np.abs(abstand) - NAH) / max(WEIT, 1e-6), 0, 1) * GLATT
    if not a.any() or RUNDEN <= 0: return U
    E = _nachbarn(o)
    if not len(E): return U
    n = len(U)
    grad = np.bincount(E[:, 0], minlength=n) + np.bincount(E[:, 1], minlength=n)
    U0 = U.copy(); X = U.copy()
    for _ in range(RUNDEN):
        S = np.zeros_like(X)
        for k in range(3):
            S[:, k] = np.bincount(E[:, 0], X[E[:, 1], k], n) + np.bincount(E[:, 1], X[E[:, 0], k], n)
        M = np.where(grad[:, None] > 0, S / np.maximum(grad[:, None], 1), X)
        X = (1 - a[:, None]) * U0 + a[:, None] * M
    return X


class Bindung:
    """Kleid an Koerper geheftet, je Form des Kleids (Basis und Schluessel) an dieselbe Form des Koerpers (Statur, Kopfformen,
    unter_*; fehlt sie am Koerper: an seine Basis)."""
    def __init__(self, koerper, kleid):
        self.k = koerper if isinstance(koerper, Koerper) else Koerper(koerper)
        self.kleid = [o for o in kleid if o.type == 'MESH' and len(o.data.vertices)]
        self.daten = {}
        bvhs = {}
        for o in self.kleid:
            for key in [None] + _keys(o):
                kf = key if key in self.k.formen else None
                if kf not in bvhs:
                    V = self.k.V(kf)
                    if ART == 'feld':
                        from mathutils.kdtree import KDTree
                        bvh = KDTree(len(V))
                        for i, v in enumerate(V): bvh.insert(v, i)
                        bvh.balance()
                    else:
                        bvh = BVHTree.FromPolygons(V.tolist(), self.k.T.tolist(), all_triangles=True)
                    bvhs[kf] = (V, bvh)
                V, bvh = bvhs[kf]
                P = _co(o, key)
                if ART == 'feld':
                    h = feld_heften(P, V, bvh); h['p0'] = P
                else:
                    h = heften(P, V, self.k.T, bvh)
                if MIT and kf is not None and kf.startswith('statur_'):
                    h['r0'] = _groesse(V, self.k.T, h['tri']) / _groesse(self.k.V(None), self.k.T, h['tri'])
                self.daten[(o.name, key)] = (h, P)
        print('BINDUNG geheftet', len(self.kleid), 'Netze,', sum(len(o.data.vertices) for o in self.kleid), 'Ecken an',
              self.k.n, 'Koerperecken, Formen', self.k.formen)

    def anwenden(self, koerper_neu, formen_dazu=()):
        """Kleid auf die Formen des neuen Koerpers (gleiche Netze, gleiche Ecken; z. B. derselbe Koerper nach dem Volk) setzen.
        formen_dazu: Formschluessel, die das Kleid neu bekommt (Statur am Menschen: Koerper hat sie, Kleid noch nicht)."""
        kn = koerper_neu if isinstance(koerper_neu, (Koerper, KoerperDatei)) else Koerper(koerper_neu)
        if [x[1] for x in kn.zeichen()] != [x[1] for x in self.k.zeichen()]:
            raise RuntimeError('BINDUNG: anderer Koerper %s gegen %s' % (kn.zeichen(), self.k.zeichen()))
        Vs = {}
        groesste = 0.0
        alle_keys = sorted({k for o in self.kleid for k in _keys(o)} | set(formen_dazu))
        for key in [None] + alle_keys:
            # je Form alle Netze zusammen: Ecken an gleicher Stelle (Naehte, auch zwischen Netzen) bekommen dieselbe Lage
            stuecke = []
            for o in self.kleid:
                if key is not None and key not in _keys(o) and key not in formen_dazu: continue
                src = (o.name, key) if (o.name, key) in self.daten else (o.name, None)
                bd, P0 = self.daten[src]
                kf = key if key in self.k.formen else None
                if kf not in Vs: Vs[kf] = kn.V(kf)
                # Verschiebung gegen die gebundene Lage derselben Form, gleich geglaettet fuer jede Form (linear: der
                # Schluessel traegt nur die Formdifferenz)
                if None not in Vs: Vs[None] = kn.V(None)
                vb = Vs[None] if (MIT and kf is not None and kf.startswith('statur_')) else None
                stuecke.append((o, P0, P0 + glaetten(o, lesen(bd, Vs[kf], self.k.T, vb) - P0, bd['off'][:, 2])))
            if not stuecke: continue
            P0a = np.concatenate([x[1] for x in stuecke]); Pa = np.concatenate([x[2] for x in stuecke])
            inv = _gleich(P0a)
            n = inv.max() + 1
            M = np.stack([np.bincount(inv, Pa[:, c], n) for c in range(3)], 1) / np.bincount(inv, minlength=n)[:, None]
            Pa = M[inv]
            a = 0
            for o, P0, _ in stuecke:
                P = Pa[a:a + len(P0)]; a += len(P0)
                if key is not None:
                    groesste = max(groesste, float(np.linalg.norm(P - _co(o), axis=1).max()))
                _setze(o, P, key)
        print('BINDUNG angewandt', len(self.kleid), 'Netze; groesste Schluesselverschiebung %.1f cm' % (100 * groesste))
