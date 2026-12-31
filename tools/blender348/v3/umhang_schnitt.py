# Schnitte des Rücken-Umhangs (K1-031, Chef 31.12.: „Ja, bau die vier Umhänge jetzt ein“; am 19./20.12. abgenommen: Reise, Söldner, Dieb,
# Asche; docs/gemini/umhang/LIESMICH.md). Schneidet jeden Schnitt aus dem angenommenen Netz des heutigen Umhangs
# (figuren/umhang_<Tracht>.bin, umhang_552.py) nach figuren/umhang_<schnitt>_<Tracht>.bin: Länge, Breite, Saum und Falten nach
# daten/umhang.json „schnitte“. Knochenketten, Kragen, Spangen und die Oberkante bleiben Zahl für Zahl; das neue Tuch liegt auf der
# Fläche des angenommenen, hat also dieselbe Luft zu Körper und Kleidung und schwingt wie dieses. Ohne Blender, ohne Kaufmodelle.
# Neu ausführen, wenn umhang_552.sh gelaufen ist oder sich „schnitte“ ändert:
#   python tools/blender348/v3/umhang_schnitt.py            schreibt alle Schnitte aller Trachten
#   python tools/blender348/v3/umhang_schnitt.py pruefen    Ende 1, wenn eine Datei nicht zu Netz und Zahlen passt
import json
import os
import struct
import sys

import numpy as np

W = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "godot")
# Gitter und Formeln des Tuchs aus umhang_552.py (NX, NZ, UV_OBEN, FALTEN, FALTE_OBEN, FALTE_TIEF, PLEAT_AMP, z_hem)
NX, NZ, UV_OBEN = 40, 32, 0.885
FALTEN, FALTE_OBEN, FALTE_TIEF, FALTE_AMP, SAUM = 5.0, 0.35, 1.6, 0.020, 0.032
UNTEN = 4   # so viele Zeilen über dem Saum geben die Richtung, in der ein längeres Tuch weiterläuft
ART = {5126: "<f4", 5123: "<u2", 5125: "<u4", 5121: "u1"}
BREIT = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def lies(pfad):
    b = open(pfad, "rb").read()
    n = struct.unpack("<I", b[12:16])[0]
    return json.loads(b[20:20 + n]), bytearray(b[20 + n + 8:])


def feld(j, roh, i):
    a = j["accessors"][i]
    v = j["bufferViews"][a["bufferView"]]
    k = BREIT[a["type"]]
    return np.frombuffer(roh, ART[a["componentType"]], a["count"] * k, v.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, k)


def setze(j, roh, i, werte):
    a = j["accessors"][i]
    o = j["bufferViews"][a["bufferView"]].get("byteOffset", 0) + a.get("byteOffset", 0)
    d = np.ascontiguousarray(werte, dtype=ART[a["componentType"]]).tobytes()
    roh[o:o + len(d)] = d
    if "min" in a:
        a["min"], a["max"] = [float(x) for x in werte.min(0)], [float(x) for x in werte.max(0)]


def fransen(f, sx, tz):
    """zerrissener Saum (m am Menschen, nach oben)"""
    if not f:
        return np.zeros_like(sx)
    h = np.zeros_like(sx)
    for hoch, freq, phase, betrag in f["wellen"]:
        w = np.sin(sx * freq + phase)
        h += hoch * (np.abs(w) if betrag else w)
    return h * np.clip((tz - f["ab"]) / (1.0 - f["ab"]), 0.0, 1.0) ** f["hoch"]


