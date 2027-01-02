#!/usr/bin/env python3
"""K1-144 (Chef 02.01., 12:28: „dass Gemini da doch einige gemacht hatte. Gewichtsverlagerung … soll einfach nur ergänzen, was da ist“):
Geminis ruhige Stände auf den Stand des Spiels gesetzt -> godot/figuren/ruhe-bewegungen.bin (glTF, nur Gerüst und Bewegungen, kein Netz).

Quellen (Werkstatt, nicht im Repo; Gerüst der UAL, 65 Knochen):
  <ruhe_anims>/bornim_ruhe_anims_v1.glb     Stand_Neutral_Gewicht (nur dort)
  <ruhe_anims>/bornim_alltag_anims_v8.glb   Stand_Haende_Ruecken, Geste_Winken
  <ual>/UAL1_Standard.glb                   Idle_Loop, erstes Bild = „Stehen“ im Spiel (CC0, auf 0,0 Grad gleich mit der Pro)
Geminis Füße stehen hüftbreit, das Spiel steht weiter; beim Überblenden rutschten sie. Darum bleiben die Füße genau auf denen von Stehen,
die Beine werden dazu gerechnet (zwei Gelenke, Knie in ihrer Ebene). Atem kommt im Spiel als eigene Schicht (Gebiet.atem_an), der
der Stände bleibt weg.
  Stehen_Gewicht  Stehen, dazu Becken, Rücken und Kopf aus Stand_Neutral_Gewicht; die Hände gehen mit der Hüfte mit (Waffe)
  Stehen_Ruecken  Oberkörper aus Stand_Haende_Ruecken, dazu dieselbe Gewichtsverlagerung
  Ruhe_Winken     Oberkörper aus Geste_Winken
Aufruf: python3 docs/gemini/ruhe/ruhe_bewegungen.py <ruhe_anims> <UAL1_Standard.glb>
"""
import json, os, struct, sys
import numpy as np

DAUER_S = 8.0          # ein Mal links, ein Mal rechts (Geminis 4 s wirkten im Spiel wie Schunkeln)
JE_S = 15              # Schlüssel je Sekunde
# Vielfache von Geminis Ausschlag (Becken 2,2 cm zur Seite und 2,5 Grad gekippt): Weg, Kippen von Becken und Rücken, Kopf
STAERKE = (3.3, 2.0, 1.6)   # aus der Spielkamera zu erkennen; der Kopf dreht sonst zu weit
STAERKE_RUECKEN = (1.0, 1.0, 1.0)
ARM_FREI = 0.04         # m, so viel weiter außen bleibt die Hand, wenn der Körper ganz zur anderen Seite geht (ihr Bein bleibt stehen)
MITTE_S = 31 / 30      # Geminis Bild 32: das Gewicht in der Mitte, dort beginnt und endet die Bewegung
RUMPF = ['pelvis', 'spine_01', 'spine_02', 'spine_03', 'neck_01', 'Head']
ZIEL = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'godot', 'figuren', 'ruhe-bewegungen.bin')


def mal(a, b):
    ax, ay, az, aw = a; bx, by, bz, bw = b
    return np.array([aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx,
                     aw * bz + ax * by - ay * bx + az * bw, aw * bw - ax * bx - ay * by - az * bz])


def um(q): return np.array([-q[0], -q[1], -q[2], q[3]])
def norm(v): return v / np.linalg.norm(v)
def dreh(q, v): return mal(mal(q, np.append(v, 0.0)), um(q))[:3]


def hoch(q, k):
    """Drehung q um das k-Fache ihres Winkels"""
    q = norm(q if q[3] >= 0 else -q)
    s = np.linalg.norm(q[:3])
    if s < 1e-9: return np.array([0, 0, 0, 1.0])
    w = np.arctan2(s, q[3]) * k
    return np.append(q[:3] / s * np.sin(w), np.cos(w))


