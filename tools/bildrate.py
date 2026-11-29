#!/usr/bin/env python3
"""1268.5 (1268 A, Chef 15.11., 10:51: „Bildrate und Ladezeit je Ort in jedem Lauf melden, Warnung beim Abfall“).

Liest die Messung von `spiel.gd --bildrate=<datei>` (Dorf, Wald, Höhle, Kampf im Renderer mobile unter Lavapipe) und vergleicht sie
mit dem Grundwert `godot/tests/bildrate_grundwert.json`. Schreibt eine Tabelle (Ausgabe und `$GITHUB_STEP_SUMMARY`) und je Abfall eine
Warnung `::warning::` im Lauf; der Lauf bleibt grün (Meldung, kein Halt).

Abfall: Bilder/s unter 80 % des Grundwerts, langsamstes 1 % über 150 % und 30 ms mehr (am Rechner schwankt es um 50 %: wenige Bilder), Ladezeit über 150 % und 300 ms mehr,
Zeichenaufrufe oder Dreiecke über 120 %. Zeiten vergleicht es nur auf demselben Prozessor wie der Grundwert (Lavapipe rechnet auf
dem Prozessor, ein anderer Bauserver ist kein Abfall); Zeichenaufrufe und Dreiecke hängen nicht am Prozessor und zählen immer.
Die Zahlen sind Bauserver-Zahlen (Software-Grafik), nicht die des Handys; sie zeigen, ob ein Stand langsamer ist als der vorige.

1426 (Chef 16.11., 13:31 zu t291.3, „nicht langsamer als 290“: „Die kann ein Mensch nicht beantworten.“): jeder Lauf legt die
Messung als Artefakt `bildrate` ab; `--vergleich` stellt zwei Läufe nebeneinander (Build gegen Vorgänger), die Zahlen gehen in die
Zeile „Im Bau geprüft“ der Prüfliste statt einer Frage an den Chef.

Aufruf:  tools/bildrate.py <messung.json> [--grundwert <datei>] [--neu]   (--neu: Messung als neuen Grundwert ablegen)
         tools/bildrate.py --vergleich <alt.json|Lauf-Nr> <neu.json|Lauf-Nr>   (Lauf-Nr: Artefakt `bildrate` per gh api)
         tools/bildrate.py --selbsttest
"""
import json
import os
import sys

GRUNDWERT = os.path.join(os.path.dirname(__file__), "..", "godot", "tests", "bildrate_grundwert.json")
ORTE = [("dorf", "Dorf"), ("wald", "Wald"), ("hoehle", "Höhle"), ("kampf", "Wolfskampf")]
# Schlüssel, Name, Richtung (+1 höher ist schlechter, -1 niedriger ist schlechter), Faktor, Mindestabstand, hängt am Prozessor
GRENZEN = [
    ("fps", "Bilder/s", -1, 0.80, 0.0, True),
    ("eins_ms", "langsamstes 1 %", +1, 1.50, 30.0, True),
    ("laden_ms", "Ladezeit", +1, 1.50, 300.0, True),
    ("zeichen", "Zeichenaufrufe", +1, 1.20, 0.0, False),
    ("dreiecke", "Dreiecke", +1, 1.20, 0.0, False),
]


def abfall(jetzt, vorher, richtung, faktor, abstand):
    if jetzt is None or vorher is None or vorher <= 0:
        return False
    if richtung < 0:
        return jetzt < vorher * faktor
    return jetzt > vorher * faktor and jetzt - vorher >= abstand


