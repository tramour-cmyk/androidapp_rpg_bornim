# Heinrich 14.12. (Probe, nicht main; Auftrag AUFTRAG-UMHANG-NEU.md): neuer Umhang direkt am gekauften Koerper.
# Liest, was godot/tests/passform_posen.gd herausschreibt (Netz der Figur, Knochenlagen je Bild), und kennt drei Schritte:
#   zaehl <posen>                       Gegenzaehlung ohne Ruhemaske: Ecken aller anderen Lagen, die vor der Aussenwand des Umhangs
#                                       liegen (0,5-3 cm = durch, 3-6 cm = tiefer), je Bewegung das schlechteste Bild, Summe
#   bau <posen> <alt.bin> <neu.bin> [regel|suche]
#                                       Form: Huelle von Koerper und Armen im Stehen, von den Schultern gerade herab, vorn offen;
#                                       Gewichte: regel = Lage darunter; suche = je Ecke gegen Durchstich in allen Bildern gesucht
# Aufruf: ~/bl/bin/python -I umhang_neu.py zaehl|bau ...
# Einstellwerte (m), nur fuer die Probe:
import sys, json, struct, os
import numpy as np
import bpy  # noqa: laedt mathutils
from mathutils import Vector
from mathutils.bvhtree import BVHTree

OBEN, SAUM = float(os.environ.get('OBEN', '1.585')), 0.42        # Kragen und Saum (Saum wie heute)
WINKEL = float(os.environ.get('WINKEL', '105'))                  # halbe Oeffnung nach vorn: der Umhang reicht hinten herum bis 105 Grad je Seite
LUFT, DICK = 0.022, 0.008       # Abstand der Aussenwand zur Huelle, Dicke des Tuchs
NY, NT = 52, 45
KAND = ['pelvis', 'spine_01', 'spine_02', 'spine_03', 'neck_01', 'clavicle_l', 'clavicle_r', 'upperarm_l', 'upperarm_r', 'thigh_l', 'thigh_r']
RAND_PEN, L_DEHN, L_GLATT = 0.008, float(os.environ.get('L_DEHN', '1.0')), 2e-4
RUNDEN = int(os.environ.get('RUNDEN', '150'))


def M4(a):
    m = np.zeros(a.shape[:-1] + (4, 4), np.float64)
    m[..., :3, 0] = a[..., 0:3]; m[..., :3, 1] = a[..., 3:6]; m[..., :3, 2] = a[..., 6:9]; m[..., :3, 3] = a[..., 9:12]; m[..., 3, 3] = 1
    return m


class Figur:
    def __init__(s, d):
        j = json.load(open(d + '/netz.json')); s.kn = j['knochen']; s.lname = j['lname']; nb = len(s.kn)
        s.V = np.fromfile(d + '/V.f32', '<f4').reshape(-1, 3).astype(np.float64); s.N = np.fromfile(d + '/N.f32', '<f4').reshape(-1, 3).astype(np.float64)
        s.tri = np.fromfile(d + '/tri.i32', '<i4').reshape(-1, 3); s.lage = np.fromfile(d + '/lage.i32', '<i4')
        bs = np.fromfile(d + '/bs.i32', '<i4'); ws = np.fromfile(d + '/ws.f32', '<f4'); bp = M4(np.fromfile(d + '/bp.f32', '<f4').reshape(-1, 12))
        P = M4(np.fromfile(d + '/posen.f32', '<f4').reshape(-1, nb, 12))
        s.W = np.zeros((len(s.V), nb)); bind = np.zeros((nb, 4, 4)); bind[:] = np.eye(4); o = 0
        for t in j['teile']:
            n, anz, bb = t['n'], t['anz'], np.array(t['bb'])
            b_ = bb[bs[o:o + anz * n].reshape(anz, n)]; w_ = ws[o:o + anz * n].reshape(anz, n); o += anz * n
            for k in range(n): np.add.at(s.W, (np.arange(t['b0'], t['b0'] + anz), b_[:, k]), w_[:, k])
            for q, b in enumerate(bb):
                if b >= 0: bind[b] = bp[t['bp_ab'] + q]
        s.W /= np.maximum(s.W.sum(1, keepdims=True), 1e-9)
        s.S = P @ bind[None]                      # (Bilder, Knochen, 4, 4): Lage * Bindung
        s.um = np.array([n.startswith('Teil_UMHANG') for n in s.lname])[s.lage]

    def haut(s, p, V=None, N=None, W=None):
        V = s.V if V is None else V; W = s.W if W is None else W
        T = (W @ s.S[p].reshape(len(s.kn), 16)).reshape(-1, 4, 4)
        v = np.einsum('nij,nj->ni', T[:, :3, :3], V) + T[:, :3, 3]
        if N is None: return v
        n = np.einsum('nij,nj->ni', T[:, :3, :3], N); return v, n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)


