#!/usr/bin/env python3
# Cäsar 13.12. (Teil B, Sokrates 13.12., 00:35 „A … Die Toleranz gilt aber nur für Zahlen. Eine andere Eckreihenfolge oder eine
# andere Eckenzahl bleibt ein Fehler“): Gegenprobe des Kauf-Caches (kauf_cache.py vergleich) für zwei byte-ungleiche Dateien.
# Grund (Lauf 49027561109): derselbe Bau ist auf demselben Prozessor byte-gleich, auf einem anderen weicht die letzte Stelle ab
# (AMD EPYC 7763 gegen Intel: Gewichte 6e-8, ein Bildpunkt um 1). Gleitzahlen und Farbwerte mit Toleranz, alles andere genau:
# Anzahl, Reihenfolge, Namen, Ganzzahlen (Indizes, Gelenke), Bildgröße. Eine vertauschte Eckreihenfolge verschiebt Lagen weit
# über die Toleranz und bleibt so ein Fehler.
# Aufruf: glb_vergleich.py <a> <b>  ->  eine Zeile „NAH Zahl <größte>, Farbe <größte>“ (Ende 0) oder „ANDERS <Grund>“ (Ende 1)
import array, io, json, os, struct, sys

TOL = float(os.environ.get('KAUF_CACHE_TOL', '1e-5'))            # Gleitzahlen: m, Gewichte, UV, Schlüsselbilder
TOL_FARBE = int(os.environ.get('KAUF_CACHE_TOL_FARBE', '1'))     # Bildpunkte und normierte Ganzzahlen: Stufen
# Chef 13.12., 14:38 „Ja zu Nummer 1“ (Sokrates 14:40: „Die Tierbilder bekommen beim Vergleich eine kleine Toleranz“): JPEG vergrößert
# eine Stufe aus numpy (Potenzen auf AVX-512 anders als auf AVX2) auf 2 bis 5 (Gegenprobe 49101476721, EPYC 7763 gegen Xeon 6975P-C)
TOL_JPEG = int(os.environ.get('KAUF_CACHE_TOL_JPEG', '6'))       # Bildpunkte in JPEG-Bildern: Stufen
TYP = {5120: 'b', 5121: 'B', 5122: 'h', 5123: 'H', 5125: 'I', 5126: 'f'}
GROESSE = {'b': 1, 'B': 1, 'h': 2, 'H': 2, 'I': 4, 'f': 4}
ANZ = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT2': 4, 'MAT3': 9, 'MAT4': 16}


class Anders(Exception):
    pass


M = {'Zahl': 0.0, 'Farbe': 0}   # größte Abweichung je Art


def merke(art, d):
    M[art] = max(M[art], d)


def zahlen(a, b, wo, tol=TOL):
    """JSON-Bäume: Aufbau genau, Zahlen mit Toleranz; gibt die größte Abweichung."""
    if isinstance(a, bool) or isinstance(b, bool) or isinstance(a, str) or a is None:
        if a != b:
            raise Anders('%s: %r statt %r' % (wo, b, a))
        return 0.0
    if isinstance(a, (int, float)) and isinstance(b, (int, float)):
        d = abs(a - b)
        if d > tol or (d != d and a == a):   # Prüfer 13.12.: NaN nie „nah“ (NaN gegen NaN gilt als gleich)
            raise Anders('%s: %r statt %r' % (wo, b, a))
        merke('Zahl', d)
        return d
    if isinstance(a, dict) and isinstance(b, dict):
        if sorted(a) != sorted(b):
            raise Anders('%s: Schlüssel %s' % (wo, sorted(set(a) ^ set(b))))
        return max([zahlen(a[k], b[k], wo + '.' + k, tol) for k in a] or [0.0])
    if isinstance(a, list) and isinstance(b, list):
        if len(a) != len(b):
            raise Anders('%s: %d statt %d Einträge' % (wo, len(b), len(a)))
        return max([zahlen(x, y, '%s[%d]' % (wo, i), tol) for i, (x, y) in enumerate(zip(a, b))] or [0.0])
    raise Anders('%s: Art %s statt %s' % (wo, type(b).__name__, type(a).__name__))


def bild(x, y, wo):
    if x == y:
        return 0.0
    try:
        from PIL import Image, ImageChops
    except ImportError:
        raise Anders('%s: Bild ungleich (ohne PIL nicht genauer prüfbar)' % wo)
    p, q = Image.open(io.BytesIO(x)), Image.open(io.BytesIO(y))
    if p.size != q.size or p.mode != q.mode:
        raise Anders('%s: Bild %s %s statt %s %s' % (wo, q.size, q.mode, p.size, p.mode))
    d = max(e[1] for e in ImageChops.difference(p.convert('RGBA'), q.convert('RGBA')).getextrema())
    if d > (TOL_JPEG if p.format == 'JPEG' and q.format == 'JPEG' else TOL_FARBE):
        raise Anders('%s: Bildpunkt um %d' % (wo, d))
    merke('Farbe', d)
    return float(d)