def vergleiche(m, g):
    """Gibt (Zeilen der Tabelle, Warnungen) zurück."""
    gleich = bool(g) and g.get("cpu") == m.get("cpu") and g.get("kerne") == m.get("kerne")
    zeilen, warn = [], []
    for k, name in ORTE:
        w = m.get("orte", {}).get(k)
        if w is None:
            warn.append(f"{name}: keine Messung")
            continue
        v = (g or {}).get("orte", {}).get(k, {})
        teile = []
        for sch, sname, r, f, a, cpu in GRENZEN:
            x = w.get(sch)
            y = v.get(sch)
            zahl = "–" if x is None else (f"{x:.1f}" if sch == "fps" else f"{x:.0f}")
            if y is not None:
                zahl += f" ({y:.1f})" if sch == "fps" else f" ({y:.0f})"
            if (gleich or not cpu) and abfall(x, y, r, f, a):
                zahl += " ⚠"
                warn.append(f"{name}: {sname} {x:g} statt {y:g}")
            teile.append(zahl)
        zeilen.append(f"| {name} | " + " | ".join(teile) + f" | {w.get('ueber50', '–')} |")
    return zeilen, warn, gleich


def bericht(m, g):
    zeilen, warn, gleich = vergleiche(m, g)
    kopf = [f"### Bildrate je Ort (1268.5), {m.get('renderer', '?')}, {m.get('grafik', '?')}, {m.get('cpu', '?')} ({m.get('kerne', '?')} Kerne)", ""]
    if not g:
        kopf.append("Kein Grundwert (godot/tests/bildrate_grundwert.json); Zahlen nur gemeldet.")
    elif not gleich:
        kopf.append(f"Grundwert von anderem Prozessor ({g.get('cpu', '?')}): Zeiten nur gemeldet, Zeichenaufrufe und Dreiecke verglichen.")
    else:
        kopf.append("In Klammern der Grundwert; ⚠ = Abfall.")
    kopf += ["", "| Ort | Bilder/s | langsamstes 1 % ms | Laden ms | Zeichenaufrufe | Dreiecke | über 50 ms |", "|---|---|---|---|---|---|---|"]
    return kopf + zeilen + [""] + ([f"Abfall: {w}" for w in warn] or ["Kein Abfall."]), warn


def vergleich_zeilen(a, b, na="alt", nb="neu"):
    """Tabelle zweier Messungen nebeneinander, je Ort Ladezeit, Bilder/s, langsamstes 1 %; Zeiten nur vergleichbar auf demselben Prozessor.
    1484: dazu erste 3 Bilder nach dem Laden (bilder3_ms), Zeichenaufrufe, Dreiecke und Grafikzeit (gpu_ms), wenn gemessen; Orte über ORTE hinaus und Namen aus „namen“ der Messung
    (tests/geraete_1484.gd)."""
    gleich = a.get("cpu") == b.get("cpu") and a.get("kerne") == b.get("kerne")
    namen = dict(ORTE) | a.get("namen", {}) | b.get("namen", {})
    orte = [k for k, _ in ORTE] + [k for k in list(a.get("orte", {})) + list(b.get("orte", {})) if k not in dict(ORTE)]
    orte = list(dict.fromkeys(orte))
    spalten = [("laden_ms", "Laden ms"), ("fps", "Bilder/s"), ("eins_ms", "1 % ms")]
    alle = list(a.get("orte", {}).values()) + list(b.get("orte", {}).values())
    spalten += [(s, n) for s, n in (("bilder3_ms", "Erste 3 Bilder ms"), ("gpu_ms", "Grafikzeit ms"), ("zeichen", "Zeichenaufrufe"), ("dreiecke", "Dreiecke k")) if any(s in w for w in alle)]
    z = [f"### Ladezeit und Bildrate je Ort (1426): {na} gegen {nb}", ""]
    if not gleich:
        z += [f"Andere Prozessoren ({a.get('cpu', '?')} / {b.get('cpu', '?')}): Zeiten nicht vergleichbar.", ""]
    z += ["| Ort | " + " | ".join(f"{n} {na} | {n} {nb}" for _, n in spalten) + " |", "|---|" + "---|---|" * len(spalten)]
    warn = []
    for k in orte:
        x, y = a.get("orte", {}).get(k, {}), b.get("orte", {}).get(k, {})
        werte = []
        for sch, _ in spalten:
            for w in (x.get(sch), y.get(sch)):
                if w is not None and sch == "dreiecke":
                    w = w / 1000.0
                werte.append("–" if w is None else (f"{w:.1f}" if sch in ("fps", "gpu_ms") else f"{w:.0f}"))
        z.append(f"| {namen.get(k, k)} | " + " | ".join(werte) + " |")
        if gleich:
            for sch, sname, r, f, ab, _ in GRENZEN:
                if abfall(y.get(sch), x.get(sch), r, f, ab):
                    warn.append(f"{namen.get(k, k)}: {sname} {y.get(sch):g} statt {x.get(sch):g}")
    return z + [""] + ([f"Abfall: {w}" for w in warn] or (["Kein Abfall."] if gleich else [])), warn