def aussen_flaechen(V, tri, zc):
    """Flaechen des Umhangs, deren Normale in der Ruhelage von der Koerperachse weg zeigt (Aussenwand)."""
    a, b, c = V[tri[:, 0]], V[tri[:, 1]], V[tri[:, 2]]; n = np.cross(b - a, c - a); m = (a + b + c) / 3
    return (n[:, 0] * m[:, 0] + n[:, 2] * (m[:, 2] - zc)) > 0


def aussen_paar(V, tu, tU):
    """Aussenwand eines geschlossenen Tuchs: je Flaeche die Gegenwand durch die Tuchdicke suchen; aussen ist, was weiter vom Koerper liegt."""
    bvC = BVHTree.FromPolygons([Vector(x) for x in V], [tuple(int(i) for i in t) for t in tu])
    bvU = BVHTree.FromPolygons([Vector(x) for x in V], [tuple(int(i) for i in t) for t in tU])
    a, b, c = V[tu[:, 0]], V[tu[:, 1]], V[tu[:, 2]]; n = np.cross(b - a, c - a); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12); m = (a + b + c) / 3
    aus = np.zeros(len(tu), bool)
    for f in range(len(tu)):
        h = bvC.ray_cast(Vector(m[f] - n[f] * 1e-4), Vector(-n[f]), 0.06)
        d0 = bvU.find_nearest(Vector(m[f]))[3]
        if h[0] is None: aus[f] = (n[f, 0] * m[f, 0] + n[f, 2] * (m[f, 2] + 0.02)) > 0
        else: aus[f] = d0 > bvU.find_nearest(h[0])[3]
    return aus


