#!/usr/bin/env python3
"""2188.3 (d): Draufsicht-Film aus einem echten MARS-Kampf mit der Ebene, gezeichnet nur aus der Ausgabe von
godot/tests/film_ebene_2188.gd (AUSGABE=1): Zeilen „EBENE …“ (Punkt, Blick, Form, Reichweite, Name) und „MARS …“ (Angriff,
Schaden, Leben). Keine zweite Rechnung: jede Figur steht im Bild dort, wo ihre letzte EBENE-Zeile sie hinstellt; die Zeichnung
eines Bildes macht ebene_tafel_2188.feld.

  python3 tools/ebene_film_2188.py AUSGABE.txt --kampf WOLVES:3 --kampf GOBLINS:1 [--aus docs/chefsache/bilder/2026-12/…mp4]
  python3 tools/ebene_film_2188.py AUSGABE.txt --waehle   # Seed je Kampf nach der Regel (Auftrag 2188.3 5d), nur Ausgabe

Je Schritt ein Bild; Zug der Figur gelb umrandet, Weg des laufenden Zugs als Spur; Angriff als Linie mit Ergebnis („trifft“,
„verfehlt“), rot, wenn MARS trifft und das Urteil der Ebene in der MARS-Zeile (ebene=…, vom Lauf aus der Zeile lage/schuss
gelesen) nicht „ja“ ist; Gefallene grau; Lebensbalken aus der MARS-Zeile; Kopfzeile Kampf, Runde, Seed, Commit (aus der Zeile
„COMMIT“ der Ausgabe, muss HEAD sein). Hochformat 720 × 1280, je Kampf höchstens 30 s, MP4 (H.264).
Behauptung: rote Treffer über die ganze Ausgabe = „MARS ohne Ebene“ der Zeile FILM2188 des Laufs, sonst Abbruch.
"""
import argparse
import math
import os
import shutil
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ebene_tafel_2188 as tafel  # noqa: E402

W, H = 720, 1280
FELD_H = 640
HOECHSTENS_S = 30
SCHRITTE = ("heranruecken", "ausweichen", "absetzen", "flucht", "seitschritt")
URTEIL = {"nein": "trifft nicht", "nein:keine_schussweite": "Zauber ohne Schussweite", "nein:kein_schuss": "kein Schuss",
          "nein:anderes_ziel": "schießt auf ein anderes", "nein:kein_nahangriff": "kein Nahangriff"}


def felder(zeile):
    d = {}
    for t in zeile.split()[1:]:
        if "=" in t:
            k, v = t.split("=", 1)
            d[k] = v
        else:
            d["art"] = t
    return d


def kaempfe(pfad):
    """{(schluessel, seed): {"kopf": {...}, "zeilen": [(nr, art, dict)]}} aus der Ausgabe, mit Zeilennummer."""
    out, akt = {}, None
    for nr, z in enumerate(open(pfad, encoding="utf-8"), 1):
        z = z.rstrip("\n")
        if z.startswith("KAMPF "):
            k = felder(z)
            akt = (k["schluessel"], int(k["seed"]))
            out[akt] = {"kopf": k, "zeilen": []}
        elif z.startswith("ENDE "):
            akt = None
        elif akt and (z.startswith("EBENE ") or z.startswith("MARS ")):
            out[akt]["zeilen"].append((nr, z.split()[0], felder(z)))
    return out


def rot(d):
    """MARS-Zeile: Treffer, den die Ebene nicht gibt (Urteil ebene=… nicht ja)."""
    return d.get("wurf") == "ja" and int(d.get("schaden", 0)) > 0 and "ebene" in d and d["ebene"] != "ja"


