"""K1-033: Gürteltasche und Trinkflasche des Helden (Eigenbau) aus docs/gemini/umhang/modelle/ausruestung_reise.glb nach guertel.bin.

Nimmt nur die Teile Gear_* am Becken (keine Riemen, keine Fibel, kein Umhang), ohne Skelett und ohne Kaufnetze. Form und Farben
sind die von Gemini gebauten und vom Chef gesehenen (docs/gemini/umhang/LIESMICH.md, skripte/build_cape_gear.py, godot/gear_showcase.gd).
Zwei Knoten „Tasche“ (rechts, -X) und „Flasche“ (links, +X); beide stehen dort, wo das Becken des Menschen in Ruhe liegt, ihre Ecken
zählen vom Becken aus: guertel.gd liest Ort und Größe daraus. Farben als Eckfarben (sRGB, toon.gdshader eckfarbe).
Aufruf im Hauptordner des Repos: python godot/figuren/guertel/bauen.py"""
import json
import pathlib
import struct

import numpy as np

HIER = pathlib.Path(__file__).resolve().parent
QUELLE = HIER.parents[2] / "docs/gemini/umhang/modelle/ausruestung_reise.glb"
LEDER, SCHLAUCH, BRONZE, KORKEN = (0.24, 0.14, 0.08), (0.32, 0.20, 0.11), (0.68, 0.52, 0.26), (0.56, 0.42, 0.25)   # gear_showcase.gd
TEILE = {
    "Tasche": {"Gear_Guerteltasche": LEDER, "Gear_Taschenklappe": LEDER, "Gear_Taschenknopf": BRONZE, "Gear_Schlaufe_R": LEDER},
    "Flasche": {"Gear_Trinkschlauch": SCHLAUCH, "Gear_Flaschenhals": BRONZE, "Gear_Korken": KORKEN, "Gear_Schlaufe_L": LEDER},
}
# Maße für guertel.gd (stehen als „extras“ an jedem Knoten)
GROESSE = 0.85   # gegenüber der Vorlage
VOLK = [0.74, 1.15]   # kleinste und größte Gerätegröße nach der Körpergröße des Volks
FLACH = 0.75     # so dick wie dieser Anteil der Vorlage: trägt an der Seite weniger auf
# Grad um die Hüfte nach vorn, je Figur der größte passende Wert (guertel.gd _passt): so seitlich, wie die Hände im Stehen und Gehen es
# zulassen. Genau seitlich gingen sie hindurch; Zwerge tragen die Arme eng am Leib, Frauen haben schmalere Hüften
VORN = {"": 10.0, "DWARF": 23.0, "HALFLING": 22.0, "W": 24.0, "DWARF W": 36.0, "HALFLING W": 38.0}
OHNE = {"Tasche": ["ROBE Kleid_CHEST_Ausstattung", "Teil_ROBE_1"], "Flasche": []}   # die Magierrobe hat selbst ein Täschchen
HOCH = 0.025     # m höher als dort: am Gürtel der Spieltrachten, im Rennen weiter weg vom gehobenen Schenkel
BEIN = 0.25      # Anteil Oberschenkel: das Teil hebt sich im Rennen etwas mit dem Bein, statt darin zu verschwinden
TIEF = 0.024     # m, so weit sitzt der Rücken der Teile im Stoff (build_race_gear.py: Tasche 0,028 halb dick, 0,022 vor der Hüfte)
RUND = {"Gear_Trinkschlauch"}   # glatt schattiert, damit die Flasche nicht kantig wirkt
ZAHL = {5121: "u1", 5123: "<u2", 5125: "<u4", 5126: "<f4"}
BREITE = {"SCALAR": 1, "VEC3": 3, "MAT4": 16}


