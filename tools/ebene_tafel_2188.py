#!/usr/bin/env python3
"""2188.2 (f): Tafel der sieben Handlungen der Ebene von oben, gezeichnet nur aus den Zeilen „EBENE …“ von godot/tests/ebene_2188.gd
(keine zweite Rechnung). Je Feld: Start (blass), Weg Schritt für Schritt (Punkte), Ende (voll), Formen maßstäblich als Kapsel,
Blickpfeil, Reichweite als Bogen ab der Vorderkante; Beschriftung Figur, Handlung, Commit.

  python3 tools/ebene_tafel_2188.py AUSGABE.txt [--aus docs/chefsache/bilder/2026-12/02-2188-ebene-tafel.webp]
AUSGABE.txt: Ausgabe von `godot --headless --path godot -s res://tests/ebene_2188.gd`.
"""
import argparse
import json
import sys
import math
import os
import subprocess

from PIL import Image, ImageDraw, ImageFont

FAELLE = ["heranruecken", "platz_finden", "angriff", "absetzen", "ausweichen", "flucht", "schussbahn", "schussbahn_ueber",
          "schussbahn_fels"]
TITEL = {"heranruecken": "Heranrücken (Fels im Weg)", "platz_finden": "Platz finden", "angriff": "Angriff",
         "absetzen": "Absetzen (Fels hinten)", "ausweichen": "Ausweichen statt Warten", "flucht": "Flucht bis zum Rand",
         "schussbahn": "Schussbahn: eigener Mann im Weg", "schussbahn_ueber": "Schussbahn: über Kleine hinweg",
         "schussbahn_fels": "Schussbahn: Fels im Schuss"}
# Beschriftung je Figur aus den Spieldaten (R211, Ü8): Name nach Modell wie die Figurentafel (draufsicht_2188.name: Held und Söldner
# nach Herkunft je Waffe, Gegner nach kennungen), bei gleichen Namen im Feld mit Nummer
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import draufsicht_2188  # noqa: E402
WERTE = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "sim444", "werte.json"), encoding="utf-8"))
TUN = {"heranruecken": "rückt heran", "ausweichen": "weicht aus", "angriff": "greift an", "absetzen": "setzt sich ab",
       "bleibt": "bleibt", "flucht": "flieht", "fort": "fort", "seitschritt": "Seitschritt", "schuss": "schießt",
       "kein_schuss": "schießt nicht", "wartet": "wartet", "unterbrochen": "unterbrochen", "lage": "am Ziel"}
RAND = (10.0, 8.0)     # werte.json arena rand_m, nur zum Zeichnen des Rahmens; steht nicht in den EBENE-Zeilen
FARBE = {"PARTY": (40, 110, 200), "FOES": (190, 50, 40)}


def lies(pfad):
    z = []
    for zeile in open(pfad, encoding="utf-8"):
        if not zeile.startswith("EBENE "):
            continue
        teile = zeile.split()[1:]
        d = {}
        for t in teile:
            if "=" in t:
                k, v = t.split("=", 1)
                d[k] = v
            else:
                d["art"] = t
        z.append(d)
    return z


def kapsel(d):
    x, y, b = float(d["x"]), float(d["y"]), math.radians(float(d["blick"]))
    r, l, vorn = float(d["r"]), float(d["laenge"]), float(d["vorn"])
    u = (math.cos(b), math.sin(b))
    c = (x + u[0] * (vorn - r), y + u[1] * (vorn - r))
    if d["achse"] == "laengs":
        return c, (c[0] - u[0] * l, c[1] - u[1] * l), r
    if d["achse"] == "quer":
        v = (-u[1], u[0])
        return (c[0] + v[0] * l / 2, c[1] + v[1] * l / 2), (c[0] - v[0] * l / 2, c[1] - v[1] * l / 2), r
    return c, c, r


