# (9) Treffertest im echten Kampf, voller Lauf (Tübingen 22.12.; Auftrag Sokrates nach Chef 22.12., 11:00): lässt
# godot/tests/treffer_waffe_9.gd über alle Kämpfe aus godot/tests/treffer_waffe_9.json („laeufe“) laufen, je Kampf ein eigener
# Godot-Lauf mit eigenem APPDATA, und zählt je Prüfung: Treffer, Verstöße, schlechteste Fälle (Gegner, Saat, Hieb, Bild).
#
# Aufruf:  python tools/sim444/treffer_waffe_9.py <Projektordner godot mit gebauten Modellen> [--godot <Godot-Konsole>]
#              [--neben 4] [--aus <Ordner für Protokolle>] [--nur GRAK]
# Godot: --godot, sonst Umgebungsvariable GODOT, sonst „godot“ im Pfad.
# Ende: 0 = kein Verstoß; 1 = Verstöße; 2 = nicht messbar (Lauf abgebrochen, unbekannte Waffe, zu wenige Treffer einer Rolle).
# Nicht scharf: steht weder in godot/tests/logik.txt noch in .github/workflows/godot.yml.
import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
SPALTEN = ["rolle", "figur", "waffe", "hieb", "anlass", "bild", "stelle", "halt", "abstand", "klinge", "griff", "faust", "teil", "anteil",
           "koerperteil", "kapsel", "schneide", "drehung", "tief", "tief_bild", "tief_phase", "lage", "ziel", "tief_teil", "tief_spiel", "versatz", "schwung", "verstoesse"]
ZAHLEN = ["bild", "stelle", "abstand", "klinge", "griff", "faust", "anteil", "schneide", "drehung", "tief", "tief_bild", "tief_spiel", "versatz", "schwung"]
PRUEFUNGEN = ["luft", "griff", "flach", "dreh", "tief"]


def lauf(arg):
    projekt, godot, aus, (klasse, soeldner, gegner, saat) = arg
    name = "%s_%s_%s_%s" % (klasse, soeldner or "ohne", gegner, saat)
    d = tempfile.mkdtemp(prefix="tw9-")
    umg = dict(os.environ, APPDATA=d, LOCALAPPDATA=d, KLASSE=klasse, SOELDNER=soeldner, GEGNER=gegner, SAAT=str(saat))
    try:
        r = subprocess.run([godot, "--headless", "--path", projekt, "--fixed-fps", "60", "-s", "res://tests/treffer_waffe_9.gd"],
                           env=umg, capture_output=True, timeout=900)
        rc, text = r.returncode, (r.stdout + r.stderr).decode("utf-8", "replace")
    except subprocess.TimeoutExpired as x:
        rc, text = "Zeit", (x.stdout or b"").decode("utf-8", "replace")
    shutil.rmtree(d, ignore_errors=True)
    if aus:
        with open(os.path.join(aus, name + ".log"), "w", encoding="utf-8") as f:
            f.write(text)
    zeilen, ende, werte, fremd = [], None, "", []
    for z in text.splitlines():
        t = z.strip().split("|")
        if t[0] == "TW9" and len(t) == len(SPALTEN) + 1:
            e = dict(zip(SPALTEN, t[1:]))
            for k in ZAHLEN:
                e[k] = float(e[k])
            e.update(kampf="%s%s gegen %s" % (klasse, "+" + soeldner if soeldner else "", gegner), saat=saat, gegner=gegner)
            zeilen.append(e)
        elif t[0] == "TW9_ENDE":
            ende = t
        elif t[0] == "TW9_WERTE":
            werte = z.strip()
        elif t[0] == "TW9_UNBEKANNT":
            fremd.append(t[1])
    return name, rc, zeilen, ende, werte, fremd


