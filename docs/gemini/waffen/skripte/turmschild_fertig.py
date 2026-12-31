"""Turmschild für das Spiel fertig machen (K1-041): Geminis zweite Fassung (build_waffen2.py v2, 19 Netze, Vorderseite -Z, 2444 Dreiecke)
-> ein Netz, ein Bild, Vorderseite +Z, Griff und Brett da, wo die Schilde des Spiels sie haben (tools/blender348/kaufschild.py: Ursprung
an der Fessel, senkrechter Griff links der Mitte), damit figur.gd, halt.gd und heldfigur.gd ihn wie jeden anderen Schild führen.
Verdeckte Dreiecke (Rückseite von Buckel, Rippe und Nieten im Brett) und jede zweite Reihe des Bretts fallen weg; Form, Farben und Bild bleiben Geminis.

Aufruf: python turmschild_fertig.py <waffen_turmschild.glb v2> <Ziel.glb>
"""
import json, struct, sys
import numpy as np

# Maße in m im Raum des Schilds (+Z vorn, +Y oben)
BRETT_VOR = 0.009            # Brett so weit vor den Ursprung, dass Faust und Unterarm in der Wölbung Platz haben
TIEFER = 0.0                 # Brett gegen die Faust nach unten
GRIFF = (-0.152, 0.010, -0.0235)  # Mitte des Griffs: Stelle der Faust beim Rundschild (kaufschild.py griff_lage samt figur.gd SCHILD_LAGE)
STEG = 0.007                 # halbe Dicke der zwei Stege vom Griff zum Brett
NIETE_R, NIETE_ECKEN = 0.007, 6


def lies(pfad):
    b = open(pfad, "rb").read()
    n = struct.unpack("<I", b[12:16])[0]
    return json.loads(b[20:20 + n]), b[28 + n:]


def feld(j, d, i):
    a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]
    typ = {5126: "<f4", 5123: "<u2", 5125: "<u4", 5121: "u1"}[a["componentType"]]
    k = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[a["type"]]
    r = np.frombuffer(d, typ, a["count"] * k, v.get("byteOffset", 0) + a.get("byteOffset", 0))
    return r.reshape(-1, k) if k > 1 else r