def lade(quelle):
    """Datei oder Lauf-Nummer (Artefakt `bildrate` des Laufs, per gh api)."""
    if not quelle.isdigit():
        return json.load(open(quelle, encoding="utf-8"))
    import io, subprocess, zipfile
    repo = "repos/tramour-cmyk/androidapp_rpg_bornim/actions"
    ids = subprocess.run(["gh", "api", f"{repo}/runs/{quelle}/artifacts", "-q", '.artifacts[]|select(.name=="bildrate")|.id'],
                         capture_output=True, text=True, check=True).stdout.split()
    if not ids:
        return aus_protokoll(quelle)
    roh = subprocess.run(["gh", "api", f"{repo}/artifacts/{ids[0]}/zip"], capture_output=True, check=True).stdout
    return json.loads(zipfile.ZipFile(io.BytesIO(roh)).read("bildrate.json"))


def aus_tabelle(text):
    """Läufe vor 1426 (ohne Artefakt): die Tabelle von bericht() aus dem Protokoll zurücklesen."""
    import re
    m = {"orte": {}}
    k = re.search(r"### Bildrate je Ort \(1268\.5\), ([^,]*), (.*), (.*) \((\d+) Kerne\)", text)
    if k:
        m.update(renderer=k.group(1), grafik=k.group(2), cpu=k.group(3), kerne=int(k.group(4)))
    namen = {n: o for o, n in ORTE}
    for zeile in text.splitlines():
        t = [x.strip() for x in zeile.split("|")]
        if len(t) >= 8 and t[1] in namen:
            zahl = lambda x: None if x.startswith("–") else float(x.split()[0])
            m["orte"][namen[t[1]]] = dict(zip(("fps", "eins_ms", "laden_ms", "zeichen", "dreiecke"), map(zahl, t[2:7])))
    if not m["orte"]:
        raise SystemExit("keine Tabelle Bildrate je Ort im Protokoll")
    return m


def aus_protokoll(lauf):
    import subprocess
    repo = "repos/tramour-cmyk/androidapp_rpg_bornim/actions"
    jobs = subprocess.run(["gh", "api", f"{repo}/runs/{lauf}/jobs", "-q", ".jobs[].id"], capture_output=True, text=True, check=True).stdout.split()
    for j in jobs:
        log = subprocess.run(["gh", "api", f"{repo}/jobs/{j}/logs"], capture_output=True, text=True).stdout
        if "### Bildrate je Ort" in log:
            import re
            return aus_tabelle(re.sub(r"(?m)^\S+Z ", "", log))
    raise SystemExit(f"Lauf {lauf}: weder Artefakt bildrate noch Tabelle im Protokoll")


