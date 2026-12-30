#!/usr/bin/env python3
# Jorins Kettenhemd mit Wappenrock: setzt das neue Hemd (kettenhemd_jorin/<MODELL>.glb, eigene Form und eigene Bilder, ohne Körper) in
# das fertige Modell der Person ein, ohne Blender. Dazu am Modell selbst: Schulterstumpf der Haut weg, Halsansatz unter den Kragen,
# Ärmel weg bis auf die Handschuhe, Hosenbund geschlossen und unter das Hemd gezogen. Alles andere (Umhang, Gerüst, Bilder) bleibt
# Zahl für Zahl stehen, das prüft das Skript am Ende selbst. Zahlen in kettenhemd_jorin/<MODELL>.json.
# Eigener Weg neben kettenhemd.py: Jorin ist kein Held (leute-kauf.json), sein Kleid heißt nach Stücken und das Hemd kommt dazu.
# Läuft nach den Blöcken des Kauf-Caches (godot.yml „Kettenhemd (Jorin)“). Aufruf: kettenhemd_jorin.py <held_L_jorin_M.bin> <MODELL>
import json, os, sys
import numpy as np

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import kettenhemd as K

ORDNER = os.path.join(HIER, 'kettenhemd_jorin')
TYP = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}


class Netz:
    """ein Netz (ein Stück) als Felder; Lage in Metern, z nach oben (wie Blender)"""

    def __init__(self, g, name):
        self.g = g
        self.knoten = g.knoten(name)
        assert self.knoten >= 0, 'Netz fehlt: ' + name
        self.p = g.j['meshes'][g.j['nodes'][self.knoten]['mesh']]['primitives']
        assert len(self.p) == 1, name
        self.p = self.p[0]
        self.feld = {k: self._lies(v) for k, v in self.p['attributes'].items()}
        self.ziele = [{k: self._lies(v) for k, v in t.items()} for t in self.p.get('targets', [])]
        self.dreiecke = self._lies(self.p['indices']).reshape(-1, 3).astype(np.int64)

    def _lies(self, i):
        a = self.g.j['accessors'][i]
        f = np.frombuffer(self.g.lies(i), TYP[a['componentType']])
        return (f.reshape(a['count'], -1) if a['type'] != 'SCALAR' else f).copy()

    def lage(self):
        p = self.feld['POSITION'].astype(np.float64)
        return np.stack([p[:, 0], -p[:, 2], p[:, 1]], 1)

    def setze_lage(self, x):
        self.feld['POSITION'] = np.stack([x[:, 0], x[:, 2], -x[:, 1]], 1).astype(np.float32)

    def stuecke(self):
        """Nummer des zusammenhängenden Stücks je Punkt"""
        nr = np.arange(len(self.feld['POSITION']))
        while True:
            alt = nr.copy()
            klein = nr[self.dreiecke].min(1)
            for s in range(3): np.minimum.at(nr, self.dreiecke[:, s], klein)
            nr = nr[nr]
            if (nr == alt).all(): return nr

    def behalte(self, bleibt):
        neu = np.cumsum(bleibt) - 1
        self.feld = {k: v[bleibt] for k, v in self.feld.items()}
        self.ziele = [{k: v[bleibt] for k, v in t.items()} for t in self.ziele]
        self.dreiecke = neu[self.dreiecke[bleibt[self.dreiecke].all(1)]]

    def dazu(self, quelle):
        """hängt Kopien der Punkte quelle an, gibt ihre Nummern zurück"""
        n = len(self.feld['POSITION'])
        self.feld = {k: np.concatenate([v, v[quelle]]) for k, v in self.feld.items()}
        self.ziele = [{k: np.concatenate([v, v[quelle]]) for k, v in t.items()} for t in self.ziele]
        return np.arange(n, n + len(quelle))

    def schreibe(self):
        def neu(i, f, grenzen=False):
            a = {k: v for k, v in self.g.j['accessors'][i].items() if k not in ('sparse', 'min', 'max')}
            a['count'] = len(f)
            if grenzen: a['min'] = f.min(0).tolist(); a['max'] = f.max(0).tolist()
            alt = self.g.j['accessors'][i].get('bufferView')
            n = self.g.neu_zugriff(a, f.tobytes())
            if alt is not None and 'target' in self.g.j['bufferViews'][alt]:
                self.g.j['bufferViews'][self.g.j['accessors'][n]['bufferView']]['target'] = self.g.j['bufferViews'][alt]['target']
            return n
        self.p['attributes'] = {k: neu(v, self.feld[k], k == 'POSITION') for k, v in self.p['attributes'].items()}
        if self.ziele:
            self.p['targets'] = [{k: neu(v, z[k], k == 'POSITION') for k, v in t.items()} for t, z in zip(self.p['targets'], self.ziele)]
        i = self.p['indices']
        self.p['indices'] = neu(i, self.dreiecke.reshape(-1).astype(TYP[self.g.j['accessors'][i]['componentType']]))