def glb(x):
    if x[:4] != b'glTF':
        return None
    n = struct.unpack('<I', x[12:16])[0]
    j = json.loads(x[20:20 + n])
    o = 20 + n
    return j, (x[o + 8:o + 8 + struct.unpack('<I', x[o:o + 4])[0]] if o < len(x) else b'')


def sicht(j, b, i):
    v = j['bufferViews'][i]
    o = v.get('byteOffset', 0)
    return b[o:o + v['byteLength']]


def lies(j, b, sicht_nr, versatz, t, anz, k, schritt=None):
    """anz Elemente zu k Werten vom Typ t ab versatz in der Pufferansicht; schritt = byteStride (sonst dicht)"""
    roh = sicht(j, b, sicht_nr)
    g = GROESSE[t] * k
    schritt = schritt or g
    if schritt == g:
        return array.array(t, roh[versatz:versatz + anz * g])
    out = array.array(t)
    for e in range(anz):
        out.frombytes(roh[versatz + e * schritt:versatz + e * schritt + g])
    return out


def werte(j, b, a):
    """alle Werte eines Zugriffs als array, mit Sparse-Ersetzungen (die Indizes prüft sparse_idx genau)"""
    t, k = TYP[a['componentType']], ANZ[a['type']]
    if 'bufferView' in a:
        v = j['bufferViews'][a['bufferView']]
        x = lies(j, b, a['bufferView'], a.get('byteOffset', 0), t, a['count'], k, v.get('byteStride'))
    else:
        x = array.array(t, bytes(GROESSE[t] * k * a['count']))
    sp = a.get('sparse')
    if sp:
        it = TYP[sp['indices']['componentType']]
        idx = lies(j, b, sp['indices']['bufferView'], sp['indices'].get('byteOffset', 0), it, sp['count'], 1)
        val = lies(j, b, sp['values']['bufferView'], sp['values'].get('byteOffset', 0), t, sp['count'], k)
        for n, e in enumerate(idx):
            x[e * k:(e + 1) * k] = val[n * k:(n + 1) * k]
    return x


def sparse_idx(j, b, a):
    sp = a.get('sparse')
    if not sp:
        return None
    return list(lies(j, b, sp['indices']['bufferView'], sp['indices'].get('byteOffset', 0), TYP[sp['indices']['componentType']],
                     sp['count'], 1))


def glb_vergleich(ga, gb):
    (ja, ba), (jb, bb) = ga, gb
    # Lage im Puffer darf sich verschieben (ein Bild wird 4 Byte kürzer); Aufbau sonst genau, Zahlen (min/max) mit Toleranz
    ohne = lambda j: {k: v for k, v in j.items() if k not in ('bufferViews', 'buffers')}
    zahlen(ohne(ja), ohne(jb), 'gltf')
    for i, (a, c) in enumerate(zip(ja.get('accessors', []), jb.get('accessors', []))):
        t = TYP[a['componentType']]
        x, y = werte(ja, ba, a), werte(jb, bb, c)   # Prüfer 13.12.: auch Sparse (Formschlüssel) und byteStride
        if sparse_idx(ja, ba, a) != sparse_idx(jb, bb, c):
            raise Anders('Zugriff %d: andere Sparse-Indizes' % i)
        if x == y:
            continue
        tol = TOL if t == 'f' else (TOL_FARBE if a.get('normalized') else 0)
        if any((p != p) != (q != q) for p, q in zip(x, y)):   # Prüfer 13.12.: NaN nur gegen NaN
            raise Anders('Zugriff %d (%s %s, %d Werte): NaN' % (i, a['type'], t, a['count']))
        d = max((abs(p - q) for p, q in zip(x, y) if p == p and q == q), default=0.0)
        if d > tol:
            raise Anders('Zugriff %d (%s %s, %d Werte): um %g' % (i, a['type'], t, a['count'], d))
        merke('Zahl' if t == 'f' else 'Farbe', d)
    for i, im in enumerate(ja.get('images', [])):
        if 'bufferView' in im:
            bild(sicht(ja, ba, im['bufferView']), sicht(jb, bb, jb['images'][i]['bufferView']), 'Bild %s' % im.get('name', i))


def vergleiche(pa, pb):
    x, y = open(pa, 'rb').read(), open(pb, 'rb').read()
    if x == y:
        return
    ga, gb = glb(x), glb(y)
    if ga or gb:
        if not (ga and gb):
            raise Anders('nur eine Datei ist glb')
        return glb_vergleich(ga, gb)
    if x[:8] == b'\x89PNG\r\n\x1a\n' or x[:3] == b'\xff\xd8\xff':
        return bild(x, y, 'Bild')
    try:
        a, b = json.loads(x), json.loads(y)
    except ValueError:
        raise Anders('Bytes ungleich (weder glb noch Bild noch JSON)')
    zahlen(a, b, 'json')


if __name__ == '__main__':
    try:
        vergleiche(sys.argv[1], sys.argv[2])
        print('NAH Zahl %.3g, Farbe %d' % (M['Zahl'], M['Farbe']))
    except Anders as e:
        print('ANDERS', e)
        sys.exit(1)