def feld(fall, zeilen, w, h, schrift, klein, titel=None, namen=None, grau=(), nach=None, nur_namen=False):
    """Ein Feld der Ebene aus EBENE-Zeilen. Für den Film (ebene_film_2188.py): [titel] statt TITEL, [namen] je Figur, Figuren in
    [grau] grau (gefallen), [nach](g, P, marken, belegt, strich) zeichnet Zusätze vor den Beschriftungen, [nur_namen]: Beschriftung
    ohne Handlung."""
    bild = Image.new("RGB", (w, h), (250, 248, 242))
    g = ImageDraw.Draw(bild)
    m = min((w - 10) / RAND[0], (h - 40) / RAND[1])
    ox, oy = w / 2, 30 + (h - 34) / 2

    def P(x, y):
        return ox + x * m, oy - y * m

    g.rectangle([P(-RAND[0] / 2, RAND[1] / 2), P(RAND[0] / 2, -RAND[1] / 2)], outline=(120, 120, 120))
    belegt = []      # Pixelrechtecke von Formen und Schrift; Beschriftungen nur auf freie Stellen (Prüfer 2188.2-Ü4)
    marken = []      # (Anker x, y, Text, Farbe)
    for d in zeilen:
        if d.get("art") == "hindernis":
            x, y, r = float(d["x"]), float(d["y"]), float(d["r"])
            g.ellipse([P(x - r, y + r), P(x + r, y - r)], fill=(150, 140, 120))
            belegt.append((*P(x - r, y + r), *P(x + r, y - r)))
            marken.append((*P(x, y - r), "Fels %.1f m" % float(d["hoehe"]), (90, 80, 60)))

    def strich(pts):
        # Linie als belegte Stellen (alle 4 px ein kleines Rechteck), damit keine Beschriftung auf Weg oder Reichweite liegt
        for p0, p1 in zip(pts, pts[1:]):
            n = max(1, int(math.dist(p0, p1) / 4))
            for i in range(n + 1):
                q = (p0[0] + (p1[0] - p0[0]) * i / n, p0[1] + (p1[1] - p0[1]) * i / n)
                belegt.append((q[0] - 2, q[1] - 2, q[0] + 2, q[1] + 2))

    def form(d, voll):
        a, b, r = kapsel(d)
        col = (150, 150, 150) if d.get("figur") in grau else FARBE[d["seite"]]
        if not voll:
            col = tuple(int(c * 0.35 + 255 * 0.65) for c in col)
        n = max(2, int(math.dist(a, b) / 0.1) + 1)
        for i in range(n):
            t = i / (n - 1)
            x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
            g.ellipse([P(x - r, y + r), P(x + r, y - r)], fill=col)
        x0, y0 = P(min(a[0], b[0]) - r, max(a[1], b[1]) + r)
        x1, y1 = P(max(a[0], b[0]) + r, min(a[1], b[1]) - r)
        belegt.append((x0 - 3, y0 - 3, x1 + 3, y1 + 3))
        x, y, bl = float(d["x"]), float(d["y"]), math.radians(float(d["blick"]))
        vorn = float(d["vorn"])
        # Blickpfeil mit Spitze vor der Vorderkante, außerhalb des Körpers (Hinweis Prüfer 2188.2-Ü11)
        p0 = P(x + math.cos(bl) * (vorn + 0.08), y + math.sin(bl) * (vorn + 0.08))
        p1 = P(x + math.cos(bl) * (vorn + 0.5), y + math.sin(bl) * (vorn + 0.5))
        g.line([p0, p1], fill=(0, 0, 0), width=2)
        ux, uy = p1[0] - p0[0], p1[1] - p0[1]
        ln = math.hypot(ux, uy) or 1.0
        ux, uy = ux / ln, uy / ln
        g.polygon([p1, (p1[0] - 7 * ux + 4 * uy, p1[1] - 7 * uy - 4 * ux), (p1[0] - 7 * ux - 4 * uy, p1[1] - 7 * uy + 4 * ux)], fill=(0, 0, 0))
        strich([p0, p1])
        if voll and float(d["reich"]) > 0:
            if d["form"] == "linie":
                v0 = (x + math.cos(bl) * vorn, y + math.sin(bl) * vorn)
                v1 = (v0[0] + math.cos(bl) * float(d["reich"]), v0[1] + math.sin(bl) * float(d["reich"]))
                g.line([P(*v0), P(*v1)], fill=(230, 160, 0), width=3)
                strich([P(*v0), P(*v1)])
            else:
                rr = vorn + float(d["reich"])
                bb = [P(x - rr, y + rr), P(x + rr, y - rr)]
                g.arc(bb, -math.degrees(bl) - float(d["bis"]), -math.degrees(bl) - float(d["von"]), fill=(230, 160, 0), width=2)
                wb = [bl + math.radians(float(d["von"]) + (float(d["bis"]) - float(d["von"])) * i / 12) for i in range(13)]
                strich([P(x + math.cos(a_) * rr, y + math.sin(a_) * rr) for a_ in wb])

    figuren = []
    for d in zeilen:
        if "figur" in d and d["figur"] not in figuren:
            figuren.append(d["figur"])
    modell_von = {d["figur"]: d["modell"] for d in zeilen if "figur" in d}
    roh = {f: draufsicht_2188.name(modell_von[f], WERTE) for f in figuren}
    NAME = {}
    for f in figuren:
        gleich = [x for x in figuren if roh[x] == roh[f]]
        NAME[f] = roh[f] + (" %d" % (gleich.index(f) + 1) if len(gleich) > 1 else "")
    if namen:
        NAME.update(namen)
    for i, f in enumerate(figuren):
        fz = [d for d in zeilen if d.get("figur") == f]
        start, ende = fz[0], fz[-1]
        bewegt = any(d["handlung"] not in ("start", "angriff", "schuss", "kein_schuss", "bleibt") for d in fz)
        if bewegt:
            form(start, False)
        pts = [P(float(d["x"]), float(d["y"])) for d in fz]
        if len(pts) > 1:
            g.line(pts, fill=(0, 0, 0), width=1)
            strich(pts)
            for p in pts[1:]:
                g.ellipse([p[0] - 2, p[1] - 2, p[0] + 2, p[1] + 2], fill=(0, 0, 0))
        form(ende, True)
        x, y = P(float(ende["x"]), float(ende["y"]))
        tun = [TUN.get(d["handlung"], d["handlung"]) for d in fz if d["handlung"] != "start"]
        name = NAME.get(f, f) + (": " + ", ".join(sorted(set(tun), key=tun.index)) if tun and not nur_namen else "")
        if any(d.get("treffer") for d in fz) and not nur_namen:
            name += " (" + "/".join("Treffer" if d["treffer"] == "ja" else "kein Treffer" for d in fz if d.get("treffer")) + ")"
        marken.append((x, y, name, (20, 20, 20)))
    # Schüsse (Prüfer 2188.2-Ü6): grüne Linie Schütze → Ziel, überschossene Figur mit Ring, rot gestrichelt der gesperrte Schuss
    ende_von = {}
    start_von = {}
    for d in zeilen:
        if "figur" in d:
            ende_von[d["figur"]] = d
            start_von.setdefault(d["figur"], d)
    for i, d in enumerate(zeilen):
        if d.get("handlung") != "schuss":
            continue
        von = P(float(d["x"]), float(d["y"]))
        ziel = ende_von[d["ziel"]]
        nach = P(float(ziel["x"]), float(ziel["y"]))
        g.line([von, nach], fill=(30, 140, 60), width=2)
        strich([von, nach])
        for u in d.get("ueber", "-").split(","):
            if u in ende_von:
                q = P(float(ende_von[u]["x"]), float(ende_von[u]["y"]))
                rr = float(ende_von[u]["r"]) * m + 5
                g.ellipse([q[0] - rr, q[1] - rr, q[0] + rr, q[1] + rr], outline=(30, 140, 60), width=2)
                marken.append((q[0], q[1] + rr, "überschossen", (30, 140, 60)))
        gesperrt = d.get("statt")
        sv = von
        if not gesperrt and i > 0 and zeilen[i - 1].get("handlung") == "seitschritt":
            gesperrt = d["ziel"]
            st = start_von[d["figur"]]
            sv = P(float(st["x"]), float(st["y"]))
        if gesperrt and gesperrt in ende_von:
            z2 = ende_von[gesperrt]
            q = P(float(z2["x"]), float(z2["y"]))
            n = max(1, int(math.dist(sv, q) / 8))
            for j in range(0, n, 2):
                a_ = (sv[0] + (q[0] - sv[0]) * j / n, sv[1] + (q[1] - sv[1]) * j / n)
                b_ = (sv[0] + (q[0] - sv[0]) * (j + 1) / n, sv[1] + (q[1] - sv[1]) * (j + 1) / n)
                g.line([a_, b_], fill=(200, 30, 30), width=2)
            strich([sv, q])
            mx, my = (sv[0] + q[0]) / 2, (sv[1] + q[1]) / 2
            marken.append((mx, my, "gesperrt", (200, 30, 30)))
    if nach:
        nach(g, P, marken, belegt, strich)
    kopf = TITEL[fall] if titel is None else titel
    g.text((6, 4), kopf, fill=(0, 0, 0), font=schrift)
    belegt.append(g.textbbox((6, 4), kopf, font=schrift))

    def frei(r):
        return r[0] >= 2 and r[2] <= w - 2 and r[1] >= 24 and r[3] <= h - 2 and not any(
            r[0] < b[2] and b[0] < r[2] and r[1] < b[3] and b[1] < r[3] for b in belegt)

    # Beschriftung: nächste freie Stelle um den Anker (Ring um Ring), sonst die beste mit kleinster Überdeckung; dünner Strich zum Anker
    for ax, ay, text, col in marken:
        tb = g.textbbox((0, 0), text, font=klein)
        tw, th = tb[2] - tb[0], tb[3] - tb[1]
        wahl = None
        for ring in range(0, 200, 6):
            for k in range(16):
                wi = math.tau * k / 16
                px = ax + 6 + math.cos(wi) * ring - (tw + 12 if math.cos(wi) < -0.3 else 0)
                py = ay + 4 + math.sin(wi) * ring
                r = (px - 1, py - 1, px + tw + 1, py + th + 3)
                if frei(r):
                    wahl = (px, py, r)
                    break
            if wahl:
                break
        if wahl is None:
            wahl = (ax + 6, ay + 4, (ax + 5, ay + 3, ax + 7 + tw, ay + 7 + th))
        px, py, r = wahl
        if math.dist((ax, ay), (px, py)) > 14:
            g.line([(ax, ay), (px if px > ax else px + tw, py + th / 2)], fill=(150, 150, 150), width=1)
        g.text((px, py), text, fill=col, font=klein)
        belegt.append(r)
    return bild


