#!/usr/bin/env python3
"""4.5 Ladebilder per Skript aus dem aktuellen Spiel (Chef 10.12., 18:14 „Wir nehmen A.“): nach großen Umbauten neu aufnehmen.

Voraussetzung: Spiel mit Kaufmodellen gebaut (am Rechner tools/godot/bau_am_rechner.py --cache --laden; am Bauserver der Lauf von
godot.yml mit Eingabe ladebild), Godot 4.7.2 unter ~/godot/godot, sonst als `godot`, oder in der Umgebung GODOT_BIN.

  python3 tools/ladebild/aufnehmen.py <ordner> [--nur=name,…]
      nimmt alle Ansichten aus tools/ladebild/ansichten.json auf (Ansichten mit "tag": true auch bei Tag als <name>_tag),
      legt <ordner>/<name>.png ab, Tafeln mit je 2x2 Bildern <ordner>/tafel_NN.jpg und je Ort Tafeln alt gegen neu
      <ordner>/vergleich_<ort>_NN.jpg (links das Bild im Spiel, rechts die Aufnahme; je Tafel zwei Motive); baut nichts ein.
      Ende 1, wenn ein Bild fehlt oder nicht 1080 × 1200 groß ist (26.12.: unter Windows kappt das Fenster auf die Bildschirmhöhe)
  python3 tools/ladebild/aufnehmen.py --einbauen <ordner> [--ohne=name,…]
      schreibt die Bilder als godot/daten/ladebild/<name>.bild (JPEG) und die Ansichten je Ort in godot/daten/ladebild.json "orte"
      ({name, kachel, tag}); das Spiel wählt daraus die Ansichten nahe der Kachel des Spielstands (ladebild.gd namen)
      Ansichten mit "vorschlag": true werden aufgenommen, aber nicht eingebaut
"""
import json, os, subprocess, sys
from PIL import Image, ImageDraw, ImageFont

WURZEL = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ANSICHTEN = os.path.join(WURZEL, "tools", "ladebild", "ansichten.json")
DATEN = os.path.join(WURZEL, "godot", "daten", "ladebild.json")
BILDER = os.path.join(WURZEL, "godot", "daten", "ladebild")
SCHRIFT = os.path.join(WURZEL, "godot", "kampf", "schrift", "alegreya_semibold.ttf")
GUETE = 85   # JPEG wie die Bilder vom 08.12. (etwa 200 KB bei 1080 × 1200)
GROESSE = (1080, 1200)


def godot():
    eigen = os.path.expanduser("~/godot/godot")
    return os.environ.get("GODOT_BIN") or (eigen if os.path.exists(eigen) else "godot")


def ansichten():
    return json.load(open(ANSICHTEN, encoding="utf-8"))["ansichten"]


def namen_von(a):
    return [a["name"]] + ([a["name"] + "_tag"] if a.get("tag") else [])


def aufnehmen(aus, nur):
    aus = os.path.abspath(aus)
    os.makedirs(aus, exist_ok=True)
    # Schirm höher als das Bild, damit das Fenster nicht gekappt wird (wie die Bildschritte in godot.yml); Windows ohne xvfb
    vorn = [] if os.name == "nt" else ["xvfb-run", "-a", "-s", "-screen 0 1080x2340x24"]
    befehl = vorn + [godot(), "--path", "godot", "--rendering-driver", "vulkan", "--rendering-method", "mobile",
              "--resolution", "%dx%d" % GROESSE, "-s", "res://tests/ladebild_probe.gd", "--", "--ansichten=" + ANSICHTEN, "--aus=" + aus]
    if nur:
        befehl.append("--nur=" + nur)
    subprocess.run(befehl, cwd=WURZEL, check=True)
    uebersicht(aus)
    vergleich(aus)
    soll = [n for a in ansichten() for n in namen_von(a) if not nur or n in nur.split(",")]
    falsch = []
    for n in soll:
        p = os.path.join(aus, n + ".png")
        if not os.path.exists(p):
            falsch.append(n + ": fehlt")
        elif Image.open(p).size != GROESSE:
            falsch.append("%s: %dx%d statt %dx%d" % ((n,) + Image.open(p).size + GROESSE))
    print("LADEBILD %d Bilder, %d falsch" % (len(soll), len(falsch)))
    if falsch:
        sys.exit("LADEBILD falsch: " + "; ".join(falsch))


