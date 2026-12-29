#!/usr/bin/env python3
# Kettenhemd des Wachsoldaten (Chef 29.12.: Muster am Mann und Kettenhemd der Frau angenommen; gebaut von Gemini außerhalb des Repos,
# C:\Bornim\ergebnisse\kettenhemd). Setzt das neue Hemd in den fertig gebauten Helden ein, ohne Blender und ohne das Modell neu zu
# schreiben: nur die Netze Kleid_CHEST, Kleid_CHEST_unter_CLOAK und Kleid_LEGS werden getauscht, Kleid_LEGS_unter_* entfallen (die
# Hose ist jetzt geschlossen), alles andere bleibt Zahl für Zahl stehen (Netze, Gerüst, Bilder; belegt mit „vergleich“).
#   Teil   kettenhemd/<MODELL>.glb: Hemd und Hemd unter dem Umhang, eigene Form und eigenes Bild, ohne Gerüst (Knochen nur als Namen)
#   Kappe  Hose aus dem Leib des Modells, gebaut beim Bau mit kettenhemd_kappe.py (aus dem Kaufkörper, darum nicht im Repo)
# Läuft nach allen Blöcken des Kauf-Caches (godot.yml „Kettenhemd“): die Völker (held_voelker.py) und der Schrank (KETTE) leiten aus dem
# Wachsoldaten ab und sind dann schon gebaut, sie bleiben wie sie sind. Zahlen in kettenhemd.json.
# Aufruf:
#   kettenhemd.py setze <held.bin> <teil.glb> <kappe.glb> <held-klassen.json> <MODELL>   tauscht an Ort und Stelle; schon getauscht: nichts
#   kettenhemd.py vergleich <vorher.bin> <nachher.bin>                                    was außer den drei Netzen anders ist (Ende 1)
#   kettenhemd.py teil <quelle.glb> <teil.glb>                                            Teil aus Geminis fertigem Modell lösen
import copy, hashlib, json, os, struct, sys

HIER = os.path.dirname(os.path.abspath(__file__))
WERTE = json.load(open(os.path.join(HIER, 'kettenhemd.json'), encoding='utf-8'))
HEMD = WERTE['hemd']          # Netze aus dem Teil
HOSE = WERTE['hose']          # Netz aus der Kappe
WEG = WERTE['weg']            # Netze, die entfallen
STOFF = WERTE['stoff']        # Name des Stoffs am Hemd
MARKE = 'kettenhemd'          # extras am Knoten des Hemds: schon getauscht
GROESSE = {5120: 1, 5121: 1, 5122: 2, 5123: 2, 5125: 4, 5126: 4}
ZAHL = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}