def schneide(j, roh, s, ma):
    m = next(m for m in j["meshes"] if "Ruecken" in m["name"])["primitives"][0]
    at = m["attributes"]
    P, U = feld(j, roh, at["POSITION"]).astype(float), feld(j, roh, at["TEXCOORD_0"]).astype(float)
    J, G = feld(j, roh, at["JOINTS_0"]).astype(int), feld(j, roh, at["WEIGHTS_0"]).astype(float)
    ix = np.rint(U[:, 0] * NX).astype(int)
    iz = np.rint((1.0 - (1.0 - U[:, 1]) / UV_OBEN) * NZ).astype(int)
    # je Gitterpunkt zwei Ecken: Innenseite am Rücken und Außenseite (weiter hinten, kleineres z)
    aussen = np.zeros(len(P), int)
    paar = {}
    for i in range(len(P)):
        paar.setdefault((ix[i], iz[i]), []).append(i)
    assert len(paar) == (NX + 1) * (NZ + 1) and all(len(p) == 2 for p in paar.values()), "Gitter des Tuchs nicht erkannt"
    for a, b in paar.values():
        aussen[a if P[a, 2] < P[b, 2] else b] = 1
    knochen = J.max() + 1
    gew = np.zeros((len(P), knochen))
    for k in range(4):
        np.add.at(gew, (np.arange(len(P)), J[:, k]), G[:, k])
    netz = np.zeros((2, NZ + 1, NX + 1, 3 + knochen))
    netz[aussen, iz, ix] = np.hstack([P, gew])

    ts, ws = ma["torso_s"], ma["w_s"]
    lang = ma["z_top"] - ma["z_bottom"]
    klemme = (ma["z_top"] - ma["z_clamp"]) / lang
    tz, sx = iz / NZ, ix / NX * 2.0 - 1.0
    # Tiefe auf dem alten Tuch (1 = alter Saum): Länge des Schnitts, dazu der Unterschied im Bogen des Saums und die Fransen
    t = tz * s["lang"]
    t = t + ((s["saum"] * tz ** 2 - SAUM * t ** 2) * (1.0 - sx ** 2) - fransen(s.get("fransen"), sx, tz)) * ts / lang
    # Breite: oben unverändert, unter der Klemme nach und nach bis „breit“ am Saum
    x = sx * (1.0 + (s["breit"] - 1.0) * np.clip((t - klemme) / (s["lang"] - klemme), 0.0, 1.0))

    def probe(tt):
        q = np.clip(tt * NZ, 0.0, NZ)
        r = (x + 1.0) * 0.5 * NX
        i0, k0 = np.minimum(q.astype(int), NZ - 1), np.minimum(r.astype(int), NX - 1)
        f, g = (q - i0)[:, None], (r - k0)[:, None]
        return ((netz[aussen, i0, k0] * (1 - g) + netz[aussen, i0, k0 + 1] * g) * (1 - f)
                + (netz[aussen, i0 + 1, k0] * (1 - g) + netz[aussen, i0 + 1, k0 + 1] * g) * f)

    neu = probe(t)
    drunter = np.maximum(0.0, t - 1.0)[:, None]
    neu[:, :3] += (probe(np.ones_like(t))[:, :3] - probe(np.full_like(t, 1.0 - UNTEN / NZ))[:, :3]) * drunter * NZ / UNTEN
    # Falten flacher oder tiefer: dieselbe Formel wie im heutigen Tuch, nur der Unterschied kommt dazu (nach hinten: kleineres z)
    ein = FALTE_OBEN + (1.0 - FALTE_OBEN) * np.minimum(1.0, t / 0.55) ** 1.2
    falte = (0.5 - 0.5 * np.cos(x * np.pi * FALTEN)) * FALTE_TIEF * FALTE_AMP * np.clip(ws, 0.75, 1.20) * ein
    # flachere Falten heben die Täler an, statt die Rücken zu senken: das Tuch liegt nie näher am Körper als das angenommene
    tief = FALTE_TIEF * FALTE_AMP * np.clip(ws, 0.75, 1.20) * ein
    neu[:, 2] -= ((s["falten"] - 1.0) * falte + max(0.0, 1.0 - s["falten"]) * tief) * np.clip(t / klemme - 1.0, 0.0, 1.0)

    # höchstens vier Knochen je Ecke
    g = neu[:, 3:]
    nr = np.argsort(-g, axis=1, kind="stable")[:, :4]
    w = np.take_along_axis(g, nr, 1)
    nr[w <= 0.0] = 0
    w = np.maximum(w, 0.0)
    w /= w.sum(1, keepdims=True)
    # Normalen: über die Dreiecke gemittelt, nach dem Winkel an der Ecke (wie Blender)
    p, d = neu[:, :3], feld(j, roh, m["indices"]).astype(int).reshape(-1, 3)
    n = np.zeros_like(p)
    for k in range(3):
        a, b, c = p[d[:, k]], p[d[:, (k + 1) % 3]], p[d[:, (k + 2) % 3]]
        e, f = b - a, c - a
        fl = np.cross(e, f)
        fl /= np.maximum(np.linalg.norm(fl, axis=1, keepdims=True), 1e-12)
        co = (e * f).sum(1) / np.maximum(np.linalg.norm(e, axis=1) * np.linalg.norm(f, axis=1), 1e-12)
        np.add.at(n, d[:, k], fl * np.arccos(np.clip(co, -1.0, 1.0))[:, None])
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
    setze(j, roh, at["POSITION"], p.astype("<f4"))
    setze(j, roh, at["NORMAL"], n)
    setze(j, roh, at["JOINTS_0"], nr)
    setze(j, roh, at["WEIGHTS_0"], w)


def glb(j, roh):
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * (-len(js) % 4)
    return (struct.pack("<4sII", b"glTF", 2, 28 + len(js) + len(roh)) + struct.pack("<I4s", len(js), b"JSON") + js
            + struct.pack("<I4s", len(roh), b"BIN\0") + bytes(roh))


def main():
    d = json.load(open(os.path.join(W, "daten", "umhang.json"), encoding="utf-8"))
    pruefen, anders, n = "pruefen" in sys.argv, 0, 0
    for name, s in d["schnitte"].items():
        for tracht, ma in d["masse"].items():
            j, roh = lies(os.path.join(W, "figuren", "umhang_%s.bin" % tracht))
            schneide(j, roh, s, ma)
            b, ziel = glb(j, roh), os.path.join(W, "figuren", "umhang_%s_%s.bin" % (name, tracht))
            if pruefen:
                j1, r1 = lies(ziel) if os.path.exists(ziel) else ({}, b"")
                # Rechenrauschen zwischen Rechnern zählt nicht: verglichen wird auf ein Zehntausendstel
                if len(roh) != len(r1) or not all(np.allclose(feld(j, roh, i), feld(j1, r1, i), atol=1e-4) for i in range(len(j["accessors"])) if j["accessors"][i]["componentType"] == 5126):
                    anders += 1
                    print("FEHLER %s %s passt nicht zu Netz und Zahlen" % (name, tracht))
            else:
                open(ziel, "wb").write(b)
            n += 1
    print("UMHANGSCHNITT %d Netze %s, %d Fehler" % (n, "geprüft" if pruefen else "geschrieben", anders))
    return 1 if anders else 0


if __name__ == "__main__":
    sys.exit(main())
