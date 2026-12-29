# 2074 (Chef 26.11., Garrick; Runde „alte Fehler“ 29.12.): an Garricks Brust stach die Haut durch den Kittel (Flecken in jeder Haltung, auch
# aus Spielentfernung). Sein Modell kommt seit NPC_STUFE4 (23.12.) fertig aus dem Kaufrepo (godot.yml „Held je Klasse“, SHA256 geprueft),
# kauf_kleid.py Schritt 7 (Koerper unter der Kleidung weg) laeuft fuer ihn nicht mehr. Gemessen an der Ruhelage: 72 Ecken der Haut am Rumpf,
# 25 davon liegen bis 2,2 cm VOR dem Kittel, der Rest 2 bis 14 mm darunter; mit ausgeblendeter Haut ist der Kittel geschlossen.
# Darum nach dem Laden, nur fuer Personen mit leute.json kauf.haut_unter_kleid: Dreiecke der Haut fallen weg, deren drei Ecken am Rumpf
# haengen (groesstes Gewicht an einem Knochen aus „knochen“) und unter Kleidung liegen: der Strahl entlang der Normale trifft binnen
# aussen_m ein Kleid, oder der Strahl gegen die Normale trifft binnen innen_m die Aussenseite eines Kleids (die Ecke liegt davor).
# Wie kauf_kleid.py Schritt 7 (VERDECKT), aber am fertigen Modell. Geaendert wird nur die Dreiecksliste der Haut in der Datei (Reihenfolge
# der bleibenden Dreiecke gleich, Zahl kleiner); Ecken, Gewichte, Stoffe und alle anderen Netze bleiben Byte fuer Byte.
# Aufruf: bl/bin/python -I tools/blender348/v3/npc_haut.py <Ordner mit held_L_<id>_<M|W>.glb>   (mathutils aus bpy; ohne Eintrag: nichts)
import json, os, struct, sys
import numpy as np
import bpy   # stellt mathutils bereit (bl/bin/python)
from mathutils import Vector
from mathutils.bvhtree import BVHTree

HIER = os.path.dirname(os.path.abspath(__file__))
SCHLUESSEL = ('knochen', 'aussen_m', 'innen_m', 'ansatz_m')
HAUT = 'Haut'; KLEID = 'Kleid'
FORM = {5120: 'b', 5121: 'B', 5122: 'h', 5123: 'H', 5125: 'I', 5126: 'f'}
ZAHL = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}


def lies(j, bin_, nr):
    a = j['accessors'][nr]; bv = j['bufferViews'][a['bufferView']]
    if 'sparse' in a: raise SystemExit('NPCHAUT: Accessor %d ist sparse' % nr)
    dt = np.dtype('<' + FORM[a['componentType']]); k = ZAHL[a['type']]
    ab = bv.get('byteOffset', 0) + a.get('byteOffset', 0); schritt = bv.get('byteStride') or dt.itemsize * k
    roh = np.frombuffer(bin_, dtype=np.uint8, count=schritt * (a['count'] - 1) + dt.itemsize * k, offset=ab)
    w = np.lib.stride_tricks.as_strided(roh, (a['count'], dt.itemsize * k), (schritt, 1))
    w = np.ascontiguousarray(w).view(dt).reshape(a['count'], k)
    if a.get('normalized'): w = w.astype(np.float64) / np.iinfo(dt).max
    return w


def netz(j, name):
    n = [nd for nd in j['nodes'] if 'mesh' in nd and str(nd.get('name', '')).startswith(name)]
    return [(nd['name'], p) for nd in n for p in j['meshes'][nd['mesh']]['primitives']]


