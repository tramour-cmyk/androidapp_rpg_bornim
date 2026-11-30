#!/usr/bin/env python3
# 2121 (a): je Kaufperson und Held, was in der gebauten Datei (godot/daten/held_<modell>.bin, glb) gleich und was je Person anders ist:
# Netze (Name, Ecken, Formregler), Bilder (Bytes, md5), Kleidungsteile, Haare (leute.json). Ohne Bau, liest nur glTF-JSON und Bildbytes.
# Aufruf im Spielrepo nach bau_am_rechner.py --cache: python3 tools/messung_2121/liste_a.py [--md]
import hashlib, json, os, struct, sys
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
D = os.path.join(REPO, 'godot', 'daten')

def glb(p):
    b = open(p, 'rb').read()
    n = struct.unpack_from('<I', b, 12)[0]
    j = json.loads(b[20:20 + n])
    o = 20 + n
    bin_ = b''
    if o < len(b):
        m = struct.unpack_from('<I', b, o)[0]; bin_ = b[o + 8:o + 8 + m]
    return j, bin_, len(b)

def inhalt(p):
    j, bn, gr = glb(p)
    acc = j.get('accessors', []); bv = j.get('bufferViews', [])
    netze = {}
    for nd in j.get('nodes', []):
        if 'mesh' not in nd: continue
        me = j['meshes'][nd['mesh']]
        ecken = sum(acc[pr['attributes']['POSITION']]['count'] for pr in me['primitives'])
        ziele = me.get('extras', {}).get('targetNames', [])
        # Ecken-md5 (Lage): gleich, wenn das Netz in zwei Dateien dasselbe ist
        h = hashlib.md5()
        for pr in me['primitives']:
            a = acc[pr['attributes']['POSITION']]; v = bv[a['bufferView']]
            s = v.get('byteOffset', 0) + a.get('byteOffset', 0)
            h.update(bn[s:s + a['count'] * 12])
        netze[nd['name']] = {'ecken': ecken, 'regler': len(ziele), 'ziele': ziele, 'md5': h.hexdigest()[:8]}
    bilder = []
    for im in j.get('images', []):
        v = bv[im['bufferView']]; s = v.get('byteOffset', 0)
        dat = bn[s:s + v['byteLength']]
        bilder.append({'name': im.get('name', ''), 'kb': len(dat) // 1024, 'md5': hashlib.md5(dat).hexdigest()[:8]})
    return {'mb': gr / 1e6, 'netze': netze, 'bilder': bilder}

def main():
    lk = json.load(open(os.path.join(D, 'leute-kauf.json')))['trachten']
    L = json.load(open(os.path.join(REPO, 'tools/blender348/v3/leute.json')))
    hk = json.load(open(os.path.join(D, 'held-klassen.json')))
    held = [k for k in hk['trachten'] if k.count('_') == 1 and os.path.exists(os.path.join(D, 'held_%s.bin' % k))]
    personen = sorted(lk) + held
    I = {k: inhalt(os.path.join(D, 'held_%s.bin' % k)) for k in personen}
    # Bilder je md5: wie viele Dateien tragen dasselbe Bild
    zahl = {}
    for k in personen:
        for b in I[k]['bilder']: zahl[b['md5']] = zahl.get(b['md5'], 0) + 1
    zeilen = []
    for k in personen:
        x = I[k]; g = k[-1]
        pid = k[2:-2] if k.startswith('L_') else ''
        f = L.get(pid, {})
        kauf = f.get('kauf', {})
        haut = [n for n in x['netze'] if n.startswith(('Regular', 'Female_Regular', 'Superhero', 'Leib', 'Kopf'))]
        gleich = [n for n in x['netze'] if n.startswith(('Eye', 'Brow'))]
        kaufteil = [n for n in x['netze'] if n.startswith(('Male_', 'Female_')) and n not in haut]
        kleid = [n for n in x['netze'] if n not in haut + gleich + kaufteil]
        ecken_haut = sum(x['netze'][n]['ecken'] for n in haut)
        regler = max([x['netze'][n]['regler'] for n in haut] or [0])
        eigen = [b for b in x['bilder'] if zahl[b['md5']] == 1]
        geteilt = [b for b in x['bilder'] if zahl[b['md5']] > 1]
        zeilen.append({'k': k, 'g': g, 'mb': round(x['mb'], 2), 'haut': haut, 'ecken_haut': ecken_haut,
                       'md5_haut': ','.join(x['netze'][n]['md5'] for n in haut), 'regler': regler,
                       'gleich': ','.join('%s %s' % (n, x['netze'][n]['md5']) for n in gleich), 'kaufteil': kaufteil,
                       'kleid': kleid, 'ecken_kleid': sum(x['netze'][n]['ecken'] for n in kleid),
                       'eigen_kb': sum(b['kb'] for b in eigen), 'geteilt_kb': sum(b['kb'] for b in geteilt),
                       'bilder': len(x['bilder']), 'frisur': kauf.get('frisur', '–' if not pid else ''), 'bart': kauf.get('bart', ''),
                       'statur': kauf.get('statur', ''), 'kopf': f.get('kopf', ''), 'hemd': f.get('hemd', ''), 'rock': f.get('rock', ''),
                       'netze': {n: {kk: vv for kk, vv in v.items() if kk != 'ziele'} for n, v in x['netze'].items()}})
    json.dump(zeilen, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'liste_a.json'), 'w'), indent=1, ensure_ascii=False)
    print('| Datei | MB | Haut: Netz, Ecken, Formregler, Lage | Augen, Brauen (Lage) | Kaufteile | eigenes Kleid: Netze (Ecken) | Bild nur hier / mehrfach (KB) | Haar, Bart (haare.bin) | Statur | Kopf, Hemd, Rock |')
    print('|---|---|---|---|---|---|---|---|---|---|')
    for z in zeilen:
        print('| %s | %.1f | %s, %d, %d, %s | %s | %s | %s (%d) | %d / %d | %s %s | %s | %s %s %s |' % (
            z['k'], z['mb'], '+'.join(z['haut']) if len(z['haut']) < 3 else 'Kopf + %d Leibstücke' % (len(z['haut']) - 1), z['ecken_haut'],
            z['regler'], z['md5_haut'] if len(z['haut']) < 3 else 'gleich je Geschlecht', z['gleich'], ', '.join(z['kaufteil']) or '–',
            '+'.join(z['kleid']), z['ecken_kleid'], z['eigen_kb'], z['geteilt_kb'], z['frisur'], z['bart'], z['statur'], z['kopf'], z['hemd'], z['rock']))
    print('ANZAHL', len([z for z in zeilen if z['k'].startswith('L_')]), 'Kaufpersonen,', len(held), 'Heldentrachten')

main()
