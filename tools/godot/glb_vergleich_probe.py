#!/usr/bin/env python3
# Cäsar 13.12. (Teil B, Prüfer): Probe für glb_vergleich.py mit kleinen künstlichen glb, ohne Blender. Je Fall die erwartete Antwort
# (NAH oder ANDERS); Ausgabe „FALSCH …“ je Abweichung und „GLBVERGLEICH <n> Fälle, <k> falsch“. Ende 1 bei einem Fehler.
import json, os, struct, subprocess, sys, tempfile

HIER = os.path.dirname(os.path.abspath(__file__))


def glb(lage, ind, farbe, sp_idx, sp_val):
    """Dreieck(e) mit Lage (float), Indizes (ushort), normierter Farbe (ubyte) und Formschlüssel nur als Sparse"""
    teile, sichten, b = [], [], b''

    def sicht(daten):
        nonlocal b
        while len(b) % 4:
            b += b'\0'
        sichten.append({'buffer': 0, 'byteOffset': len(b), 'byteLength': len(daten)})
        b += daten
        return len(sichten) - 1
    s_lage = sicht(struct.pack('<%df' % len(lage), *lage))
    s_ind = sicht(struct.pack('<%dH' % len(ind), *ind))
    s_farbe = sicht(struct.pack('<%dB' % len(farbe), *farbe))
    s_si = sicht(struct.pack('<%dH' % len(sp_idx), *sp_idx))
    s_sv = sicht(struct.pack('<%df' % len(sp_val), *sp_val))
    n = len(lage) // 3
    j = {'asset': {'version': '2.0'}, 'buffers': [{'byteLength': len(b)}], 'bufferViews': sichten,
         'accessors': [{'bufferView': s_lage, 'componentType': 5126, 'count': n, 'type': 'VEC3'},
                       {'bufferView': s_ind, 'componentType': 5123, 'count': len(ind), 'type': 'SCALAR'},
                       {'bufferView': s_farbe, 'componentType': 5121, 'normalized': True, 'count': n, 'type': 'VEC4'},
                       {'componentType': 5126, 'count': n, 'type': 'VEC3',
                        'sparse': {'count': len(sp_idx), 'indices': {'bufferView': s_si, 'componentType': 5123},
                                   'values': {'bufferView': s_sv}}}],
         'meshes': [{'name': 'probe', 'primitives': [{'attributes': {'POSITION': 0, 'COLOR_0': 2}, 'indices': 1,
                                                       'targets': [{'POSITION': 3}]}]}]}
    js = json.dumps(j).encode()
    js += b' ' * (-len(js) % 4)
    b += b'\0' * (-len(b) % 4)
    return (b'glTF' + struct.pack('<II', 2, 12 + 8 + len(js) + 8 + len(b)) + struct.pack('<I', len(js)) + b'JSON' + js
            + struct.pack('<I', len(b)) + b'BIN\0' + b)


LAGE = [0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 1, 0]
IND = [0, 1, 2, 2, 1, 3]
FARBE = [200, 100, 50, 255] * 4
SI, SV = [1, 3], [0.0, 0.1, 0.0, 0.0, 0.2, 0.0]


def mit(i, wert, liste):
    l = list(liste)
    l[i] = wert
    return l


FAELLE = [
    ('Lage um 3e-6', 'NAH', dict(lage=mit(3, 1.000003, LAGE))),
    ('Lage um 1 mm', 'ANDERS', dict(lage=mit(3, 1.001, LAGE))),
    ('zwei Dreiecke vertauscht', 'ANDERS', dict(ind=IND[3:] + IND[:3])),
    ('Umlauf gedreht', 'ANDERS', dict(ind=[1, 2, 0] + IND[3:])),
    ('Farbe um 1 Stufe', 'NAH', dict(farbe=mit(0, 201, FARBE))),
    ('Farbe um 2 Stufen', 'ANDERS', dict(farbe=mit(0, 202, FARBE))),
    ('Formschlüssel-Wert um 0,5', 'ANDERS', dict(sv=mit(1, 0.6, SV))),
    ('Formschlüssel-Wert um 3e-6', 'NAH', dict(sv=mit(1, 0.100003, SV))),
    ('Formschlüssel-Index anders', 'ANDERS', dict(si=[2, 3])),
    ('Lage NaN statt 1', 'ANDERS', dict(lage=mit(3, float('nan'), LAGE))),   # Prüfer 13.12.: NaN war „nah“
]

falsch = 0
with tempfile.TemporaryDirectory() as t:
    a = os.path.join(t, 'a.glb')
    open(a, 'wb').write(glb(LAGE, IND, FARBE, SI, SV))
    for name, soll, d in FAELLE:
        bp = os.path.join(t, 'b.glb')
        open(bp, 'wb').write(glb(d.get('lage', LAGE), d.get('ind', IND), d.get('farbe', FARBE), d.get('si', SI), d.get('sv', SV)))
        r = subprocess.run([sys.executable, '-I', os.path.join(HIER, 'glb_vergleich.py'), a, bp], capture_output=True, text=True)
        ist = (r.stdout.split() or ['?'])[0]
        if ist != soll:
            falsch += 1
            print('FALSCH %s: %s statt %s (%s)' % (name, ist, soll, (r.stdout + r.stderr).strip()[-200:]))
# Chef 13.12., 14:38: JPEG mit kleiner Toleranz (Stufen), PNG bleibt bei 1 Stufe
try:
    from PIL import Image
except ImportError:     # ohne PIL vergleicht glb_vergleich Bilder nur genau; dann keine Bildfälle
    Image = None
BILDER = [] if Image is None else [('JPEG um 4 Stufen', 'JPEG', 4, 'NAH'), ('JPEG um 30 Stufen', 'JPEG', 30, 'ANDERS'), ('PNG um 4 Stufen', 'PNG', 4, 'ANDERS')]
with tempfile.TemporaryDirectory() as t:
    for name, fmt, um, soll in BILDER:
        pfade = []
        for k, w in enumerate((100, 100 + um)):
            pf = os.path.join(t, '%d.%s' % (k, fmt.lower()))
            Image.new('RGB', (16, 16), (w, w, w)).save(pf, fmt, quality=100) if fmt == 'JPEG' else Image.new('RGB', (16, 16), (w, w, w)).save(pf, fmt)
            pfade.append(pf)
        r = subprocess.run([sys.executable, '-I', os.path.join(HIER, 'glb_vergleich.py')] + pfade, capture_output=True, text=True)
        ist = (r.stdout.split() or ['?'])[0]
        FAELLE.append(name)
        if ist != soll:
            falsch += 1
            print('FALSCH %s: %s statt %s (%s)' % (name, ist, soll, (r.stdout + r.stderr).strip()[-200:]))
print('GLBVERGLEICH %d Fälle, %d falsch' % (len(FAELLE), falsch))
sys.exit(1 if falsch else 0)