def lies(pfad):
    roh = pfad.read_bytes()
    n = struct.unpack("<I", roh[12:16])[0]
    j, b = json.loads(roh[20:20 + n]), roh[28 + n:]

    def feld(i):
        a = j["accessors"][i]
        v = j["bufferViews"][a["bufferView"]]
        k = BREITE[a["type"]]
        x = np.frombuffer(b, ZAHL[a["componentType"]], a["count"] * k, v.get("byteOffset", 0) + a.get("byteOffset", 0))
        return x.reshape(-1, k) if k > 1 else x
    return j, feld


def glatt(p, n):
    """eine Normale je Ort statt je Fläche"""
    _, wo = np.unique(np.round(p, 5), axis=0, return_inverse=True)
    s = np.zeros((wo.max() + 1, 3))
    np.add.at(s, wo.ravel(), n)
    s /= np.linalg.norm(s, axis=1, keepdims=True)
    return s[wo.ravel()]


def main():
    j, feld = lies(QUELLE)
    knoten = {k["name"]: k for k in j["nodes"] if "mesh" in k}
    haut = j["skins"][0]
    nr = next(i for i, g in enumerate(haut["joints"]) if j["nodes"][g]["name"] == "pelvis")
    becken = np.linalg.inv(feld(haut["inverseBindMatrices"])[nr].reshape(4, 4).T)[:3, 3]
    puffer, sichten, felder, netze, aus = b"", [], [], [], []

    def dazu(x, art, typ, ziel, grenzen=False):
        nonlocal puffer
        puffer += b"\0" * (-len(puffer) % 4)
        sichten.append({"buffer": 0, "byteOffset": len(puffer), "byteLength": x.nbytes, "target": ziel})
        puffer += x.tobytes()
        f = {"bufferView": len(sichten) - 1, "componentType": typ, "count": len(x), "type": art}
        if grenzen:
            f |= {"min": x.min(0).tolist(), "max": x.max(0).tolist()}
        felder.append(f)
        return len(felder) - 1

    for name, teile in TEILE.items():
        ps, ns, cs, ix, n0 = [], [], [], [], 0
        for t, farbe in teile.items():
            pr = j["meshes"][knoten[t]["mesh"]]["primitives"][0]
            p, n = feld(pr["attributes"]["POSITION"]), feld(pr["attributes"]["NORMAL"])
            ps.append(p - becken + [0, HOCH, 0])
            ns.append(glatt(p, n) if t in RUND else n)
            cs.append(np.tile([*farbe, 1.0], (len(p), 1)))
            ix.append(feld(pr["indices"]).astype("<u2") + n0)
            n0 += len(p)
        a = {"POSITION": dazu(np.vstack(ps).astype("<f4"), "VEC3", 5126, 34962, True),
             "NORMAL": dazu(np.vstack(ns).astype("<f4"), "VEC3", 5126, 34962),
             "COLOR_0": dazu(np.vstack(cs).astype("<f4"), "VEC4", 5126, 34962)}
        netze.append({"name": name, "primitives": [{"attributes": a, "indices": dazu(np.concatenate(ix).astype("<u2"), "SCALAR", 5123, 34963)}]})
        aus.append({"name": name, "mesh": len(netze) - 1, "translation": [float(x) for x in becken], "extras": {"groesse": GROESSE, "volk": VOLK, "flach": FLACH, "tief": TIEF, "vorn": VORN, "bein": BEIN, "ohne": OHNE[name]}})
    puffer += b"\0" * (-len(puffer) % 4)
    kopf = json.dumps({"asset": {"version": "2.0", "generator": "guertel/bauen.py"}, "scene": 0, "scenes": [{"nodes": [0, 1]}], "nodes": aus,
                       "meshes": netze, "accessors": felder, "bufferViews": sichten, "buffers": [{"byteLength": len(puffer)}]}).encode()
    kopf += b" " * (-len(kopf) % 4)
    (HIER / "guertel.bin").write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(kopf) + len(puffer)) + struct.pack("<I4s", len(kopf), b"JSON") + kopf
                                       + struct.pack("<I4s", len(puffer), b"BIN\0") + puffer)
    print("guertel.bin", 28 + len(kopf) + len(puffer), "Byte, Becken", becken)


if __name__ == "__main__":
    main()