class Glb:
    """glTF-Binärdatei: j (JSON), bv (Bytes je bufferView)"""

    def __init__(self, pfad=None):
        self.j = {'asset': {'version': '2.0'}}
        self.bv = []
        if pfad:
            b = open(pfad, 'rb').read()
            assert b[:4] == b'glTF', pfad
            n = struct.unpack('<I', b[12:16])[0]
            self.j = json.loads(b[20:20 + n])
            roh = b[20 + n + 8:]
            assert len(self.j.get('buffers', [])) <= 1, 'mehr als ein Puffer'
            for v in self.j.get('bufferViews', []):
                assert 'byteStride' not in v, 'verschränkte Daten'
                self.bv.append(roh[v.get('byteOffset', 0):v.get('byteOffset', 0) + v['byteLength']])

    def teile(self, i):
        """Bytes eines Zugriffs wie abgelegt: (Grund oder None, Stellen und Werte der dünnen Ablage oder None)"""
        a = self.j['accessors'][i]
        breit = ZAHL[a['type']] * GROESSE[a['componentType']]
        grund = None
        if 'bufferView' in a:
            o = a.get('byteOffset', 0)
            grund = self.bv[a['bufferView']][o:o + a['count'] * breit]
        duenn = None
        if 'sparse' in a:
            s = a['sparse']
            o = s['indices'].get('byteOffset', 0)
            st = self.bv[s['indices']['bufferView']][o:o + s['count'] * GROESSE[s['indices']['componentType']]]
            o = s['values'].get('byteOffset', 0)
            duenn = (st, self.bv[s['values']['bufferView']][o:o + s['count'] * breit])
        return grund, duenn

    def lies(self, i):
        """Bytes eines Zugriffs, ausgeschrieben (ohne Ablage: Nullen; dünne Ablage eingesetzt)"""
        a = self.j['accessors'][i]
        breit = ZAHL[a['type']] * GROESSE[a['componentType']]
        grund, duenn = self.teile(i)
        if duenn is None:
            return grund if grund is not None else bytes(a['count'] * breit)
        d = bytearray(grund if grund is not None else bytes(a['count'] * breit))
        f = {5121: 'B', 5123: 'H', 5125: 'I'}[a['sparse']['indices']['componentType']]
        for n, st in enumerate(struct.unpack('<%d%s' % (a['sparse']['count'], f), duenn[0])):
            d[st * breit:(st + 1) * breit] = duenn[1][n * breit:(n + 1) * breit]
        return bytes(d)

    def sicht(self, daten):
        self.bv.append(daten)
        self.j.setdefault('bufferViews', []).append({'buffer': 0, 'byteLength': len(daten)})
        return len(self.bv) - 1

    def neu_zugriff(self, a, grund, duenn=None):
        a = copy.deepcopy({k: v for k, v in a.items() if k not in ('bufferView', 'byteOffset')})
        if grund is not None:
            a['bufferView'] = self.sicht(grund)
        if duenn is not None:
            a['sparse']['indices'] = {'bufferView': self.sicht(duenn[0]), 'componentType': a['sparse']['indices']['componentType']}
            a['sparse']['values'] = {'bufferView': self.sicht(duenn[1])}
        else:
            a.pop('sparse', None)
        self.j.setdefault('accessors', []).append(a)
        return len(self.j['accessors']) - 1

    def knoten(self, name):
        for i, n in enumerate(self.j['nodes']):
            if n.get('name') == name:
                return i
        return -1

    def gelenke(self):
        return [self.j['nodes'][k]['name'] for k in self.j['skins'][0]['joints']]

    def schreibe(self, pfad):
        """räumt auf (nur was die Szene braucht) und schreibt"""
        j = self.j
        nutz = {k: [] for k in ('nodes', 'meshes', 'accessors', 'materials', 'textures', 'images', 'samplers', 'skins')}

        def nimm(art, i):
            if i is None or i in nutz[art]:
                return
            nutz[art].append(i)
            x = j[art][i]
            if art == 'nodes':
                for c in x.get('children', []):
                    nimm('nodes', c)
                nimm('meshes', x.get('mesh'))
                nimm('skins', x.get('skin'))
            elif art == 'skins':
                nimm('accessors', x.get('inverseBindMatrices'))
                for c in x['joints']:
                    nimm('nodes', c)
                nimm('nodes', x.get('skeleton'))
            elif art == 'meshes':
                for p in x['primitives']:
                    for v in p['attributes'].values():
                        nimm('accessors', v)
                    nimm('accessors', p.get('indices'))
                    for t in p.get('targets', []):
                        for v in t.values():
                            nimm('accessors', v)
                    nimm('materials', p.get('material'))
            elif art == 'materials':
                def bilder(d):
                    if isinstance(d, dict):
                        for k, v in d.items():
                            if isinstance(v, dict) and 'index' in v and k.lower().endswith('texture'):
                                nimm('textures', v['index'])
                            bilder(v)
                bilder(x)
            elif art == 'textures':
                nimm('images', x.get('source'))
                nimm('samplers', x.get('sampler'))
        for s in j['scenes']:
            for n in s['nodes']:
                nimm('nodes', n)
        assert not j.get('animations'), 'Bewegungen im Modell'
        karte = {art: {alt: neu for neu, alt in enumerate(sorted(l))} for art, l in nutz.items()}
        aus = {k: v for k, v in j.items() if k not in nutz and k not in ('bufferViews', 'buffers')}
        for art in nutz:
            if art in j:
                aus[art] = [copy.deepcopy(j[art][i]) for i in sorted(nutz[art])]
        for n in aus['nodes']:
            if 'children' in n:
                n['children'] = [karte['nodes'][c] for c in n['children'] if c in karte['nodes']]
                if not n['children']:
                    del n['children']
            for k, art in (('mesh', 'meshes'), ('skin', 'skins')):
                if k in n:
                    n[k] = karte[art][n[k]]
        for s in aus['scenes']:
            s['nodes'] = [karte['nodes'][n] for n in s['nodes']]
        for s in aus.get('skins', []):
            s['joints'] = [karte['nodes'][c] for c in s['joints']]
            if 'skeleton' in s:
                s['skeleton'] = karte['nodes'][s['skeleton']]
            if 'inverseBindMatrices' in s:
                s['inverseBindMatrices'] = karte['accessors'][s['inverseBindMatrices']]
        for m in aus['meshes']:
            for p in m['primitives']:
                p['attributes'] = {k: karte['accessors'][v] for k, v in p['attributes'].items()}
                if 'indices' in p:
                    p['indices'] = karte['accessors'][p['indices']]
                if 'targets' in p:
                    p['targets'] = [{k: karte['accessors'][v] for k, v in t.items()} for t in p['targets']]
                if 'material' in p:
                    p['material'] = karte['materials'][p['material']]

        def bilder_neu(d):
            if isinstance(d, dict):
                for k, v in d.items():
                    if isinstance(v, dict) and 'index' in v and k.lower().endswith('texture'):
                        v['index'] = karte['textures'][v['index']]
                    bilder_neu(v)
        for m in aus.get('materials', []):
            bilder_neu(m)
        for t in aus.get('textures', []):
            if 'source' in t:
                t['source'] = karte['images'][t['source']]
            if 'sampler' in t:
                t['sampler'] = karte['samplers'][t['sampler']]
        # Daten: je Zugriff und je Bild ein eigener Abschnitt, auf vier Bytes ausgerichtet
        roh = bytearray()
        sichten = []

        def lege(daten, ziel=None):
            while len(roh) % 4:
                roh.append(0)
            v = {'buffer': 0, 'byteOffset': len(roh), 'byteLength': len(daten)}
            if ziel is not None:
                v['target'] = ziel
            roh.extend(daten)
            sichten.append(v)
            return len(sichten) - 1
        for a_alt, a in zip(sorted(nutz['accessors']), aus.get('accessors', [])):
            grund, duenn = self.teile(a_alt)
            a.pop('byteOffset', None)
            if grund is not None:
                a['bufferView'] = lege(grund, j['bufferViews'][j['accessors'][a_alt]['bufferView']].get('target'))
            if duenn is not None:
                a['sparse']['indices'] = {'bufferView': lege(duenn[0]), 'componentType': a['sparse']['indices']['componentType']}
                a['sparse']['values'] = {'bufferView': lege(duenn[1])}
        for b in aus.get('images', []):
            b['bufferView'] = lege(self.bv[b['bufferView']])
        while len(roh) % 4:
            roh.append(0)
        aus['bufferViews'] = sichten
        aus['buffers'] = [{'byteLength': len(roh)}]
        txt = json.dumps(aus, separators=(',', ':'), ensure_ascii=False).encode('utf-8')
        while len(txt) % 4:
            txt += b' '
        with open(pfad, 'wb') as f:
            f.write(b'glTF' + struct.pack('<II', 2, 12 + 8 + len(txt) + 8 + len(roh)))
            f.write(struct.pack('<I', len(txt)) + b'JSON' + txt)
            f.write(struct.pack('<I', len(roh)) + b'BIN\x00' + bytes(roh))