def zaehlung(pfad, ks):
    """Kopfzeilen COMMIT und FILM2188 der Ausgabe, Zahl der roten Treffer über alle Kämpfe, Zahl „MARS ohne Ebene“ des Laufs."""
    kopf = {}
    for z in open(pfad, encoding="utf-8"):
        if z.startswith("COMMIT ") or z.startswith("FILM2188 "):
            kopf[z.split()[0]] = z.strip()
    n_rot = sum(1 for k in ks.values() for _, art, d in k["zeilen"] if art == "MARS" and rot(d))
    lauf = kopf.get("FILM2188", "")
    soll = int(lauf.split("MARS ohne Ebene ")[1].split(",")[0]) if "MARS ohne Ebene " in lauf else None
    return kopf, n_rot, soll


def arten(kampf):
    """Handlungsarten eines Kampfs: jede Handlung der Ebene außer start und lage (Aufstellung, Urteil), fort zählt als flucht,
    dazu angriff (MARS-Wurf zwischen den Seiten)."""
    seite = {}
    a = set()
    for _, art, d in kampf["zeilen"]:
        if art == "EBENE" and "figur" in d:
            seite[d["figur"]] = d["seite"]
            if d["handlung"] not in ("start", "lage"):
                a.add({"fort": "flucht"}.get(d["handlung"], d["handlung"]))
        if art == "MARS" and d.get("wurf") == "ja" and seite.get(d["figur"]) and seite.get(d["ziel"]) and seite[d["figur"]] != seite[d["ziel"]]:
            a.add("angriff")
    return a


def waehle(ks, schluessel):
    """Regel (Auftrag 2188.3 5d): der kleinste Seed mit Heranrücken, Angriff und Flucht; sonst der kleinste mit den meisten Arten."""
    seeds = sorted(sd for k, sd in ks if k == schluessel)
    for sd in seeds:
        if {"heranruecken", "angriff", "flucht"} <= arten(ks[(schluessel, sd)]):
            return sd, "kleinster Seed mit Heranrücken, Angriff und Flucht"
    best = max(seeds, key=lambda sd: (len(arten(ks[(schluessel, sd)])), -sd))
    return best, "kein Seed mit Flucht; kleinster mit den meisten Handlungsarten (%s)" % ", ".join(sorted(arten(ks[(schluessel, best)])))