def median(x):
    x = sorted(x)
    return x[len(x) // 2] if x else float("nan")


def fall(e):
    return "%s, Saat %d, %s %s (%s), Bild %d, Stelle %.2f s, Ziel %s %s" % (e["kampf"], e["saat"], e["figur"], e["hieb"], e["waffe"],
                                                                         e["bild"], e["stelle"], e["ziel"], e["kapsel"])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("projekt")
    ap.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    ap.add_argument("--neben", type=int, default=4)
    ap.add_argument("--aus", default="")
    ap.add_argument("--nur", default="")
    a = ap.parse_args()
    d = json.load(open(os.path.join(a.projekt, "tests", "treffer_waffe_9.json"), encoding="utf-8"))
    laeufe = [l for l in d["laeufe"] if not a.nur or a.nur == l[2]]
    if a.aus:
        os.makedirs(a.aus, exist_ok=True)
    with ThreadPoolExecutor(a.neben) as ex:
        res = list(ex.map(lauf, [(a.projekt, a.godot, a.aus, l) for l in laeufe]))
    alle, kaputt, fremd, werte = [], [], set(), ""
    for name, rc, zeilen, ende, w, f in res:
        alle += zeilen
        fremd |= set(f)
        werte = w or werte
        if ende is None or rc not in (0, 1, 2):
            kaputt.append("%s (Ende %s)" % (name, rc))
    treffer = [e for e in alle if e["anlass"] in d["gewertet"]]
    print(werte)
    print("Kämpfe %d, Nahangriffe %d, davon gewertete Treffer %d" % (len(res), len(alle), len(treffer)))
    print()
    print("Rolle     Treffer  " + "  ".join("%5s" % p for p in PRUEFUNGEN) + "  ohne Verstoß")
    for rolle in ["held", "soeldner", "gegner"]:
        t = [e for e in treffer if e["rolle"] == rolle]
        print("%-9s %7d  " % (rolle, len(t)) + "  ".join("%5d" % sum(p in e["verstoesse"].split(",") for e in t) for p in PRUEFUNGEN)
              + "  %d" % sum(e["verstoesse"] == "-" for e in t))
    print()
    print("Je Waffe und Hieb (Treffer: " + ", ".join(PRUEFUNGEN) + "; Halt = das Spiel hat die Waffe angehalten; aus Lage = Hieb aus der gehaltenen Lage)")
    gruppen = {}
    for e in treffer:
        gruppen.setdefault((e["rolle"], e["waffe"], e["hieb"]), []).append(e)
    for k in sorted(gruppen):
        t = gruppen[k]
        print("  %-8s %-28s %-16s %3d: " % (k[0], k[1], k[2], len(t)) + " ".join("%3d" % sum(p in e["verstoesse"].split(",") for e in t) for p in PRUEFUNGEN)
              + " | Halt %d, aus Lage %d, Schneide %.2f bis %.2f, Drehung %.0f bis %.0f Grad" % (
                  sum(e["halt"] == "1" for e in t), sum(e["lage"] == "1" for e in t),
                  min([e["schneide"] for e in t if e["schneide"] == e["schneide"]] or [float("nan")]),
                  max([e["schneide"] for e in t if e["schneide"] == e["schneide"]] or [float("nan")]),
                  min(e["drehung"] for e in t), max(e["drehung"] for e in t))
              + ", Schneide im Schwung %.2f bis %.2f (unter %.2f: %d)" % (
                  min([e["schwung"] for e in t if e["schwung"] == e["schwung"]] or [float("nan")]),
                  max([e["schwung"] for e in t if e["schwung"] == e["schwung"]] or [float("nan")]),
                  d["schneide_flach"], sum(e["schwung"] < d["schneide_flach"] for e in t)))
    print()
    print("Getroffener Körperteil (Prüfung 3, kein Verstoß)")
    for rolle in ["held", "soeldner", "gegner"]:
        t = [e for e in treffer if e["rolle"] == rolle]
        teile = {}
        for e in t:
            teile[e["koerperteil"]] = teile.get(e["koerperteil"], 0) + 1
        print("  %-9s " % rolle + ", ".join("%s %d" % kv for kv in sorted(teile.items(), key=lambda kv: -kv[1])))
    print()
    print("Zu tief nach Körperteil der tiefsten Stelle am Kontaktbild und Phase des Halts (suche = vor dem Halt, halt, zurueck = danach)")
    for rolle in ["held", "soeldner", "gegner"]:
        t = [e for e in treffer if e["rolle"] == rolle and "tief" in e["verstoesse"].split(",")]
        z = {}
        for e in t:
            z[(e["koerperteil"], e["tief_phase"])] = z.get((e["koerperteil"], e["tief_phase"]), 0) + 1
        print("  %-9s " % rolle + ", ".join("%s/%s %d" % (k[0], k[1], n) for k, n in sorted(z.items(), key=lambda kv: -kv[1])))
    print()
    print("Tiefe: wahre Form der Waffe (gewertet) gegen die Kapseln, die das Spiel rechnet; Grenze %.3f m" % d["tief_m"])
    for rolle in ["held", "soeldner", "gegner"]:
        t = [e for e in treffer if e["rolle"] == rolle]
        if not t:
            continue
        teile = {}
        for e in t:
            if e["tief"] < -d["tief_m"]:
                teile[e["tief_teil"]] = teile.get(e["tief_teil"], 0) + 1
        print("  %-9s wahre Form zu tief %d (Median %.3f m, tiefste %.3f m; davon %s), Kapseln des Spiels zu tief %d (Median %.3f m, tiefste %.3f m)" % (
            rolle, sum(e["tief"] < -d["tief_m"] for e in t), median([e["tief"] for e in t]), min(e["tief"] for e in t),
            ", ".join("%s %d" % kv for kv in sorted(teile.items(), key=lambda kv: -kv[1])) or "-",
            sum(e["tief_spiel"] < -d["tief_m"] for e in t), median([e["tief_spiel"] for e in t]), min(e["tief_spiel"] for e in t)))
    print()
    print("Versatz am Kontaktbild: Ende der Waffe, wie das Spiel sie rechnet, neben der Spitze im Bild")
    for rolle in ["held", "soeldner", "gegner"]:
        t = [e["versatz"] for e in treffer if e["rolle"] == rolle and e["versatz"] == e["versatz"]]
        if t:
            print("  %-9s Median %.3f m, größter %.3f m, über 2 cm %d von %d" % (rolle, median(t), max(t), sum(x > 0.02 for x in t), len(t)))
    print()
    print("Griff vor Klinge: um wie viel der Griff oder die Faust näher ist als die Klinge")
    for rolle in ["held", "soeldner", "gegner"]:
        t = [e["klinge"] - min(e["griff"], e["faust"]) for e in treffer if e["rolle"] == rolle and "griff" in e["verstoesse"].split(",")]
        print("  %-9s unter 1 cm %d, 1 bis 3 cm %d, 3 bis 6 cm %d, über 6 cm %d" % (rolle, sum(x < 0.01 for x in t), sum(0.01 <= x < 0.03 for x in t),
                                                                       sum(0.03 <= x < 0.06 for x in t), sum(x >= 0.06 for x in t)))
    print()
    print("Schlechteste Fälle")
    rang = {"luft": lambda e: -e["abstand"], "griff": lambda e: -(e["klinge"] - min(e["griff"], e["faust"])),
            "flach": lambda e: e["schneide"], "dreh": lambda e: -abs(e["drehung"]), "tief": lambda e: e["tief"]}
    zeigt = {"luft": lambda e: "Abstand %.3f m" % e["abstand"],
             "griff": lambda e: "Klinge %.3f m, Griff %.3f m, Faust %.3f m" % (e["klinge"], e["griff"], e["faust"]),
             "flach": lambda e: "Schneide %.2f" % e["schneide"], "dreh": lambda e: "Drehung %.0f Grad, Schneide %.2f" % (e["drehung"], e["schneide"]),
             "tief": lambda e: "%.3f m (%s) in Bild %d (%s), nach den Kapseln des Spiels %.3f m" % (e["tief"], e["tief_teil"], e["tief_bild"], e["tief_phase"], e["tief_spiel"])}
    for p in PRUEFUNGEN:
        t = sorted([e for e in treffer if p in e["verstoesse"].split(",")], key=rang[p])
        print("  %s: %d Verstöße" % (p, len(t)))
        for rolle in ["held", "soeldner", "gegner"]:
            for e in [x for x in t if x["rolle"] == rolle][:2]:
                print("    %-8s %s: %s" % (rolle, zeigt[p](e), fall(e)))
    rot = sum(e["verstoesse"] != "-" for e in treffer)
    wenig = [r for r, n in d["mindest"].items() if sum(e["rolle"] == r for e in treffer) < n]
    print()
    if kaputt or fremd or wenig:
        print("TREFFER9 nicht messbar: abgebrochen %s; unbekannte Waffen %s; zu wenige Treffer %s" % (kaputt or "-", sorted(fremd) or "-", wenig or "-"))
        sys.exit(2)
    print("TREFFER9 %d gewertete Treffer, %d mit Verstoß: %s" % (len(treffer), rot, "bestanden" if rot == 0 else "NICHT bestanden"))
    sys.exit(1 if rot else 0)


if __name__ == "__main__":
    main()