def schneide(pfad, e):
    d = bytearray(open(pfad, 'rb').read())
    if d[:4] != b'glTF': raise SystemExit('NPCHAUT: %s ist keine GLB-Datei' % pfad)
    jl = struct.unpack('<I', d[12:16])[0]; j = json.loads(bytes(d[20:20 + jl]))
    b0 = 20 + jl + 8; bin_ = memoryview(d)[b0:b0 + struct.unpack('<I', d[20 + jl:24 + jl])[0]]
    haut = netz(j, HAUT); kleid = netz(j, KLEID)
    if len(haut) != 1 or not kleid: raise SystemExit('NPCHAUT: %s: %d Hautnetze, %d Kleidnetze' % (pfad, len(haut), len(kleid)))
    V = []; F = []
    for _, p in kleid:
        if p.get('mode', 4) != 4: continue
        pos = lies(j, bin_, p['attributes']['POSITION']); ix = lies(j, bin_, p['indices']).reshape(-1, 3) + len(V)
        V += [Vector(v) for v in pos.tolist()]; F += ix.tolist()
    bvh = BVHTree.FromPolygons(V, F)
    p = haut[0][1]; at = p['attributes']
    pos = lies(j, bin_, at['POSITION']); nrm = lies(j, bin_, at['NORMAL']); gel = lies(j, bin_, at['JOINTS_0']); gew = lies(j, bin_, at['WEIGHTS_0'])
    haut_node = next(nd for nd in j['nodes'] if nd.get('name') == haut[0][0])
    namen = [str(j['nodes'][k].get('name', '')) for k in j['skins'][haut_node['skin']]['joints']]
    gross = gel[np.arange(len(gel)), gew.argmax(1)]
    rumpf = np.array([namen[int(g)].startswith(tuple(e['knochen'])) for g in gross])
    unter = np.zeros(len(pos), bool); davor = 0
    for i in np.where(rumpf)[0]:
        v = Vector(pos[i].tolist()); n = Vector(nrm[i].tolist()).normalized()
        if bvh.ray_cast(v + n * e['ansatz_m'], n, e['aussen_m'])[0] is not None: unter[i] = True; continue
        h = bvh.ray_cast(v - n * e['ansatz_m'], -n, e['innen_m'])
        if h[0] is not None and h[1].dot(n) > 0: unter[i] = True; davor += 1
    a = j['accessors'][p['indices']]; bv = j['bufferViews'][a['bufferView']]
    if a['componentType'] not in (5123, 5125) or bv.get('byteStride'): raise SystemExit('NPCHAUT: %s: Dreiecksliste der Haut unerwartet' % pfad)
    ix = lies(j, bin_, p['indices']).reshape(-1, 3)
    bleibt = ix[~unter[ix].all(1)]
    weg = len(ix) - len(bleibt)
    if weg:
        ab = b0 + bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        roh = bleibt.astype('<' + FORM[a['componentType']]).tobytes()
        d[ab:ab + len(roh)] = roh
        a['count'] = int(bleibt.size)
        js = json.dumps(j, separators=(',', ':'), ensure_ascii=False).encode('utf-8')
        if len(js) > jl: raise SystemExit('NPCHAUT: %s: Beschreibung waechst (%d > %d)' % (pfad, len(js), jl))
        d[20:20 + jl] = js + b' ' * (jl - len(js))
        open(pfad, 'wb').write(d)
    return len(ix), weg, int(rumpf.sum()), int(unter.sum()), davor


def main():
    ordner = sys.argv[1]
    L = json.load(open(os.path.join(HIER, 'leute.json'), encoding='utf-8'))
    for i in sorted(k for k in L if k != '_liesmich'):
        e = L[i].get('kauf', {}).get('haut_unter_kleid')
        if e is None: continue
        falsch = sorted(k for k in e if not k.startswith('_') and k not in SCHLUESSEL) + sorted(k for k in SCHLUESSEL if k not in e)
        if falsch: raise SystemExit('leute.json %s kauf.haut_unter_kleid: unbekannt oder fehlt %s' % (i, falsch))
        pfad = os.path.join(ordner, 'held_L_%s_%s.glb' % (i, 'W' if L[i].get('sex') == 'w' else 'M'))
        if not os.path.isfile(pfad): print('NPCHAUT %s: %s fehlt, nichts geschnitten' % (i, os.path.basename(pfad))); continue
        alle, weg, rumpf, unter, davor = schneide(pfad, e)
        print('NPCHAUT %s: %d von %d Dreiecken der Haut weg (Rumpf %d Ecken, unter Kleidung %d, davon vor dem Kleid %d)' % (i, weg, alle, rumpf, unter, davor))


if __name__ == '__main__':
    main()