def zaehl(d, bew):
    F = Figur(d); um = F.um; tu = F.tri[um[F.tri].all(1)]
    aus = aussen_paar(F.V, tu, F.tri[(~um)[F.tri].all(1)]); ta = tu[aus]
    print('AUSSENWAND %d von %d Flaechen' % (aus.sum(), len(aus)))
    and_ = np.where(~um)[0]; je = {}; wo = {}
    for p in range(1, len(F.S)):
        v, n = F.haut(p, N=F.N)
        bv = BVHTree.FromPolygons([Vector(x) for x in v], [tuple(int(i) for i in t) for t in ta])
        lo, hi = v[np.unique(ta)].min(0) - 0.07, v[np.unique(ta)].max(0) + 0.07
        nd = 0; nt = 0; w_ = {}
        for i in and_[((v[and_] > lo) & (v[and_] < hi)).all(1)]:
            h = bv.ray_cast(Vector(v[i] - n[i] * 0.001), Vector(-n[i]), 0.06)
            if h[0] is None or h[1].dot(Vector(n[i])) <= 0.2: continue
            if h[3] >= 0.03: nt += 1
            elif h[3] >= 0.005:
                nd += 1; k = F.lname[F.lage[i]].split('#')[0].split('.')[0]; w_[k] = w_.get(k, 0) + 1
        b = bew[(p - 1) // 4]
        if nd >= je.get(b, (-1, 0))[0]: je[b] = (nd, max(nt, je.get(b, (0, 0))[1])); wo[b] = w_
        else: je[b] = (je[b][0], max(nt, je[b][1]))
    ges = {}
    for b in wo:
        for k, x in wo[b].items(): ges[k] = ges.get(k, 0) + x
    print('GEGEN %s: durch %d, tiefer %d | %s' % (d, sum(x[0] for x in je.values()), sum(x[1] for x in je.values()), json.dumps(dict(sorted(ges.items(), key=lambda x: -x[1])), ensure_ascii=False)))
    for b in bew: print('GEGENBEW %s %d %d' % (b, je[b][0], je[b][1]))


def huelle2(P):
    P = sorted(map(tuple, P))
    def halb(pts):
        h = []
        for p in pts:
            while len(h) >= 2 and (h[-1][0] - h[-2][0]) * (p[1] - h[-2][1]) - (h[-1][1] - h[-2][1]) * (p[0] - h[-2][0]) <= 0: h.pop()
            h.append(p)
        return h
    u = halb(P); o = halb(P[::-1]); return np.array(u[:-1] + o[:-1])


def strahl2(H, c, d):
    r = 0.0
    for i in range(len(H)):
        a, b = H[i] - c, H[(i + 1) % len(H)] - c; e = b - a; den = d[0] * e[1] - d[1] * e[0]
        if abs(den) < 1e-12: continue
        t = (a[0] * e[1] - a[1] * e[0]) / den; u = (a[0] * d[1] - a[1] * d[0]) / den
        if t > 0 and -1e-9 <= u <= 1 + 1e-9: r = max(r, t)
    return r


def simplex(w):
    u = -np.sort(-w, axis=1); cs = np.cumsum(u, 1) - 1; k = np.arange(1, w.shape[1] + 1)
    rho = (u - cs / k > 0).sum(1); th = cs[np.arange(len(w)), rho - 1] / rho
    return np.maximum(w - th[:, None], 0)


def bau(d, alt, neu, art, bew):
    F = Figur(d); p0 = 1 + 4 * bew.index('Stehen'); zc = -0.02; nb = len(F.kn); KI = [F.kn.index(k) for k in KAND]
    unt = ~F.um & ~np.array([n.startswith(('Teil_RANGER_HOOD', 'RegularMale')) for n in F.lname])[F.lage]   # Lagen darunter ohne Kopf und Kapuze
    tU = F.tri[unt[F.tri].all(1)]
    v0, n0 = F.haut(p0, N=F.N)
    # ---- Form im Stehen: je Hoehe die Huelle von Rumpf und Armen, nach unten nie enger, vorn offen
    ys = np.linspace(OBEN, SAUM, NY); th = np.radians(np.linspace(-WINKEL, WINKEL, NT)); R = np.zeros((NY, NT)); pu = v0[unt]
    if os.environ.get('RUECKEN') == '1':   # Umhang nur ueber den Ruecken: die Arme zaehlen nicht zur Huelle
        arm = [b for b, k in enumerate(F.kn) if k.split('_')[0] in ('upperarm', 'lowerarm', 'hand', 'thumb', 'index', 'middle', 'ring', 'pinky')]
        pu = v0[unt & (F.W[:, arm].sum(1) < 0.3)]
    for a, y in enumerate(ys):
        q = pu[np.abs(pu[:, 1] - y) < 0.03][:, [0, 2]]
        if len(q) < 3: R[a] = R[a - 1]; continue
        H = huelle2(q)
        for k, t in enumerate(th): R[a, k] = strahl2(H, np.array([0, zc]), np.array([np.sin(t), -np.cos(t)]))
        if a: R[a] = np.maximum(R[a], R[a - 1])
    Rroh = R.copy()
    for _ in range(3):
        R[1:-1] = 0.25 * R[:-2] + 0.5 * R[1:-1] + 0.25 * R[2:]; R[:, 1:-1] = 0.25 * R[:, :-2] + 0.5 * R[:, 1:-1] + 0.25 * R[:, 2:]
    R = np.maximum(R, Rroh)   # Glaetten nur nach aussen
    tt = np.linspace(-1, 1, NT)
    falte = 0.008 * np.clip((1.38 - ys) / 0.5, 0, 1)[:, None] * np.sin(tt * 7.5 * np.pi)[None]
    def gitter(r):
        return np.stack([r * np.sin(th)[None], np.repeat(ys[:, None], NT, 1), zc - r * np.cos(th)[None]], -1).reshape(-1, 3)
    Xa = gitter(R + LUFT + falte); Xi = gitter(R + LUFT - DICK + falte); n = NY * NT
    idx = np.arange(n).reshape(NY, NT); fl = []
    for a in range(NY - 1):
        for k in range(NT - 1):
            p, q, r_, s_ = idx[a, k], idx[a, k + 1], idx[a + 1, k + 1], idx[a + 1, k]
            fl += [(p, s_, q), (q, s_, r_)]
    fl = np.array(fl)
    if not aussen_flaechen(Xa, fl, zc).mean() > 0.5: fl = fl[:, ::-1]
    rd = list(idx[0]) + list(idx[1:, -1]) + list(idx[-1, -2::-1]) + list(idx[-2:0:-1, 0]); band = []
    for a in range(len(rd)):
        p, q = rd[a], rd[(a + 1) % len(rd)]; band += [(p, q, q + n), (p, q + n, p + n)]
    band = np.array(band); X = np.vstack([Xa, Xi]); TR = np.vstack([fl, fl[:, ::-1] + n, band])
    # Wicklung des Bands: so, dass der Koerper geschlossen ist (jede Kante einmal in jeder Richtung)
    ka = set(map(tuple, np.vstack([fl[:, [0, 1]], fl[:, [1, 2]], fl[:, [2, 0]]])))
    if (int(band[0, 0]), int(band[0, 1])) in ka: TR[-len(band):] = band[:, ::-1]
    # ---- Gewichte nach Regel: Lage darunter (naechster Punkt im Stehen), Arme ans Schluesselbein, Kopf an den Hals, Unterschenkel an den Oberschenkel
    bvU = BVHTree.FromPolygons([Vector(x) for x in v0], [tuple(int(i) for i in t) for t in tU])
    Wr = np.zeros((n, nb))
    for i in range(n):
        c, _, fi, _ = bvU.find_nearest(Vector(Xi[i])); e = tU[fi]; dd = 1.0 / np.maximum(np.linalg.norm(v0[e] - np.array(c), axis=1), 1e-4)
        Wr[i] = (dd[:, None] * F.W[e]).sum(0) / dd.sum()
    ziel = {}
    for b, k in enumerate(F.kn):
        z = None
        for s_ in 'lr':
            if k.endswith('_' + s_) and k.split('_')[0] in ('upperarm', 'lowerarm', 'hand', 'thumb', 'index', 'middle', 'ring', 'pinky'): z = 'clavicle_' + s_
            if k.endswith('_' + s_) and k.split('_')[0] in ('calf', 'foot', 'ball'): z = 'thigh_' + s_
        if k == 'Head': z = 'neck_01'
        if k == 'root': z = 'pelvis'
        if z: ziel[b] = F.kn.index(z)
    if os.environ.get('BEIN', '1') == '0':   # Gegenprobe: der Umhang haengt nicht an den Beinen
        for k in ('thigh_l', 'thigh_r'): ziel[F.kn.index(k)] = F.kn.index('pelvis')
        for b in list(ziel):
            if F.kn[ziel[b]].startswith('thigh'): ziel[b] = F.kn.index('pelvis')
    if os.environ.get('RUECKEN') == '1':   # haengt nur an Rumpf und Wirbelsaeule
        for b_ in range(nb):
            if F.kn[b_].startswith('clavicle') or F.kn[ziel.get(b_, b_)].startswith('clavicle'): ziel[b_] = F.kn.index('spine_03')
    for b, z in ziel.items(): Wr[:, z] += Wr[:, b]; Wr[:, b] = 0
    g = Wr.reshape(NY, NT, nb)
    for _ in range(6):
        g[1:-1] = 0.25 * g[:-2] + 0.5 * g[1:-1] + 0.25 * g[2:]; g[:, 1:-1] = 0.25 * g[:, :-2] + 0.5 * g[:, 1:-1] + 0.25 * g[:, 2:]
    Wk = Wr[:, KI]; Wk /= Wk.sum(1, keepdims=True)

    def ruhe(Wk_):
        Wv = np.zeros((2 * n, nb)); Wv[:, KI] = np.vstack([Wk_, Wk_])
        T = (Wv @ F.S[p0].reshape(nb, 16)).reshape(-1, 4, 4); Ti = np.linalg.inv(T)
        return np.einsum('nij,nj->ni', Ti[:, :3, :3], X) + Ti[:, :3, 3], Wv

    if art == 'suche':
        # ---- Suche: je Ecke die Gewichte, mit denen in allen Bildern am wenigsten durch das Tuch sticht; das Tuch darf sich kaum dehnen
        kanten = []
        for a in range(NY):
            for k in range(NT):
                for da, dk in ((0, 1), (1, 0), (1, 1), (1, -1), (0, 2), (2, 0)):
                    if a + da < NY and 0 <= k + dk < NT: kanten.append((idx[a, k], idx[a + da, k + dk]))
        kanten = np.array(kanten); L0 = np.linalg.norm(Xi[kanten[:, 0]] - Xi[kanten[:, 1]], axis=1)
        nachb = [[] for _ in range(n)]
        for a, b in kanten[:]: nachb[a].append(b); nachb[b].append(a)
        bilder = list(range(1, len(F.S))); baum = {}
        def lage_unter(p):
            if p not in baum:
                v, nn = F.haut(p, N=F.N)
                baum[p] = (BVHTree.FromPolygons([Vector(x) for x in v], [tuple(int(i) for i in t) for t in tU]), nn)
            return baum[p]
        fest = [p for p in bilder if (p - 1) % 4 in (0, 2)]; B = len(KI); schritt = 0.02; alt_w = None; alt_v = 1e30
        def wert(Wk_, Vi):
            G = np.zeros_like(Wk_); pen_s = 0.0; dehn_s = 0.0; npen = 0
            for p in fest:
                Sk = F.S[p][KI]
                A = np.einsum('bij,nj->nbi', Sk[:, :3, :3], Vi) + Sk[None, :, :3, 3]
                c = np.einsum('nb,nbi->ni', Wk_, A); gc = np.zeros_like(c)
                bv, nn = lage_unter(p)
                for i in range(n):
                    h = bv.find_nearest(Vector(c[i]), 0.08)
                    if h[0] is None: continue
                    nrm = nn[tU[h[2]]].sum(0); nrm /= max(np.linalg.norm(nrm), 1e-9)
                    dist = float((c[i] - np.array(h[0])) @ nrm)
                    if dist < RAND_PEN:
                        gc[i] -= 2 * (RAND_PEN - dist) * nrm; pen_s += (RAND_PEN - dist) ** 2; npen += 1
                e = c[kanten[:, 0]] - c[kanten[:, 1]]; l = np.maximum(np.linalg.norm(e, axis=1), 1e-9); f = (2 * L_DEHN * (l - L0) / l)[:, None] * e
                np.add.at(gc, kanten[:, 0], f); np.add.at(gc, kanten[:, 1], -f); dehn_s += float(((l - L0) ** 2).sum())
                G += np.einsum('ni,nbi->nb', gc, A)
            lap = np.array([Wk_[i] - Wk_[nachb[i]].mean(0) for i in range(n)]); G = G / len(fest) + 2 * L_GLATT * lap
            return (pen_s + L_DEHN * dehn_s) / len(fest) + L_GLATT * float((lap ** 2).sum()), G - G.mean(1, keepdims=True), pen_s / len(fest), npen / len(fest), dehn_s / len(fest)
        Vr, _ = ruhe(Wk); Vi = Vr[n:]
        for it in range(RUNDEN):
            v_, G, ps, npn, ds = wert(Wk, Vi)
            if it % 5 == 0 or it == RUNDEN - 1: print('SUCHE %d: Wert %.5f, Stich %.5f (%.1f Ecken je Bild), Dehnung %.5f, Schritt %.4f' % (it, v_, ps, npn, ds, schritt), flush=True)
            if v_ > alt_v * 1.0005 and alt_w is not None:
                Wk = alt_w; schritt *= 0.5; v_, G = alt_v, alt_G
            else: schritt *= 1.15
            alt_w, alt_v, alt_G = Wk, v_, G
            Wk = simplex(Wk - schritt * G / max(np.abs(G).max(), 1e-12))
            if it % 25 == 24: Vr, _ = ruhe(Wk); Vi = Vr[n:]; alt_v = 1e30
    # hoechstens 4 Knochen je Ecke
    kl = np.argsort(-Wk, 1)[:, 4:]; np.put_along_axis(Wk, kl, 0, 1); Wk /= Wk.sum(1, keepdims=True)
    Vr, Wv = ruhe(Wk)
    print('GEWICHTE je Knochen (Summe):', {k: round(float(Wk[:, i].sum()), 1) for i, k in enumerate(KAND)})
    # ---- Datei: Kopie der heutigen Schrankdatei, Netz ersetzt (Farbe und Tiefenmarke von der alten Rueckenmitte, Staturformen leer)
    a, b, c = Vr[TR[:, 0]], Vr[TR[:, 1]], Vr[TR[:, 2]]; fn = np.cross(b - a, c - a); Nr = np.zeros_like(Vr)
    for k in range(3): np.add.at(Nr, TR[:, k], fn)
    Nr /= np.maximum(np.linalg.norm(Nr, axis=1, keepdims=True), 1e-12)
    by = open(alt, 'rb').read(); nj = struct.unpack('<I', by[12:16])[0]; j = json.loads(by[20:20 + nj]); o0 = 20 + nj + 8
    puf = bytearray(by[o0:o0 + struct.unpack('<I', by[20 + nj:24 + nj])[0]])
    TYP = {5121: ('u1', 1), 5123: ('<u2', 2), 5125: ('<u4', 4), 5126: ('<f4', 4)}; ANZ = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}
    def lies(ai):
        A_ = j['accessors'][ai]; v = j['bufferViews'][A_['bufferView']]; t, g_ = TYP[A_['componentType']]; k = ANZ[A_['type']]
        return np.frombuffer(puf, dtype=t, count=A_['count'] * k, offset=v.get('byteOffset', 0) + A_.get('byteOffset', 0)).reshape(A_['count'], k).copy()
    def schreib(ai, D, ziel_=None):
        A_ = j['accessors'][ai]; t, g_ = TYP[A_['componentType']]
        while len(puf) % 4: puf.append(0)
        bv_ = {'buffer': 0, 'byteOffset': len(puf), 'byteLength': D.size * g_}
        if ziel_: bv_['target'] = ziel_
        puf.extend(D.astype(t).tobytes()); j['bufferViews'].append(bv_)
        A_['bufferView'] = len(j['bufferViews']) - 1; A_.pop('byteOffset', None); A_['count'] = len(D)
        if 'min' in A_: A_['min'] = [float(x) for x in D.min(0)]; A_['max'] = [float(x) for x in D.max(0)]
    gel = [j['nodes'][i]['name'] for i in j['skins'][0]['joints']]
    for nd in j['nodes']:
        if 'mesh' not in nd or 'UMHANG' not in nd['name']: continue
        pr = j['meshes'][nd['mesh']]['primitives'][0]; at = pr['attributes']; Va = lies(at['POSITION'])
        gross = Va[:, 1].max() - Va[:, 1].min()
        nah = np.full(len(Vr), int(np.argmin(((Va - np.array([0.0, 1.0, Va[:, 2].min()])) ** 2).sum(1))))   # eine Farbe: die der Rueckenmitte
        o4 = np.argsort(-Wv, 1)[:, :4]; w4 = np.take_along_axis(Wv, o4, 1); w4 /= w4.sum(1, keepdims=True)
        j4 = np.array([[gel.index(F.kn[b]) for b in r_] for r_ in o4]); j4[w4 <= 0] = 0
        for k, ai in at.items():
            D = {'POSITION': Vr, 'NORMAL': Nr, 'JOINTS_0': j4, 'WEIGHTS_0': w4}.get(k)
            schreib(ai, lies(ai)[nah] if D is None else D, 34962)
        for t_ in pr.get('targets', []):
            for k, ai in t_.items(): schreib(ai, np.zeros((len(Vr), 3)), 34962)
        j['accessors'][pr['indices']]['componentType'] = 5125; schreib(pr['indices'], TR.reshape(-1, 1), 34963)
        print('NETZ %s: %d Ecken, %d Flaechen (heute %d Ecken, Hoehe %.2f m)' % (nd['name'], len(Vr), len(TR), len(Va), gross))
    while len(puf) % 4: puf.append(0)
    j['buffers'][0]['byteLength'] = len(puf); js = json.dumps(j, separators=(',', ':')).encode()
    while len(js) % 4: js += b' '
    open(neu, 'wb').write(b'glTF' + struct.pack('<II', 2, 12 + 8 + len(js) + 8 + len(puf)) + struct.pack('<I', len(js)) + b'JSON' + js + struct.pack('<I', len(puf)) + b'BIN\x00' + bytes(puf))


if __name__ == '__main__':
    BEW = 'Arme_Verschraenkt Aufheben Bodensitz Bodensitz_raus Bodensitz_rein Drehen180_L Drehen180_R Drehen_L Drehen_R Gehen Gehen_axt Gehen_bogen Gehen_einhand Gehen_schild Gesten Hocken Hocken_raus Hocken_rein Ja_Nicken Kopf_Nein Nicken Rennen Rennen_axt Rennen_bogen Rennen_einhand Rennen_schild Rueckwaerts Rueckwaerts_L Rueckwaerts_R Ruhe_Greifen Ruhe_Tresen Ruhe_Trinken Ruhe_Weinen Seitschritt_L Seitschritt_R Sitzen Sitzen_raus Sitzen_rein Stehen Stehen_2 Stehen_3 Tisch_Heben Tresen_Zeigen'.split()
    if sys.argv[1] == 'zaehl': zaehl(sys.argv[2], BEW)
    else: bau(sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5] if len(sys.argv) > 5 else 'regel', BEW)
