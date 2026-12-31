#!/usr/bin/env python3
"""Eigenbau-Waffen (docs/gemini/waffen/modelle) für das Spiel umsetzen, ohne Blender.

Das Spiel erwartet Modellregel 4 wie tools/blender348/waffen.py: Griff im Ursprung, Schaft +Y, Schneide +X (skripte/halt.gd
messen, shader/toon.gdshader). Dieses Werkzeug hängt alle Knoten unter einen Knoten mit Drehung und Versatz (vorn und Marker
Grip_R). Modelle ohne Farben (erste Lieferung) bekommen je Teil eine Eckfarbe (teile, farben in eigenbau_waffen.json); die
nachgebesserten Modelle (Stufe 2, 25.12.) bringen ein Bild mit und bleiben, wie sie sind.

Welche Kennungen gebaut werden, steht nur im Katalog (gegenstaende.json, netz „eigenbau_waffe.py <kennung>“); eigenbau_waffen.json
nennt dazu Quelle, Richtung und Dateiname.

Aufruf: python3 tools/gegenstaende/eigenbau_waffe.py <Zielordner> [<Zielordner> ...]  ->  <Zielordner>/<Kennung>.bin
"""
import json, math, struct, sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[2]
REGEL = json.loads((Path(__file__).with_name("eigenbau_waffen.json")).read_text(encoding="utf-8"))
KATALOG = json.loads((Path(__file__).with_name("gegenstaende.json")).read_text(encoding="utf-8"))["gegenstaende"]
NETZ = "eigenbau_waffe.py "


def kennungen():
    """Was gebaut wird, sagt der Katalog: jede Kennung, die eine Zeile als netz „eigenbau_waffe.py <kennung>“ nennt (in Katalogfolge)."""
    k = []
    for g in KATALOG:
        netz = g.get("netz") or ""
        if netz.startswith(NETZ) and netz[len(NETZ):].strip() not in k:
            k.append(netz[len(NETZ):].strip())
    return k


def linear(hexfarbe):
    """sRGB-Hex -> lineare Eckfarbe, wie waffen.py lin()"""
    c = [int(hexfarbe[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    return [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]


def lies(pfad):
    b = pfad.read_bytes()
    assert b[:4] == b"glTF", pfad
    n = struct.unpack("<I", b[12:16])[0]
    j = json.loads(b[20:20 + n])
    m = struct.unpack("<I", b[20 + n:24 + n])[0]
    return j, bytearray(b[28 + n:28 + n + m])


def schreibe(j, daten, pfad):
    while len(daten) % 4: daten.append(0)
    j["buffers"][0]["byteLength"] = len(daten)
    t = json.dumps(j, separators=(",", ":")).encode("utf-8")
    t += b" " * (-len(t) % 4)
    kopf = struct.pack("<4sII", b"glTF", 2, 12 + 8 + len(t) + 8 + len(daten))
    pfad.write_bytes(kopf + struct.pack("<I4s", len(t), b"JSON") + t + struct.pack("<I4s", len(daten), b"BIN\0") + bytes(daten))


def dreiecke(j):
    """Summe aller Dreiecke über alle Meshes/Primitives eines glTF."""
    gesamt = 0
    for m in j.get("meshes", []):
        for p in m.get("primitives", []):
            if "indices" in p:
                gesamt += j["accessors"][p["indices"]]["count"] // 3
            elif "POSITION" in p.get("attributes", {}):
                gesamt += j["accessors"][p["attributes"]["POSITION"]]["count"] // 3
    return gesamt


def setze_um(kennung):
    assert kennung in REGEL["dateien"], "%s: der Katalog nennt das Netz, eigenbau_waffen.json dateien kennt keine Datei dazu" % kennung
    w = REGEL["dateien"][kennung]
    j, daten = lies(WURZEL / REGEL["quelle"] / w["datei"])
    grenze = int(REGEL["dreiecke_max"])
    n_tri = dreiecke(j)
    assert n_tri <= grenze, "%s: %d Dreiecke über Grenze %d (eigenbau_waffen.json dreiecke_max)" % (kennung, n_tri, grenze)
    knoten = j["nodes"]
    # 1. Eckfarbe je Teil (nur Modelle ohne eigenes Bild)
    for k in knoten:
        if "mesh" not in k or "teile" not in w: continue   # ohne teile: das Modell bringt sein Bild mit (Stufe 2, Gemini 25.12.)
        ton = next((f for teil, f in w["teile"] if teil in k["name"]), None)
        assert ton, "%s: Teil %s ohne Farbe in eigenbau_waffen.json" % (kennung, k["name"])
        farbe = linear(REGEL["farben"][ton]) + [1.0]
        for p in j["meshes"][k["mesh"]]["primitives"]:
            n = j["accessors"][p["attributes"]["POSITION"]]["count"]
            while len(daten) % 4: daten.append(0)
            j["bufferViews"].append({"buffer": 0, "byteOffset": len(daten), "byteLength": n * 16})
            daten += struct.pack("<4f", *farbe) * n
            j["accessors"].append({"bufferView": len(j["bufferViews"]) - 1, "componentType": 5126, "count": n, "type": "VEC4"})
            p["attributes"]["COLOR_0"] = len(j["accessors"]) - 1
    # 2. Griff in den Ursprung, Schlagseite nach +X: Drehung um Y mit cos = vorn.x, sin = vorn.z
    marker = {k["name"]: k.get("translation", [0, 0, 0]) for k in knoten}
    griff = marker.get("Grip_R", marker.get("Grip_L"))   # Schilde hält die linke Hand: nur Grip_L
    assert griff is not None, "%s: Marker Grip_R oder Grip_L fehlt" % kennung
    vx, _, vz = REGEL["vorn"]
    winkel = math.atan2(vz, vx)
    c, s = math.cos(winkel), math.sin(winkel)
    gedreht = [griff[0] * c + griff[2] * s, griff[1], -griff[0] * s + griff[2] * c]
    szene = j["scenes"][j.get("scene", 0)]
    knoten.append({"name": kennung, "children": szene["nodes"], "rotation": [0, math.sin(winkel / 2), 0, math.cos(winkel / 2)],
                   "translation": [-x for x in gedreht]})
    szene["nodes"] = [len(knoten) - 1]
    return j, daten


def main():
    ziele = [Path(z) for z in sys.argv[1:]]
    if not ziele: sys.exit(__doc__)
    for kennung in kennungen():
        j, daten = setze_um(kennung)
        for z in ziele:
            z.mkdir(parents=True, exist_ok=True)
            schreibe(j, bytearray(daten), z / (kennung + ".bin"))
        print("EIGENBAU %s -> %s" % (kennung, ", ".join(str(z) for z in ziele)))


if __name__ == "__main__":
    main()