def gelenke_um(daten, typ, karte):
    """JOINTS_0 auf die Reihenfolge des Ziels"""
    f = {5121: 'B', 5123: 'H'}[typ]
    w = struct.unpack('<%d%s' % (len(daten) // struct.calcsize(f), f), daten)
    return struct.pack('<%dH' % len(w), *[karte[x] for x in w])


def netz_hinueber(q, qi, z, karte, stoff=None):
    """Netz qi aus q nach z; karte: Gelenk in q -> Gelenk in z; stoff: Stoff in z statt des eigenen. Rückgabe: Netz in z"""
    m = copy.deepcopy(q.j['meshes'][qi])
    fertig = {}

    def acc(i, gelenk=False):
        k = (i, gelenk)
        if k not in fertig:
            a = copy.deepcopy(q.j['accessors'][i])
            grund, duenn = q.teile(i)
            if gelenk:
                assert duenn is None and grund is not None
                grund = gelenke_um(grund, a['componentType'], karte)
                a['componentType'] = 5123
            fertig[k] = z.neu_zugriff(a, grund, duenn)
        return fertig[k]
    for p in m['primitives']:
        p['attributes'] = {k: acc(v, k.startswith('JOINTS_')) for k, v in p['attributes'].items()}
        if 'indices' in p:
            p['indices'] = acc(p['indices'])
        if 'targets' in p:
            p['targets'] = [{k: acc(v) for k, v in t.items()} for t in p['targets']]
        if stoff is not None:
            p['material'] = stoff
        elif 'material' in p:
            p['material'] = stoff_hinueber(q, p['material'], z)
    z.j['meshes'].append(m)
    return len(z.j['meshes']) - 1


def stoff_hinueber(q, qi, z):
    m = copy.deepcopy(q.j['materials'][qi])
    for i, x in enumerate(z.j['materials']):
        if x.get('name') == m.get('name'):
            return i

    def bilder(d):
        if isinstance(d, dict):
            for k, v in d.items():
                if isinstance(v, dict) and 'index' in v and k.lower().endswith('texture'):
                    t = copy.deepcopy(q.j['textures'][v['index']])
                    if 'source' in t:
                        b = copy.deepcopy(q.j['images'][t['source']])
                        b['bufferView'] = z.sicht(q.bv[b['bufferView']])
                        z.j.setdefault('images', []).append(b)
                        t['source'] = len(z.j['images']) - 1
                    if 'sampler' in t:
                        z.j.setdefault('samplers', []).append(copy.deepcopy(q.j['samplers'][t['sampler']]))
                        t['sampler'] = len(z.j['samplers']) - 1
                    z.j.setdefault('textures', []).append(t)
                    v['index'] = len(z.j['textures']) - 1
                bilder(v)
    bilder(m)
    z.j['materials'].append(m)
    return len(z.j['materials']) - 1


def karte_gelenke(q, z):
    zn = {n: i for i, n in enumerate(z.gelenke())}
    fehlt = [n for n in q.gelenke() if n not in zn]
    assert not fehlt, 'Knochen fehlen im Modell: %s' % fehlt
    return [zn[n] for n in q.gelenke()]


def dreiecke(g, name):
    k = g.knoten(name)
    if k < 0 or 'mesh' not in g.j['nodes'][k]:
        return 0
    return sum(g.j['accessors'][p['indices']]['count'] // 3 for p in g.j['meshes'][g.j['nodes'][k]['mesh']]['primitives'])


def setze(held, teil, kappe, info, modell):
    z = Glb(held)
    k0 = z.knoten(HEMD[0])
    assert k0 >= 0, '%s ohne %s' % (held, HEMD[0])
    if z.j['nodes'][k0].get('extras', {}).get(MARKE):
        print('KETTENHEMD %s: schon eingesetzt' % modell)
        return
    vor = sum(dreiecke(z, n['name']) for n in z.j['nodes'] if 'mesh' in n)
    t = Glb(teil)
    c = Glb(kappe)
    kt = karte_gelenke(t, z)
    for name in HEMD:
        qi = t.knoten(name)
        assert qi >= 0 and z.knoten(name) >= 0, name
        z.j['nodes'][z.knoten(name)]['mesh'] = netz_hinueber(t, t.j['nodes'][qi]['mesh'], z, kt)
    # die Hose behält ihren Stoff (das Bild des Modells), die Kappe bringt nur die Form
    zk = z.knoten(HOSE)
    stoff = z.j['meshes'][z.j['nodes'][zk]['mesh']]['primitives'][0]['material']
    z.j['nodes'][zk]['mesh'] = netz_hinueber(c, c.j['nodes'][c.knoten(HOSE)]['mesh'], z, karte_gelenke(c, z), stoff)
    for name in WEG:
        k = z.knoten(name)
        if k < 0:
            continue
        for n in z.j['nodes']:
            if k in n.get('children', []):
                n['children'].remove(k)
        for s in z.j['scenes']:
            if k in s['nodes']:
                s['nodes'].remove(k)
    z.j['nodes'][k0].setdefault('extras', {})[MARKE] = WERTE['fassung']
    z.schreibe(held + '.neu')
    n = Glb(held + '.neu')
    nach = sum(dreiecke(n, x['name']) for x in n.j['nodes'] if 'mesh' in x)
    os.replace(held + '.neu', held)
    # held-klassen.json: Netze, Teile unter anderen Teilen und Dreiecke der Tracht
    d = json.load(open(info, encoding='utf-8'))
    tr = d['trachten'][modell]
    tr['netze'] = [x for x in tr['netze'] if x not in WEG]
    tr['unter'] = {k: v for k, v in tr.get('unter', {}).items() if k not in WEG}
    tr['dreiecke'] = tr['dreiecke'] - vor + nach
    json.dump(d, open(info, 'w'), indent=1)   # wie held_klassen.py
    print('KETTENHEMD %s eingesetzt: %d statt %d Dreiecke, %s' % (modell, nach, vor, ', '.join('%s %d' % (x, dreiecke(n, x)) for x in HEMD + [HOSE])))


def abdruck(g):
    """je Knoten mit Netz: Prüfsumme über alle Daten des Netzes; dazu Gerüst und Bilder"""
    d = {}
    for n in g.j['nodes']:
        if 'mesh' not in n:
            continue
        h = hashlib.sha256()
        for p in g.j['meshes'][n['mesh']]['primitives']:
            for k, v in sorted(p['attributes'].items()):
                h.update(k.encode() + g.lies(v))
            h.update(g.lies(p['indices']))
            for t in p.get('targets', []):
                for k, v in sorted(t.items()):
                    h.update(k.encode() + g.lies(v))
            m = g.j['materials'][p['material']]
            h.update(json.dumps({k: v for k, v in m.items() if k != 'pbrMetallicRoughness'}, sort_keys=True).encode())
            tx = m.get('pbrMetallicRoughness', {}).get('baseColorTexture')
            if tx:
                h.update(g.bv[g.j['images'][g.j['textures'][tx['index']]['source']]['bufferView']])
        h.update(json.dumps({k: v for k, v in n.items() if k in ('translation', 'rotation', 'scale', 'matrix')}, sort_keys=True).encode())
        h.update(json.dumps(g.j['meshes'][n['mesh']].get('extras', {}), sort_keys=True).encode())
        d[n['name']] = h.hexdigest()[:16]
    s = g.j['skins'][0]
    h = hashlib.sha256(g.lies(s['inverseBindMatrices']))
    for k in s['joints']:
        x = g.j['nodes'][k]
        h.update(json.dumps([x['name'], x.get('translation'), x.get('rotation'), x.get('scale'),
                             [g.j['nodes'][c]['name'] for c in x.get('children', []) if c in s['joints']]]).encode())
    d['(Gerüst)'] = h.hexdigest()[:16]
    return d


def vergleich(a, b):
    x, y = abdruck(Glb(a)), abdruck(Glb(b))
    anders = sorted(k for k in set(x) | set(y) if x.get(k) != y.get(k))
    fremd = [k for k in anders if k not in HEMD + [HOSE] + WEG]
    print('KETTENHEMD Vergleich: %d Netze und das Gerüst gleich; anders: %s' % (len([k for k in x if x[k] == y.get(k)]), ', '.join(anders) or 'nichts'))
    if fremd:
        print('FEHLER Kettenhemd: auch anders als vorher: %s' % ', '.join(fremd))
        return 1
    return 0


def teil(quelle, ziel):
    """löst Hemd und Hemd unter dem Umhang aus Geminis fertigem Modell: ohne Gerüst (die Knochen bleiben als leere Knoten mit Namen)"""
    q = Glb(quelle)
    z = Glb()
    namen = q.gelenke()
    z.j.update({'scene': 0, 'scenes': [{'name': 'Scene', 'nodes': []}], 'nodes': [], 'meshes': [], 'materials': [], 'textures': [],
                'images': [], 'accessors': [], 'bufferViews': [], 'skins': [{'name': 'Knochen', 'joints': list(range(len(namen)))}]})
    for n in namen:
        z.j['nodes'].append({'name': n})
        z.j['scenes'][0]['nodes'].append(len(z.j['nodes']) - 1)
    for name in HEMD:
        k = q.knoten(name)
        assert k >= 0 and not any(x in q.j['nodes'][k] for x in ('translation', 'rotation', 'scale', 'matrix')), name
        m = netz_hinueber(q, q.j['nodes'][k]['mesh'], z, list(range(len(namen))))
        z.j['meshes'][m]['name'] = name
        z.j['nodes'].append({'name': name, 'mesh': m, 'skin': 0})
        z.j['scenes'][0]['nodes'].append(len(z.j['nodes']) - 1)
    for m in z.j['materials']:
        m['name'] = STOFF
    z.schreibe(ziel)
    g = Glb(ziel)
    print('KETTENHEMD Teil %s: %s, %d Bytes' % (os.path.basename(ziel), ', '.join('%s %d Dreiecke' % (x, dreiecke(g, x)) for x in HEMD), os.path.getsize(ziel)))


if __name__ == '__main__':
    a = sys.argv[1:]
    if a[:1] == ['setze'] and len(a) == 6:
        setze(*a[1:])
    elif a[:1] == ['vergleich'] and len(a) == 3:
        sys.exit(vergleich(a[1], a[2]))
    elif a[:1] == ['teil'] and len(a) == 3:
        teil(a[1], a[2])
    else:
        sys.exit('Aufruf: kettenhemd.py setze|vergleich|teil … (siehe Kopf)')