def aus_matrix(m):
    w = np.sqrt(max(0, 1 + m[0, 0] + m[1, 1] + m[2, 2])) / 2
    x = np.copysign(np.sqrt(max(0, 1 + m[0, 0] - m[1, 1] - m[2, 2])) / 2, m[2, 1] - m[1, 2])
    y = np.copysign(np.sqrt(max(0, 1 - m[0, 0] + m[1, 1] - m[2, 2])) / 2, m[0, 2] - m[2, 0])
    z = np.copysign(np.sqrt(max(0, 1 - m[0, 0] - m[1, 1] + m[2, 2])) / 2, m[1, 0] - m[0, 1])
    return norm(np.array([x, y, z, w]))


class Glb:
    def __init__(self, p):
        d = open(p, 'rb').read(); n = struct.unpack('<I', d[12:16])[0]
        self.j = json.loads(d[20:20 + n]); self.b = d[28 + n:]; self.n = self.j['nodes']
        self.id = {x.get('name'): i for i, x in enumerate(self.n)}
        self.vater = {c: i for i, x in enumerate(self.n) for c in x.get('children', [])}

    def zahlen(self, i):
        a = self.j['accessors'][i]; v = self.j['bufferViews'][a['bufferView']]; k = {'SCALAR': 1, 'VEC3': 3, 'VEC4': 4}[a['type']]
        return np.frombuffer(self.b, '<f4', a['count'] * k, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(a['count'], k).astype(float)

    def clip(self, name):
        a = next(x for x in self.j['animations'] if x['name'] == name); aus = {}
        for c in a['channels']:
            s = a['samplers'][c['sampler']]
            if c['target']['path'] != 'scale':
                aus[self.n[c['target']['node']]['name'], c['target']['path']] = (self.zahlen(s['input'])[:, 0], self.zahlen(s['output']))
        return aus


def wert(c, n, art, t):
    ts, v = c[n, art]
    i = int(np.clip(np.searchsorted(ts, t) - 1, 0, len(ts) - 2)) if len(ts) > 1 else 0
    if len(ts) == 1 or t <= ts[0]: return v[0]
    k = float(np.clip((t - ts[i]) / (ts[i + 1] - ts[i]), 0, 1)); b = v[i + 1]
    if art == 'rotation':
        if np.dot(v[i], b) < 0: b = -b
        return norm(v[i] * (1 - k) + b * k)
    return v[i] * (1 - k) + b * k


anims, ual = sys.argv[1], sys.argv[2]
U, V1, V8 = Glb(ual), Glb(os.path.join(anims, 'bornim_ruhe_anims_v1.glb')), Glb(os.path.join(anims, 'bornim_alltag_anims_v8.glb'))
GELENKE = [U.n[i]['name'] for i in U.j['skins'][0]['joints'] if U.n[i]['name'] != 'root']
versatz = {n: np.array(U.n[U.id[n]].get('translation', [0, 0, 0]), float) for n in GELENKE}
for g in (V1, V8):
    for n in GELENKE: assert np.allclose(g.n[g.id[n]].get('translation', [0, 0, 0]), versatz[n], atol=1e-4), 'anderes Geruest: ' + n
steh_c, gew_c, rue_c, win_c = U.clip('Idle_Loop'), V1.clip('Stand_Neutral_Gewicht'), V8.clip('Stand_Haende_Ruecken'), V8.clip('Geste_Winken')
STEH = {n: wert(steh_c, n, 'rotation', 0.0) for n in GELENKE}
STEH_P = wert(steh_c, 'pelvis', 'translation', 0.0)


def bein(pose, p, s):
    """Gelenke von Hüfte bis Fuß in der Lage von root: [Ort, Drehung] je Knochen"""
    aus, ort, q = [], p, pose['pelvis']
    for n in ('thigh_' + s, 'calf_' + s, 'foot_' + s):
        ort = ort + dreh(q, versatz[n]); q = mal(q, pose[n]); aus.append((ort, q))
    return aus


def rahmen(a, pol):
    x = norm(a); z = norm(np.cross(x, pol)); return np.column_stack([x, np.cross(z, x), z])


def fuesse_fest(pose, p):
    # „Stehen“ hat im Spiel keine Spur für spine_01 (Ruhelage, beim Laden verworfen; je Person steht er anders): hier bewegt er sich auch
    # nicht, seine Drehung macht spine_02 mit. Sonst sprang der Kopf beim Wechsel um 3 cm
    pose['spine_02'] = mal(mal(um(STEH['spine_01']), pose['spine_01']), pose['spine_02']); pose['spine_01'] = STEH['spine_01']
    for s in 'lr':
        (h0, t0), (k0, c0), (f0, fq) = bein(STEH, STEH_P, s)
        huefte = p + dreh(pose['pelvis'], versatz['thigh_' + s])
        a, b = np.linalg.norm(k0 - h0), np.linalg.norm(f0 - k0)
        achse = f0 - huefte; d = np.linalg.norm(achse); achse /= d
        assert d < a + b, 'Bein zu kurz'
        pol0 = k0 - h0; alt = norm(f0 - h0); pol = norm(pol0 - alt * pol0.dot(alt)); pol = norm(pol - achse * pol.dot(achse))
        x = (a * a - b * b + d * d) / (2 * d); knie = huefte + achse * x + pol * np.sqrt(max(0, a * a - x * x))
        tq = mal(aus_matrix(rahmen(knie - huefte, pol) @ rahmen(k0 - h0, pol).T), t0)
        cq = mal(aus_matrix(rahmen(f0 - knie, pol) @ rahmen(f0 - k0, pol).T), c0)
        pose['thigh_' + s] = mal(um(pose['pelvis']), tq); pose['calf_' + s] = mal(um(tq), cq); pose['foot_' + s] = mal(um(cq), fq)
        assert np.linalg.norm(bein(pose, p, s)[2][0] - f0) < 1e-4
    return pose


def gewicht(pose, p, t, k):
    """Becken, Rücken und Kopf um Geminis Gewichtsverlagerung weiter (k: STAERKE), t von 0 bis DAUER_S"""
    tg = (MITTE_S + t / DAUER_S * 119 / 30)
    if tg > 120 / 30: tg -= 119 / 30
    tg = max(tg, 1 / 30)
    for n in RUMPF: pose[n] = mal(pose[n], hoch(mal(um(wert(gew_c, n, 'rotation', MITTE_S)), wert(gew_c, n, 'rotation', tg)), k[2 if n in ('neck_01', 'Head') else 1]))
    return p + (wert(gew_c, 'pelvis', 'translation', tg) - wert(gew_c, 'pelvis', 'translation', MITTE_S)) * k[0]


def oben(c, t):
    pose = dict(STEH)
    for n in GELENKE:
        if not n.startswith(('thigh', 'calf', 'foot', 'ball')) and (n, 'rotation') in c: pose[n] = wert(c, n, 'rotation', t)
    return pose


def lage(pose, p, n):
    """Ort und Drehung des Knochens n in der Lage von root"""
    if n == 'pelvis': return p, pose[n]
    ort, q = lage(pose, p, U.n[U.vater[U.id[n]]]['name'])
    return ort + dreh(q, versatz[n]), mal(q, pose[n])


def haende_mit(pose, p):
    """Jede Hand bleibt so weit neben ihrer Hüfte wie in Stehen: der Arm schwenkt im Schultergelenk mit. Sonst zog der
    Rumpf die Waffenhand über das stehende Bein, und die Waffe stak beim Ausschlag bis 7 cm im Oberschenkel"""
    for s in 'lr':
        arm, hand, huefte = 'upperarm_' + s, 'hand_' + s, 'thigh_' + s
        ziel = lage(pose, p, huefte)[0] + lage(STEH, STEH_P, hand)[0] - lage(STEH, STEH_P, huefte)[0]
        aussen = norm(lage(STEH, STEH_P, huefte)[0] - lage(STEH, STEH_P, 'thigh_' + ('r' if s == 'l' else 'l'))[0])
        ziel = ziel + aussen * ARM_FREI * (max(0.0, -(p - STEH_P).dot(aussen)) / WEG_MAX) ** 2
        schulter, q = lage(pose, p, arm)
        a, b = norm(lage(pose, p, hand)[0] - schulter), norm(ziel - schulter)
        pose[arm] = mal(mal(pose[arm], um(q)), mal(norm(np.append(np.cross(a, b), 1 + a.dot(b))), q))
    return pose


WEG_MAX = max(np.linalg.norm(gewicht(dict(STEH), STEH_P, t, STAERKE) - STEH_P) for t in np.linspace(0, DAUER_S, 121))


def stehen_gewicht(t):
    pose = dict(STEH); p = gewicht(pose, STEH_P, t, STAERKE); return haende_mit(fuesse_fest(pose, p), p), p
def stehen_ruecken(t):
    pose = oben(rue_c, 1 / 30); p = gewicht(pose, STEH_P, t, STAERKE_RUECKEN); return fuesse_fest(pose, p), p
def ruhe_winken(t): return fuesse_fest(oben(win_c, t), STEH_P), STEH_P


knoten = [{'name': 'root', 'rotation': U.n[U.id['root']].get('rotation', [0, 0, 0, 1]), 'children': []}]
nr = {'root': 0}
for n in GELENKE:
    nr[n] = len(knoten); x = U.n[U.id[n]]
    knoten.append({'name': n, 'translation': x.get('translation', [0, 0, 0]), 'rotation': x.get('rotation', [0, 0, 0, 1])})
    knoten[nr[U.n[U.vater[U.id[n]]]['name']]].setdefault('children', []).append(nr[n])
blob, sichten, zugriffe, anim = b'', [], [], []


def lege(a, art):
    global blob
    a = np.asarray(a, '<f4'); x = {'bufferView': len(sichten), 'componentType': 5126, 'count': len(a), 'type': art}
    if art == 'SCALAR': x['min'], x['max'] = [float(a.min())], [float(a.max())]
    sichten.append({'buffer': 0, 'byteOffset': len(blob), 'byteLength': a.nbytes}); blob += a.tobytes(); zugriffe.append(x)
    return len(zugriffe) - 1


for name, f, dauer, je in (('Stehen_Gewicht', stehen_gewicht, DAUER_S, JE_S), ('Stehen_Ruecken', stehen_ruecken, DAUER_S, JE_S), ('Ruhe_Winken', ruhe_winken, 2.8, 30)):
    zeiten = np.linspace(0, dauer, int(round(dauer * je)) + 1); posen = [f(t) for t in zeiten]
    zt, eins = lege(zeiten, 'SCALAR'), lege([0.0], 'SCALAR'); proben, kanaele = [], []
    def spur(n, pfad, v, art):
        fest = np.abs(np.asarray(v) - v[0]).max() < 1e-5
        proben.append({'input': eins if fest else zt, 'output': lege(v[:1] if fest else v, art), 'interpolation': 'LINEAR'})
        kanaele.append({'sampler': len(proben) - 1, 'target': {'node': nr[n], 'path': pfad}})
    spur('pelvis', 'translation', [p for _, p in posen], 'VEC3')
    for n in GELENKE:
        q = [norm(po[n]) for po, _ in posen]
        for i in range(1, len(q)):
            if q[i].dot(q[i - 1]) < 0: q[i] = -q[i]
        spur(n, 'rotation', q, 'VEC4')
    anim.append({'name': name, 'samplers': proben, 'channels': kanaele})
j = json.dumps({'asset': {'version': '2.0', 'generator': 'docs/gemini/ruhe/ruhe_bewegungen.py'}, 'scene': 0, 'scenes': [{'nodes': [0]}], 'nodes': knoten, 'animations': anim,
                'accessors': zugriffe, 'bufferViews': sichten, 'buffers': [{'byteLength': len(blob)}]}, separators=(',', ':')).encode()
j += b' ' * (-len(j) % 4)
with open(ZIEL, 'wb') as d:
    d.write(struct.pack('<4sII', b'glTF', 2, 28 + len(j) + len(blob)) + struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(blob), b'BIN\0') + blob)
print('RUHE BEWEGUNGEN', os.path.getsize(ZIEL), 'Bytes', [a['name'] for a in anim])