def main(quelle, ziel):
    j, d = lies(quelle)
    teile = {}
    for k in j["nodes"]:
        if "mesh" not in k: continue
        p = j["meshes"][k["mesh"]]["primitives"][0]; at = p["attributes"]
        P = feld(j, d, at["POSITION"]) + np.array(k.get("translation", [0, 0, 0]))
        dreh = np.array([-1.0, 1.0, -1.0])          # halbe Drehung um Y: Vorderseite nach +Z
        teile[k["name"].replace("Turmschild_", "")] = [P * dreh, feld(j, d, at["NORMAL"]) * dreh, feld(j, d, at["TEXCOORD_0"]).copy(),
                                                       feld(j, d, p["indices"]).reshape(-1, 3).astype(int)]
    schub = np.array([0.0, -TIEFER, BRETT_VOR])
    KP = teile["Koerper"][0]
    brett = KP[KP[:, 1] > 0.0]
    def flaeche(x, vorn):        # Tiefe der Vorder- bzw. Rückseite des Bretts bei x (gewölbt, über die Höhe gleich)
        z = 0.085 * (1.0 - (x / 0.28) ** 2)
        return z + (0.013 if vorn else -0.013)
    assert abs(brett[:, 2].max() - flaeche(0.0, True)) < 0.002, "Brett anders gewölbt als in build_waffen2.py v2"
    V, N, U, I = [], [], [], []
    def dazu(P, n, u, t):
        I.append(np.asarray(t, int) + sum(len(x) for x in V)); V.append(np.asarray(P, float)); N.append(np.asarray(n, float)); U.append(np.asarray(u, float))
    for name, (P, n, u, t) in teile.items():
        if name.startswith("Niete"):                 # flacher Kopf statt voller Kugel von 7 mm
            m = (P.max(0) + P.min(0)) * 0.5
            w = np.arange(NIETE_ECKEN) * 2 * np.pi / NIETE_ECKEN
            Q = np.vstack([[m + [0, 0, NIETE_R]], np.c_[m[0] + NIETE_R * np.cos(w), m[1] + NIETE_R * np.sin(w), np.full(NIETE_ECKEN, m[2] - 0.002)]])
            nn = Q - (m - [0, 0, 0.003]); nn /= np.linalg.norm(nn, axis=1)[:, None]
            uu = u[[np.argmin(((P - q) ** 2).sum(1)) for q in Q]]
            dazu(Q + schub, nn, uu, [[0, 1 + i, 1 + (i + 1) % NIETE_ECKEN] for i in range(NIETE_ECKEN)])
            continue
        if name == "Koerper":                        # das Brett ist nur quer gewölbt: jede zweite der zehn Reihen übereinander genügt
            reihen = np.unique(P[:, 1].round(4)); assert len(reihen) == 11, "Brett hat andere Reihen als build_waffen2.py v2"
            nr = np.array([np.argmin(abs(reihen - y)) for y in P[:, 1]])
            P, n, u = P.copy(), n.copy(), u.copy()
            for i in np.flatnonzero(nr % 2):
                w = np.flatnonzero(nr == nr[i] - 1)
                b = w[np.argmin(10 * abs(P[w, 0] - P[i, 0]) + 10 * abs(P[w, 2] - P[i, 2]) + ((n[w] - n[i]) ** 2).sum(1) + abs(u[w, 0] - u[i, 0]))]
                P[i], n[i], u[i] = P[b], n[b], u[b]
            t = t[[np.linalg.norm(np.cross(P[b] - P[a], P[c] - P[a])) > 1e-7 for a, b, c in t]]
        if name in ("Buckel", "Rippe"):              # was im oder hinter dem Brett liegt, sieht niemand
            tief = P[:, 2] < flaeche(P[:, 0], True) - 0.001
            t = t[~tief[t].all(1)]
        if name == "Griff":
            P = P + np.array(GRIFF)
            u_leder = u.mean(0)
            dazu(P, n, u, t)                          # der Griff bleibt an der Faust, das Brett rückt
            for s in (-1, 1):                         # zwei Stege vom Griff ins Brett
                y = GRIFF[1] + s * 0.080
                z1 = flaeche(GRIFF[0], False) + BRETT_VOR + 0.006
                for nx, ny in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    q = [np.array([GRIFF[0], y, z]) + STEG * np.array([nx + a * ny, ny - a * nx, 0]) for z, a in ((GRIFF[2], -1), (GRIFF[2], 1), (z1, 1), (z1, -1))]
                    f = [[0, 1, 2], [0, 2, 3]]
                    if np.dot(np.cross(q[1] - q[0], q[2] - q[0]), [nx, ny, 0]) < 0: f = [x[::-1] for x in f]
                    dazu(q, [[nx, ny, 0]] * 4, [u_leder] * 4, f)
            continue
        dazu(P + schub, n, u, t)
    V, N, U, I = map(np.concatenate, (V, N, U, I))
    gebraucht, neu = np.unique(I, return_inverse=True)
    V, N, U, I = V[gebraucht], N[gebraucht], U[gebraucht], neu.reshape(-1, 3)
    assert len(V) < 65536
    bild = j["images"][0]; bv = j["bufferViews"][bild["bufferView"]]
    roh = [V.astype("<f4").tobytes(), N.astype("<f4").tobytes(), U.astype("<f4").tobytes(), I.astype("<u2").tobytes(),
           d[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]]
    aus, sichten = b"", []
    for i, r in enumerate(roh):
        aus += b"\0" * (-len(aus) % 4)
        sichten.append({"buffer": 0, "byteOffset": len(aus), "byteLength": len(r), **({"target": 34963 if i == 3 else 34962} if i < 4 else {})})
        aus += r
    aus += b"\0" * (-len(aus) % 4)
    k = lambda i, n, typ, ct=5126, **x: {"bufferView": i, "componentType": ct, "count": n, "type": typ, **x}
    g = {"asset": {"version": "2.0", "generator": "turmschild_fertig.py"}, "scene": 0, "scenes": [{"nodes": [0, 1, 2]}],
         "nodes": [{"name": "Grip_L"}, {"name": "Tip", "translation": [0, round(float(V[:, 1].max()), 4), 0]}, {"name": "Tower_Shield", "mesh": 0}],
         "meshes": [{"name": "Tower_Shield_Mesh", "primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2}, "indices": 3, "material": 0}]}],
         "accessors": [k(0, len(V), "VEC3", min=V.astype("<f4").min(0).tolist(), max=V.astype("<f4").max(0).tolist()), k(1, len(V), "VEC3"), k(2, len(V), "VEC2"), k(3, I.size, "SCALAR", 5123)],
         "materials": j["materials"], "textures": j["textures"], "images": [{**bild, "bufferView": 4}], "samplers": j.get("samplers", []),
         "bufferViews": sichten, "buffers": [{"byteLength": len(aus)}], "extensionsUsed": j.get("extensionsUsed", [])}
    t = json.dumps(g, separators=(",", ":")).encode(); t += b" " * (-len(t) % 4)
    open(ziel, "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(t) + len(aus)) + struct.pack("<I4s", len(t), b"JSON") + t + struct.pack("<I4s", len(aus), b"BIN\0") + aus)
    print("TURMSCHILD %d Dreiecke, %d Ecken, Kasten %s .. %s" % (len(I), len(V), V.min(0).round(3), V.max(0).round(3)))


main(*sys.argv[1:3])