def bilder(kampf, schluessel, seed, commit, schrift, klein, gross):
    """Je Schritt der Ebene und je Angriff ein Bild; gibt [(Bild, Zeilennummer)]."""
    stand = {}        # figur -> letzte EBENE-Zeile
    leben = {}        # figur -> (lp, max)
    tot = set()
    spur = []         # EBENE-Zeilen des laufenden Zugs
    am_zug = None
    runde = 1
    hindernisse = []
    out = []
    name = kampf["kopf"]["name"].replace("_", " ")

    def male(nr, angriff=None, unten=""):
        zeilen = list(hindernisse)
        for f, d in stand.items():
            if f == am_zug and spur:
                zeilen += [stand_vor.get(f, spur[0])] + spur
            else:
                zeilen.append(d)
        namen = {f: d.get("name", f).replace("_", " ") for f, d in stand.items()}

        def nach(g, P, marken, belegt, strich):
            for f, d in stand.items():
                x, y = P(float(d["x"]), float(d["y"]))
                if f == am_zug:
                    r = float(d["r"]) * (P(1, 0)[0] - P(0, 0)[0]) + 6
                    g.ellipse([x - r, y - r, x + r, y + r], outline=(230, 190, 0), width=3)
                lp = leben.get(f)
                if lp and lp[1] > 0 and f not in tot:
                    bx, by = x - 18, y + float(d["r"]) * (P(1, 0)[0] - P(0, 0)[0]) + 4
                    g.rectangle([bx, by, bx + 36, by + 5], fill=(60, 60, 60))
                    g.rectangle([bx, by, bx + 36 * max(0, lp[0]) / lp[1], by + 5], fill=(40, 170, 60))
                    belegt.append((bx, by, bx + 36, by + 5))
            if angriff:
                a, t, text, col = angriff
                if a in stand and t in stand:
                    p0 = P(float(stand[a]["x"]), float(stand[a]["y"]))
                    p1 = P(float(stand[t]["x"]), float(stand[t]["y"]))
                    g.line([p0, p1], fill=col, width=3)
                    strich([p0, p1])
                    marken.append(((p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2, text, col))

        bild = Image.new("RGB", (W, H), (250, 248, 242))
        f = tafel.feld("kampf", zeilen, W, FELD_H, gross, klein, titel="%s · Runde %d · Seed %d" % (name, runde, seed), namen=namen,
                       grau=tot, nach=nach, nur_namen=True)
        bild.paste(f, (0, 60))
        g = ImageDraw.Draw(bild)
        g.text((12, 12), "2188.3 Draufsicht aus der Spiel-Ebene, Commit %s" % commit, fill=(0, 0, 0), font=schrift)
        g.text((12, 34), "Kampf %s (%s), Seed %d" % (name, schluessel, seed), fill=(0, 0, 0), font=schrift)
        y = 60 + FELD_H + 16
        g.text((12, y), unten, fill=(0, 0, 0), font=schrift)
        y += 34
        for t in verlauf[-14:]:
            g.text((12, y), t, fill=(70, 70, 70), font=klein)
            y += 20
        if unten:
            verlauf.append(unten)
        g.text((12, H - 150), "blau Gruppe, rot Gegner, grau gefallen; gelber Ring: am Zug;\nPunkte: Weg dieses Zugs (je 0,7 m); "
               "Pfeil: Blick; orange: Reichweite;\nLinie: Angriff, rot = MARS trifft, die Ebene nicht\n"
               "(bekannt, Code folgt); grüner Balken: Leben", fill=(60, 60, 60), font=klein)
        out.append((bild, nr))

    stand_vor = {}
    verlauf = []
    for nr, art, d in kampf["zeilen"]:
        if art == "EBENE":
            if d.get("art") == "hindernis":
                hindernisse.append(d)
                continue
            f = d["figur"]
            h = d["handlung"]
            if h == "start":
                if f not in stand:
                    stand[f] = d
                continue
            if f != am_zug:
                am_zug = f
                spur = []
                stand_vor = {f: stand.get(f, d)}
            if h in SCHRITTE or h == "fort":
                spur.append(d)
                stand[f] = d
                male(nr, unten="%s: %s" % (d.get("name", f).replace("_", " "), tafel.TUN.get(h, h)))
                if h == "fort":
                    del stand[f]
                    spur = []
            else:
                stand[f] = d
        else:
            runde = int(d.get("runde", runde))
            # Gefallene: grau im Bild, in dem sie fallen, danach weg (sonst läge ein Körper unter Stehenden)
            for fid in list(tot):
                stand.pop(fid, None)
            tot.clear()
            for e in d.get("leben", "").split(","):
                if ":" in e:
                    fid, w = e.split(":", 1)
                    lp, mx = w.split("/")
                    leben[fid] = (int(lp), int(mx))
            if d.get("tat") in ("FOE_FALLS", "HERO_FALLS") and d.get("ziel") in stand:
                tot.add(d["ziel"])
                male(nr, unten="%s fällt" % stand[d["ziel"]].get("name", d["ziel"]).replace("_", " "))
            a, t = d.get("figur", "-"), d.get("ziel", "-")
            if d.get("wurf") == "ja" and a in stand and t in stand and stand[a]["seite"] != stand[t]["seite"]:
                am_zug, spur = a, []
                trifft = int(d.get("schaden", 0)) > 0
                ohne = rot(d)
                col = (210, 30, 30) if ohne else ((30, 120, 200) if trifft else (120, 120, 120))
                text = ("trifft (Ebene: %s)" % URTEIL.get(d["ebene"], d["ebene"]) if ohne else "trifft") if trifft else "verfehlt"
                an = stand[a].get("name", a).replace("_", " ")
                zn = stand[t].get("name", t).replace("_", " ")
                male(nr, (a, t, text, col), "%s greift %s an: %s%s" % (an, zn, text, ", Schaden %s" % d["schaden"] if trifft else ""))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("ausgabe")
    ap.add_argument("--kampf", action="append", default=[], help="SCHLÜSSEL:SEED oder SCHLÜSSEL (Seed nach der Regel)")
    ap.add_argument("--waehle", action="store_true")
    ap.add_argument("--aus", default="docs/chefsache/bilder/2026-12/03-2188-ebene-film.mp4")
    o = ap.parse_args()
    ks = kaempfe(o.ausgabe)
    if o.waehle:
        for k in sorted({k for k, _ in ks}):
            sd, regel = waehle(ks, k)
            print("WAHL %s Seed %d: %s" % (k, sd, regel))
        return
    kopf, n_rot, soll = zaehlung(o.ausgabe, ks)
    print("ROT %d MARS-Treffer ohne Ebene-Treffer in der Ausgabe, Lauf: %s" % (n_rot, soll))
    if soll is None or soll != n_rot:
        sys.exit("FALSCH rote Treffer %d, Lauf zählt %s (Zeile FILM2188 fehlt oder anders)" % (n_rot, soll))
    commit = subprocess.run(["git", "rev-parse", "--short=10", "HEAD"], capture_output=True, text=True).stdout.strip()
    if kopf.get("COMMIT", "").split()[1:2] != [commit]:
        sys.exit("FALSCH Ausgabe trägt %r, HEAD ist %s: Lauf am Commit neu erzeugen" % (kopf.get("COMMIT"), commit))
    try:
        schrift = ImageFont.truetype("DejaVuSans.ttf", 18)
        gross = ImageFont.truetype("DejaVuSans.ttf", 16)
        klein = ImageFont.truetype("DejaVuSans.ttf", 13)
    except OSError:
        schrift = gross = klein = ImageFont.load_default()
    tmp = tempfile.mkdtemp()
    teile = []
    liste_bilder = []     # je Bild die Zeile der Ausgabe, die es zuletzt gesetzt hat (Stichprobe Bild gegen Zeile)
    for i, kk in enumerate(o.kampf):
        k, _, s = kk.partition(":")
        sd = int(s) if s else waehle(ks, k)[0]
        bs = bilder(ks[(k, sd)], k, sd, commit, schrift, klein, gross)
        fps = max(4, math.ceil(len(bs) / HOECHSTENS_S))
        d = os.path.join(tmp, "k%d" % i)
        os.makedirs(d)
        for j, (b, nr) in enumerate(bs):
            b.save(os.path.join(d, "%05d.png" % j))
            liste_bilder.append(("%s Seed %d Bild %d (%.2f s im Teil, %d je s): Zeile %d" % (k, sd, j + 1, j / fps, fps, nr), 0))
        n_k = sum(1 for _, art, d in ks[(k, sd)]["zeilen"] if art == "MARS" and rot(d))
        print("FILM %s Seed %d: %d Bilder, %d je s, %.1f s, Zeilen %d-%d, rot %d" % (k, sd, len(bs), fps, len(bs) / fps, bs[0][1], bs[-1][1], n_k))
        teil = os.path.join(tmp, "k%d.mp4" % i)
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-framerate", str(fps), "-i", os.path.join(d, "%05d.png"), "-c:v", "libx264",
                        "-pix_fmt", "yuv420p", "-r", "30", teil], check=True)
        teile.append(teil)
    liste = os.path.join(tmp, "liste.txt")
    with open(liste, "w") as f:
        for t in teile:
            f.write("file '%s'\n" % t)
    os.makedirs(os.path.dirname(o.aus), exist_ok=True)
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-f", "concat", "-safe", "0", "-i", liste, "-c", "copy", o.aus], check=True)
    with open(os.path.splitext(o.aus)[0] + "-bilder.txt", "w", encoding="utf-8") as f:
        f.write("Commit %s, Ausgabe %s\n" % (commit, o.ausgabe))
        for t, _ in liste_bilder:
            f.write(t + "\n")
    print("FILM %s %d Byte, Commit %s" % (o.aus, os.path.getsize(o.aus), commit))
    if os.environ.get("BILDER_BEHALTEN"):
        print("BILDER %s" % tmp)
    else:
        shutil.rmtree(tmp)


if __name__ == "__main__":
    main()