def weich(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def haut(n, w):
    x, nr = n.lage(), n.stuecke()
    s = w['stumpf']
    weg = np.zeros(len(x), bool)
    for k in np.unique(nr):
        p = x[nr == k]
        if p[:, 2].min() < s['unten_z'] and p[:, 2].max() <= s['oben_z'] and np.ptp(p[:, 0]) > s['breit']: weg |= nr == k
    n.behalte(~weg)
    x, e = n.lage(), w['einzug']
    dy = x[:, 1] - e['mitte_y']
    r = np.hypot(x[:, 0], dy)
    f = (1 - weich(*e['hoehe'], x[:, 2])) * weich(*e['radius'], r)
    f[(x[:, 2] >= e['bis_z']) | (r <= e['radius'][0]) | (f <= 0.001)] = 0
    s = 1 - e['anteil'] * f
    n.setze_lage(np.stack([x[:, 0] * s, e['mitte_y'] + dy * s, x[:, 2] - e['tiefer'] * f], 1))
    return int(weg.sum()), int((f > 0).sum())


def handschuhe(n, w):
    x, nr = np.abs(n.lage()[:, 0]), n.stuecke()
    innen = np.full(len(x), np.inf)
    np.minimum.at(innen, nr, x)
    n.behalte(innen[nr] >= w['ab_x'])
    return len(n.feld['POSITION'])


def kappe(n, w, knochen):
    x = n.lage()
    k = np.concatenate([n.dreiecke[:, [0, 1]], n.dreiecke[:, [1, 2]], n.dreiecke[:, [2, 0]]])
    _, erst, zahl = np.unique(np.sort(k, 1), axis=0, return_index=True, return_counts=True)
    rand = k[erst[zahl == 1]]
    rand = rand[(x[rand][:, :, 2] >= w['ab_z']).all(1)]
    punkte = np.unique(rand)
    m = np.array([0.0, x[punkte][:, 1].mean(), min(w['max_z'], x[punkte][:, 2].mean() - w['tiefer'])])
    neu = n.dazu(np.concatenate([punkte, punkte[:1]]))     # Ring mit der Farbe des Flecks und die Mitte
    n.feld['TEXCOORD_0'][neu] = w['uv']
    n.feld['NORMAL'][neu] = (0, 1, 0)
    if 'COLOR_0' in n.feld: n.feld['COLOR_0'][neu] = np.iinfo(n.feld['COLOR_0'].dtype).max if n.feld['COLOR_0'].dtype.kind == 'u' else 1
    mitte = neu[-1]
    x = n.lage(); x[mitte] = m; n.setze_lage(x)
    g = n.feld['WEIGHTS_0']; g[mitte] = 0; g[mitte, 0] = np.iinfo(g.dtype).max if g.dtype.kind == 'u' else 1
    n.feld['JOINTS_0'][mitte] = 0; n.feld['JOINTS_0'][mitte, 0] = knochen
    for t in n.ziele:
        for f in t.values(): f[mitte] = 0
    ring = np.zeros(len(x), np.int64); ring[punkte] = neu[:-1]
    a, b = rand[:, 0], rand[:, 1]
    oben = np.cross(x[b] - x[a], m - x[a])[:, 2] >= 0
    d = np.stack([np.where(oben, ring[a], ring[b]), np.where(oben, ring[b], ring[a]), np.full(len(a), mitte)], 1)
    n.dreiecke = np.concatenate([n.dreiecke, d])
    return len(d)


def strahl(o, d, a, b, c, lang):
    """Abstand zur ersten Fläche (a, b, c), unendlich ohne Treffer"""
    e1, e2 = b - a, c - a
    h = np.cross(d, e2); det = (e1 * h).sum(1)
    gut = np.abs(det) > 1e-14; inv = np.where(gut, 1 / np.where(gut, det, 1), 0)
    s = o - a; u = (s * h).sum(1) * inv
    q = np.cross(s, e1); v = (q @ d) * inv; t = (e2 * q).sum(1) * inv
    t = t[gut & (u >= 0) & (v >= 0) & (u + v <= 1) & (t >= 0) & (t <= lang)]
    return t.min() if len(t) else np.inf


def bund(n, w, hemden):
    a, b, c = (np.concatenate([h.lage()[h.dreiecke[:, k]] for h in hemden]) for k in range(3))
    x, zahl = n.lage(), 0
    for i, p in enumerate(x):
        r = np.hypot(p[0], p[1] - w['mitte_y'])
        if not w['von_z'] <= p[2] <= w['bis_z'] or r < w['ab_radius']: continue
        d = np.array([p[0], p[1] - w['mitte_y'], 0]) / r
        o = np.array([0, w['mitte_y'], np.clip(p[2], *w['strahl_z'])]) + d * w['strahl_aussen']
        t = strahl(o, -d, a, b, c, w['strahl_lang'])
        if t == np.inf: continue
        ziel = w['strahl_aussen'] - t - next(m for ab, m in w['abstand'] if p[2] >= ab)
        neu = r + (ziel - r) * weich(w['von_z'], w['voll_z'], p[2])
        if r > ziel and neu < r:
            x[i, :2] = d[0] * neu, w['mitte_y'] + d[1] * neu
            zahl += 1
    n.setze_lage(x)
    return zahl


def setze(held, modell):
    w = json.load(open(os.path.join(ORDNER, modell + '.json'), encoding='utf-8'))
    z, t = K.Glb(held), K.Glb(os.path.join(ORDNER, modell + '.glb'))
    if z.knoten(w['neu'][0]) >= 0:
        print('KETTENHEMD %s: schon eingesetzt' % modell)
        return
    vorher = K.abdruck(z)
    n = Netz(z, w['haut']['netz']); weg, ein = haut(n, w['haut']); n.schreibe()
    n = Netz(z, w['handschuhe']['netz']); hand = handschuhe(n, w['handschuhe']); n.schreibe()
    n = Netz(z, w['hose']['netz']); zu = kappe(n, w['hose']['kappe'], z.gelenke().index(w['hose']['kappe']['knochen']))
    enger = bund(n, w['hose']['bund'], [Netz(t, h) for h in w['hemd']]); n.schreibe()
    ist = {'haut_weg': weg, 'handschuhe': hand, 'kappe': zu}
    if ist != w['soll']: sys.exit('FEHLER Kettenhemd %s: das Modell ist ein anderes: %s statt %s' % (modell, ist, w['soll']))
    karte = K.karte_gelenke(t, z)
    hose = z.knoten(w['hose']['netz'])
    for name in w['neu']:     # neben die Hose, am selben Gerüst
        netz = K.netz_hinueber(t, t.j['nodes'][t.knoten(name)]['mesh'], z, karte)
        z.j['nodes'].append({'name': name, 'mesh': netz, 'skin': z.j['nodes'][hose]['skin']})
        for liste in [k['children'] for k in z.j['nodes'] if hose in k.get('children', [])] + [s['nodes'] for s in z.j['scenes'] if hose in s['nodes']]:
            liste.append(len(z.j['nodes']) - 1)
    z.schreibe(held + '.neu')
    nachher = K.abdruck(K.Glb(held + '.neu'))
    fremd = sorted(k for k in set(vorher) | set(nachher) if vorher.get(k) != nachher.get(k)
                   and k not in w['neu'] + [w[k2]['netz'] for k2 in ('haut', 'handschuhe', 'hose')])
    if fremd: sys.exit('FEHLER Kettenhemd %s: auch anders als vorher: %s' % (modell, ', '.join(fremd)))
    os.replace(held + '.neu', held)
    g = K.Glb(held)
    print('KETTENHEMD %s eingesetzt: %d Netze, %d Dreiecke, Hals %d und Hosenbund %d Punkte; unverändert: %s' % (modell, len(nachher) - 1,
          sum(K.dreiecke(g, k) for k in nachher), ein, enger, ', '.join(sorted(k for k in vorher if vorher[k] == nachher.get(k)))))


if __name__ == '__main__':
    if len(sys.argv) != 3: sys.exit('Aufruf: kettenhemd_jorin.py <held.bin> <MODELL>')
    setze(sys.argv[1], sys.argv[2])
