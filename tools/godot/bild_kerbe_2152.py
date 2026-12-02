#!/usr/bin/env python3
"""2152 Bild (Auftrag 5d): Arena von oben aus der JSON von godot/tests/bild_kerbe_2152.gd, je Fall ein Feld nebeneinander.
Zeichnet Umrisse vorher (hell) und nachher, jedes Wegstück als Pfeil mit Nummer, die Stelle jeder Antwort (Gegenschlag, Wachschuss,
Lauern) am Punkt des Gegners in diesem Augenblick, dazu die Grenze nah und die Schussweite. Jede Antwort steht an der Grenze, das
Wegstück ist dort geteilt (Sokrates 01.12., 03:45), jedes Teilstück ein eigener Pfeil. Beschriftet mit dem Commit.
Aufruf: python3 tools/godot/bild_kerbe_2152.py JSON PNG COMMIT
"""
import json
import math
import sys

from PIL import Image, ImageDraw, ImageFont

SK = 70            # Bildpunkte je Meter
B, H = 9.0, 6.0    # Feld je Fall in Metern
X0, Y0 = -3.2, -2.6
RAND = 20
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FARBE = {"gegenschlag": (230, 120, 0), "wachschuss": (0, 150, 60), "lauern": (150, 40, 190)}
WORT = {"gegenschlag": "Gegenschlag", "wachschuss": "Wachschuss", "lauern": "Lauern"}