def vergleich(aus):
    """je Ort Tafeln alt gegen neu: links das Bild im Spiel (godot/daten/ladebild), rechts die Aufnahme; je Tafel zwei Motive,
    also höchstens 2x2 Bilder (Chef 10.12., 20:20)"""
    schrift = ImageFont.truetype(SCHRIFT, 30)
    for f in os.listdir(aus):
        if f.startswith("vergleich_"):
            os.remove(os.path.join(aus, f))
    orte = {}
    for a in ansichten():
        orte.setdefault(a["ort"], []).extend(n for n in namen_von(a) if os.path.exists(os.path.join(aus, n + ".png")))
    b, h, gold = 540, 600, (217, 178, 90)
    for ort, da in orte.items():
        for t in range(0, len(da), 2):
            blatt = Image.new("RGB", (2 * (b + 8) + 8, 2 * (h + 50) + 8), (0, 0, 0))
            z = ImageDraw.Draw(blatt)
            for i, n in enumerate(da[t:t + 2]):
                y = 8 + i * (h + 50)
                alt = os.path.join(BILDER, n + ".bild")
                if os.path.exists(alt):
                    blatt.paste(Image.open(alt).convert("RGB").resize((b, h)), (8, y))
                blatt.paste(Image.open(os.path.join(aus, n + ".png")).convert("RGB").resize((b, h)), (16 + b, y))
                z.text((12, y + h + 8), n + ("  im Spiel" if os.path.exists(alt) else "  (kein Bild im Spiel)"), font=schrift, fill=gold)
                z.text((20 + b, y + h + 8), "neu aufgenommen", font=schrift, fill=gold)
            blatt.save(os.path.join(aus, "vergleich_%s_%02d.jpg" % (ort, t // 2 + 1)), quality=88)


def uebersicht(aus, markiert=()):
    """Tafeln mit je 2x2 Bildern, Namen darunter (Chef 10.12., 20:20: „maximal 2 auf 2“); markierte Namen rot"""
    schrift = ImageFont.truetype(SCHRIFT, 30)
    for f in os.listdir(aus):
        if f.startswith(("uebersicht_", "tafel_")):
            os.remove(os.path.join(aus, f))
    orte = {}
    for a in ansichten():
        orte.setdefault(a["ort"], []).extend(namen_von(a))
    da = [n for l in orte.values() for n in l if os.path.exists(os.path.join(aus, n + ".png"))]
    b, h, sp = 540, 600, 2
    for t in range(0, len(da), 4):
        blatt = Image.new("RGB", (sp * (b + 8) + 8, 2 * (h + 50) + 8), (0, 0, 0))
        z = ImageDraw.Draw(blatt)
        for i, n in enumerate(da[t:t + 4]):
            x, y = 8 + (i % sp) * (b + 8), 8 + (i // sp) * (h + 50)
            blatt.paste(Image.open(os.path.join(aus, n + ".png")).convert("RGB").resize((b, h)), (x, y))
            rot = n in markiert
            z.text((x + 4, y + h + 8), "%d  %s" % (t + i + 1, n) + ("  (Wackelkandidat)" if rot else ""), font=schrift,
                   fill=(220, 60, 50) if rot else (217, 178, 90))
        blatt.save(os.path.join(aus, "tafel_%02d.jpg" % (t // 4 + 1)), quality=88)


def einbauen(aus, ohne):
    d = json.load(open(DATEN, encoding="utf-8"))
    orte = {}
    for a in ansichten():
        if a["name"] in ohne or a.get("vorschlag"):   # Vorschläge (26.12.) warten auf die Abnahme, sie kommen nicht ins Spiel
            continue
        for n in namen_von(a):
            Image.open(os.path.join(aus, n + ".png")).convert("RGB").save(os.path.join(BILDER, n + ".bild"), "JPEG", quality=GUETE)
        e = {"name": a["name"], "kachel": a["kachel"]}
        if a.get("tag"):
            e["tag"] = True
        orte.setdefault(a["ort"], []).append(e)
    d["orte"] = orte
    open(DATEN, "w", encoding="utf-8").write(json.dumps(d, ensure_ascii=False, indent=2) + "\n")
    # Bilder, die keine Ansicht mehr nennt, fallen weg
    soll = {n + ".bild" for a in ansichten() if a["name"] not in ohne and not a.get("vorschlag") for n in namen_von(a)}
    for f in os.listdir(BILDER):
        if f.endswith(".bild") and f not in soll:
            os.remove(os.path.join(BILDER, f))


if __name__ == "__main__":
    arg = sys.argv[1:]
    wert = lambda k: next((a.split("=", 1)[1] for a in arg if a.startswith(k + "=")), "")
    frei = [a for a in arg if not a.startswith("--")]
    if not frei:
        sys.exit(__doc__)
    if "--einbauen" in arg:
        einbauen(frei[0], set(filter(None, wert("--ohne").split(","))))
    else:
        aufnehmen(frei[0], wert("--nur"))