def selbsttest():
    g = {"cpu": "A", "kerne": 4, "orte": {k: {"fps": 20.0, "eins_ms": 60, "laden_ms": 1000, "zeichen": 100, "dreiecke": 1000} for k, _ in ORTE}}
    m = json.loads(json.dumps(g))
    fehler = 0

    def pruefe(ok, was):
        nonlocal fehler
        print(("gut " if ok else "FEHLER ") + was)
        fehler += 0 if ok else 1

    pruefe(vergleiche(m, g)[1] == [], "gleich: kein Abfall")
    m["orte"]["dorf"]["fps"] = 15.9
    m["orte"]["wald"]["eins_ms"] = 89          # 148 %, 29 ms mehr
    m["orte"]["hoehle"]["laden_ms"] = 1600     # 160 %, 600 ms mehr
    m["orte"]["kampf"]["dreiecke"] = 1300
    w = vergleiche(m, g)[1]
    pruefe(any(x.startswith("Dorf: Bilder/s") for x in w), "Dorf langsamer gemeldet")
    pruefe(not any(x.startswith("Wald") for x in w), "Wald unter Mindestabstand nicht gemeldet")
    pruefe(any(x.startswith("Höhle: Ladezeit") for x in w), "Höhle Ladezeit gemeldet")
    pruefe(any(x.startswith("Wolfskampf: Dreiecke") for x in w), "Kampf Dreiecke gemeldet")
    m["cpu"] = "B"
    w = vergleiche(m, g)[1]
    pruefe(w == ["Wolfskampf: Dreiecke 1300 statt 1000"], "anderer Prozessor: nur Dreiecke (%s)" % w)
    del m["orte"]["wald"]
    pruefe("Wald: keine Messung" in vergleiche(m, g)[1], "fehlender Ort gemeldet")
    pruefe(vergleiche(m, {})[1] == ["Wald: keine Messung"], "ohne Grundwert nur gemeldet")
    a = json.loads(json.dumps(g))
    b = json.loads(json.dumps(g))
    b["orte"]["hoehle"]["laden_ms"] = 2500
    z, w = vergleich_zeilen(a, b, "290", "291")
    pruefe(w == ["Höhle: Ladezeit 2500 statt 1000"], "Vergleich: Höhle langsamer gemeldet (%s)" % w)
    pruefe(any(x.startswith("| Höhle | 1000 | 2500 |") for x in z), "Vergleich: Ladezeiten nebeneinander")
    b["orte"]["tiefwald"] = {"laden_ms": 900, "fps": 9.0, "gpu_ms": 80.0, "dreiecke": 2997000}   # 1484: Ort über ORTE hinaus, Grafikzeit
    b["namen"] = {"tiefwald": "Wald 9/12"}
    z = vergleich_zeilen(a, b, "286", "main")[0]
    pruefe(any(x.startswith("| Wald 9/12 | – | 900 | – | 9.0 |") and "| – | 80.0 |" in x and x.endswith("| – | 2997 |") for x in z), "Vergleich: Ort und Spalten aus 1484 (%s)" % [x for x in z if "9/12" in x])
    b["cpu"] = "B"
    pruefe(vergleich_zeilen(a, b)[1] == [], "Vergleich: anderer Prozessor ohne Abfall")
    t = "\n".join(bericht(a, g)[0])
    r = aus_tabelle(t)
    pruefe(r["orte"]["hoehle"]["laden_ms"] == 1000 and r["cpu"] == "A" and r["kerne"] == 4, "Tabelle zurückgelesen (%s)" % r.get("cpu"))
    print("BILDRATE-SELBSTTEST %d Fehler" % fehler)
    return 1 if fehler else 0


def main(a):
    if "--selbsttest" in a:
        return selbsttest()
    if "--vergleich" in a:
        i = a.index("--vergleich")
        qa, qb = a[i + 1], a[i + 2]
        print("\n".join(vergleich_zeilen(lade(qa), lade(qb), os.path.basename(qa), os.path.basename(qb))[0]))
        return 0
    if not a or a[0].startswith("--"):
        print(__doc__)
        return 2
    gpfad = a[a.index("--grundwert") + 1] if "--grundwert" in a else GRUNDWERT
    try:
        m = json.load(open(a[0], encoding="utf-8"))
    except (OSError, ValueError) as e:
        print(f"::warning title=Bildrate 1268.5::keine Messung ({e})")
        return 0
    g = json.load(open(gpfad, encoding="utf-8")) if os.path.exists(gpfad) else {}
    zeilen, warn = bericht(m, g)
    text = "\n".join(zeilen)
    print(text)
    for w in warn:
        print(f"::warning title=Bildrate 1268.5::{w}")
    if os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as f:
            f.write(text + "\n")
    if "--neu" in a:
        with open(gpfad, "w", encoding="utf-8") as f:
            json.dump(m, f, ensure_ascii=False, indent=2)
            f.write("\n")
        print(f"Grundwert neu: {gpfad}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