def main(quelle, ziel, commit):
    d = json.load(open(quelle))
    F, nah = d["feld_m"], d["nah_m"]
    n = len(d["faelle"])
    w, h = int(B * SK) * n + RAND * (n + 1), int(H * SK) + 210
    im = Image.new("RGB", (w, h), (250, 248, 242))
    dr = ImageDraw.Draw(im)
    f14, f12, f18 = ImageFont.truetype(FONT, 14), ImageFont.truetype(FONT, 12), ImageFont.truetype(FONT, 18)
    dr.text((RAND, 8), "2152 Kerben in der Arena, Draufsicht, Commit %s; 1 Feld = %.2f m (Lücke Stellplatz bis nah), nah bis %.2f m Lücke, "
            "Schussweite nah + %d Felder" % (commit, F, nah, d["schuss_felder"]), fill=(0, 0, 0), font=f18)
    for i, fall in enumerate(d["faelle"]):
        px0, py0 = RAND + i * (int(B * SK) + RAND), 60
        feld = Image.new("RGB", (int(B * SK) + 1, int(H * SK) + 1), (255, 255, 255))     # je Fall eigenes Feld, Kreise abgeschnitten
        dr = ImageDraw.Draw(feld)
        ox, oy = 0, 0

        def P(p):
            return (ox + (p[0] - X0) * SK, oy + (p[1] - Y0) * SK)

        dr.rectangle([ox, oy, ox + B * SK, oy + H * SK], outline=(120, 120, 120), fill=(255, 255, 255))
        for gx in range(int(X0), int(X0 + B) + 1):
            dr.line([P((gx, Y0)), P((gx, Y0 + H))], fill=(232, 232, 232))
        for gy in range(int(Y0), int(Y0 + H) + 1):
            dr.line([P((X0, gy)), P((X0 + B, gy))], fill=(232, 232, 232))
        dr.text((ox + 6, oy + 4), "%d) %s" % (i + 1, fall["titel"]), fill=(0, 0, 0), font=f14)
        vor = {f["id"]: f for f in fall["vor"]}
        held = next(f for f in fall["vor"] if f["seite"] == "PARTY")
        feinde = [f for f in fall["vor"] if f["seite"] == "FOES"]
        # Grenzen um den Helden (für den ersten Gegner gerechnet): nah, Schussweite
        if feinde:
            r0 = held["r"] + feinde[0]["r"] + nah
            for r, txt, col in [(r0, "nah", (200, 60, 60)), (r0 + d["schuss_felder"] * F, "Schussweite", (0, 150, 60))]:
                c = P(held["p"])
                for k in range(0, 360, 6):
                    a1, a2 = math.radians(k), math.radians(k + 3)
                    dr.line([(c[0] + r * SK * math.cos(a1), c[1] + r * SK * math.sin(a1)), (c[0] + r * SK * math.cos(a2), c[1] + r * SK * math.sin(a2))], fill=col)
                dr.text((c[0] - 18, c[1] - r * SK - 15), txt, fill=col, font=f12)
        for f in fall["vor"]:
            c, r = P(f["p"]), f["r"] * SK
            dr.ellipse([c[0] - r, c[1] - r, c[0] + r, c[1] + r], outline=(190, 190, 190), width=2)
        nr = 0
        for e in fall["spur"]:
            if e["art"] == "weg":
                nr += 1
                a, b = P(e["von"]), P(e["nach"])
                col = (40, 80, 200) if e["wer"] == held["id"] else (170, 30, 30)
                dr.line([a, b], fill=col, width=3)
                ang = math.atan2(b[1] - a[1], b[0] - a[0])
                for s in (2.6, -2.6):
                    dr.line([b, (b[0] - 12 * math.cos(ang + s / 6), b[1] - 12 * math.sin(ang + s / 6))], fill=col, width=3)
                m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
                lang = math.dist(e["von"], e["nach"])
                dr.text((m[0] + 4, m[1] + 2), "Stück %d: %.2f m" % (nr, lang), fill=col, font=f12)
        for f in fall["nach"]:
            c, r = P(f["p"]), f["r"] * SK
            col = (40, 80, 200) if f["seite"] == "PARTY" else (170, 30, 30)
            dr.ellipse([c[0] - r, c[1] - r, c[0] + r, c[1] + r], outline=col, width=3)
            dr.text((c[0] - r, c[1] + r + 2), f["name"], fill=col, font=f12)
        za = 0
        liste = []
        namen = {f["id"]: f["name"] for f in fall["nach"]}
        for e in fall["spur"]:
            if e["art"] in FARBE:
                za += 1
                col = FARBE[e["art"]]
                g, hp = P(e["gegner"]), P(e["held"])
                dr.line([hp, g], fill=col, width=2)
                for dx, dy in [(-9, -9), (9, 9), (-9, 9), (9, -9)]:
                    dr.line([g, (g[0] + dx, g[1] + dy)], fill=col, width=4)
                lu = math.dist(e["gegner"], e["held"]) - held["r"] - next(f["r"] for f in fall["vor"] if f["id"] in (e["wer"], e["gegen"]) and f["seite"] == "FOES")
                dr.text((g[0] + 8, g[1] - 22), str(za), fill=col, font=f14)
                grenze = nah + (d["schuss_felder"] * F if e["art"] == "wachschuss" else 0.0)
                wo = "an der Grenze" if abs(lu - grenze) < 0.02 else "am Anfang des nächsten Felds in Schussweite"
                liste.append(("%d. %s gegen %s %s: Lücke %.2f m" % (za, WORT[e["art"]], namen.get(e["wer"] if e["wer"] != held["id"] else e["gegen"], "?"), wo, lu), col))
        im.paste(feld, (px0, py0))
        dr = ImageDraw.Draw(im)
        dr.rectangle([px0, py0, px0 + B * SK, py0 + H * SK], outline=(120, 120, 120))
        for k, (txt, col) in enumerate(liste):
            dr.text((px0 + 6, py0 + H * SK + 6 + 15 * k), txt, fill=col, font=f12)
        dr.text((px0 + 6, py0 + H * SK + 6 + 15 * len(liste)), "hell: Stand vor dem Zug; Kreuz: Stelle des Gegners bei der Antwort", fill=(60, 60, 60), font=f12)
    dr.text((RAND, h - 30), "Daten: godot/tests/bild_kerbe_2152.gd (kerbe.gd spur), Würfel ohne Treffer, damit jeder Weg ganz zu sehen ist", fill=(60, 60, 60), font=f12)
    im.save(ziel)


if __name__ == "__main__":
    main(*sys.argv[1:4])