def main():
    a = argparse.ArgumentParser()
    a.add_argument("ausgabe")
    a.add_argument("--aus", default="docs/chefsache/bilder/2026-12/02-2188-ebene-tafel.webp")
    o = a.parse_args()
    z = lies(o.ausgabe)
    commit = subprocess.run(["git", "rev-parse", "--short=10", "HEAD"], capture_output=True, text=True).stdout.strip()
    W, H = 800, 1500
    fw, fh = 400, 300
    try:
        schrift = ImageFont.truetype("DejaVuSans.ttf", 14)
        klein = ImageFont.truetype("DejaVuSans.ttf", 10)
    except OSError:
        schrift = klein = ImageFont.load_default()
    tafel = Image.new("RGB", (W, H), (255, 255, 255))
    for i, fall in enumerate(FAELLE):
        zf = [d for d in z if d.get("fall") == fall]
        tafel.paste(feld(fall, zf, fw - 4, fh - 4, schrift, klein), ((i % 2) * fw + 2, (i // 2) * fh + 2))
    g = ImageDraw.Draw(tafel)
    g.text((fw + 10, 4 * fh + 20), "2188.2 Ebene rechnet allein\nTafel aus den EBENE-Zeilen von\ntests/ebene_2188.gd, Commit %s\n\n"
           "blau Gruppe, rot Gegner; blass Start,\nvoll Ende, Punkte je Schritt (0,7 m);\nschwarzer Pfeil = Blick; orange:\n"
           "Reichweite ab Vorderkante, Linie oder\nBogen von–bis des weitesten Angriffs;\nbraun Fels mit Höhe; grau Rand 10 × 8 m;\n"
           "grün Schuss, rot gestrichelt gesperrt" % commit, fill=(0, 0, 0), font=schrift)
    os.makedirs(os.path.dirname(o.aus), exist_ok=True)
    tafel.save(o.aus, "WEBP", quality=70)
    print("TAFEL %s %d Byte, %d EBENE-Zeilen, Commit %s" % (o.aus, os.path.getsize(o.aus), len(z), commit))


if __name__ == "__main__":
    main()
