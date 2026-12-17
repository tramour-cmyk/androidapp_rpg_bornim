#!/usr/bin/env python3
"""Draufsicht-Tafel (2188.1 f; Regelseite 2188, Chef 02.12., 12:30, 13:14): je Figur ihr 2D-Objekt von oben, nur aus werte.json „arena“.

    python3 tools/draufsicht_2188.py ZIELORDNER   # zwei Tafeln: 2188-draufsicht-gegner.webp, 2188-draufsicht-held.webp

Je Figur: Form maßstäblich (kapsel_je_art; 1 m ist auf der ganzen Tafel gleich lang), Punkt, Blickpfeil (nach oben),
Sichtkegel sicht_grad (Kopf drehen + kopf_drehen_grad gestrichelt, je Seite die Hälfte), je Nahangriff (angriffe_je_art,
angriffsarten, reichweite_je_figur) Linie oder Bogen bis Vorderkante + Reichweite mit Marke am Trefferpunkt (Anfang oder Ende), Beschriftung Name,
Höhe (hoehe_je_art; Held und Söldner hoehe_volk mit Zahlen), Kits ohne eigene Messung nach kit_wie, Fernangriff mit Schussweite (fern_je_art, schussweite_je). Keine eigene Rechnung
außer der Lage: Mitte der Kapsel = Vorderkante minus halbe Länge minus r (längs) oder minus r (quer, Kreis).
Oben auf jeder Tafel der Commit (git rev-parse --short HEAD), aus dem die Daten stammen.
"""
import json
import math
import re
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import monsterwerte     # 161 Schritt 4a: kennungen aus dem Figurenkatalog

from PIL import Image, ImageDraw, ImageFont

WURZEL = Path(__file__).resolve().parent.parent
WERTE = WURZEL / "tools/sim444/werte.json"
SCHRIFT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
SCHRIFT_FETT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
BREITE = 800          # Bild in px (Haken 108)
SPALTEN = 3
ZELLE_M = 4.8         # Zelle in m, Breite (Krogg Bogen bis ±2,3 m)
ZELLE_H_M = 4.0       # Höhe (Grimmzahn 1,4 m hinter, 2,5 m vor dem Punkt)
PUNKT_M = 2.55        # Punkt der Figur unter der Oberkante der Zelle
TEXT_PX = 104         # Zeilen unter der Zeichnung
FARBEN = [(200, 40, 40), (30, 90, 200), (20, 140, 60)]
SICHT_M = 1.6         # Länge des Sichtkegels in der Zeichnung (nur Bild, keine Regel)


def schrift(px, fett=False):
    return ImageFont.truetype(SCHRIFT_FETT if fett else SCHRIFT, px)


def zahl(x):
    return ("%.2f" % x).rstrip("0").rstrip(".").replace(".", ",")


def rw(a, k, x):
    """Reichweite: gemessen je Figur (reichweite_je_figur), sonst Startwert der Angriffsart."""
    return a.get("reichweite_je_figur", {}).get(k, {}).get(x, a["angriffsarten"][x]["reichweite"])


BRS_KAMPF = WURZEL / "godot/regeln/brs_kampf.gd"
# Prüfer 17:50 (2188.1-Ü5): deutsche Namen aus dem Spiel. Fernangriff ohne eigenen Namen im Spiel: Regelseite 2188, 3
FERN_NAME = {"goblin_archer": "Kurzbogen", "giant_spider_netz": "Netz", "goblin_shaman": "Zauber", "ochre_jelly_saeure": "Säure",
             "wurf": "Wurf"}


FIGUR = WURZEL / "godot/kampf/figur.gd"


def klasse_herkunft(datei):
    m = re.search(r"KLASSE_HERKUNFT := \{(.*?)\}", datei.read_text(encoding="utf-8"))
    return dict(re.findall(r'"([A-Z]+)": "([^"]+)"', m.group(1))) if m else {}


def herkunft(w, kl, wa):
    """Prüfer 18:20, Chef 19:58 (2188.1-Ü10): Name je Figur nach Waffe aus werte.json welt.start (erste Ausrüstung = Waffe);
    passen mehrere Herkünfte zur Waffe, die der Klasse (KLASSE_HERKUNFT in brs_kampf.gd oder figur.gd)."""
    kand = [h for h, st in w["welt"]["start"].items() if st and st[0] == wa]
    klasse = {klasse_herkunft(BRS_KAMPF).get(kl), klasse_herkunft(FIGUR).get(kl)}
    passt = [h for h in kand if h in klasse]
    return (passt or kand or [kl])[0]


def waffe_de(wa):
    # 161 Schritt 1: Name der Grundform aus dem Gegenstandskatalog
    gg = json.loads((WURZEL / "tools/gegenstaende/gegenstaende.json").read_text(encoding="utf-8"))["gegenstaende"]
    return next((g["name"]["de"] for g in gg if g["id"] == wa and g.get("form")), wa)


def fern_de(fe):
    return FERN_NAME.get(fe) or waffe_de(fe)


def name(k, w):
    if k.startswith(("held:", "soeldner:")):
        wer, kl, wa = k.split(":")
        return "%s %s" % ("Held" if wer == "held" else "Söldner", herkunft(w, kl, wa))
    art, _, kit = k.partition(":")
    de = next((t.get("de") for t in w["kennungen"].values() if isinstance(t, dict) and t.get("art") == art), art)
    return de + (" (Kit %s)" % kit if kit else "")


def zelle(d, ox, oy, zp, k, w, z_px):
    """Zeichnet Figur k in die Zelle mit linker oberer Ecke (ox, oy); zp = px je m."""
    a = w["arena"]
    wie = a.get("kit_wie", {}).get(k, k)       # Kit ohne eigene Messung: Form und Höhe wie diese Figur
    f = a["kapsel_je_art"][wie]
    held = k.startswith(("held:", "soeldner:"))
    # Punkt der Figur: Mitte der Zelle waagrecht, senkrecht so, dass vorn Platz für 2 m bleibt
    px, py = ox + z_px / 2, oy + PUNKT_M * zp

    def P(x, y):                 # Ebene (m; y nach vorn = Blick) -> Bild
        return px + x * zp, py - y * zp

    # Sichtkegel
    s = a["sicht_grad"] / 2.0
    kd = a["kopf_drehen_grad"] / 2.0
    box = [px - SICHT_M * zp, py - SICHT_M * zp, px + SICHT_M * zp, py + SICHT_M * zp]
    d.pieslice(box, -90 - s, -90 + s, fill=(236, 232, 214))
    for v, b in ((-90 - s - kd, -90 - s), (-90 + s, -90 + s + kd)):
        for t in range(int(v), int(b), 6):
            d.arc(box, t, min(t + 3, b), fill=(150, 140, 110), width=2)
    for wi in (-s, s, -s - kd, s + kd):
        ex, ey = P(SICHT_M * math.sin(math.radians(wi)), SICHT_M * math.cos(math.radians(wi)))
        if abs(wi) <= s:
            d.line([P(0, 0), (ex, ey)], fill=(190, 180, 150), width=1)
    # Form
    r, l, ach, vorn = f["r"], f["laenge"], f["achse"], f["vorn"]
    if ach == "laengs":
        cy = vorn - l / 2 - r
        a0, a1 = P(-r, cy + l / 2 + r), P(r, cy - l / 2 - r)
        d.rounded_rectangle([a0[0], a0[1], a1[0], a1[1]], radius=r * zp, fill=(175, 175, 175), outline=(20, 20, 20), width=2)
    elif ach == "quer":
        cy = vorn - r
        a0, a1 = P(-l / 2 - r, cy + r), P(l / 2 + r, cy - r)
        d.rounded_rectangle([a0[0], a0[1], a1[0], a1[1]], radius=r * zp, fill=(175, 175, 175), outline=(20, 20, 20), width=2)
    else:
        a0, a1 = P(-r, r), P(r, -r)
        d.ellipse([a0[0], a0[1], a1[0], a1[1]], fill=(175, 175, 175), outline=(20, 20, 20), width=2)
    # Vorderkante
    d.line([P(-0.15, vorn), P(0.15, vorn)], fill=(0, 0, 0), width=2)
    # Angriffe
    for i, x in enumerate(a["angriffe_je_art"].get(k, [])):
        e = a["angriffsarten"][x]
        c = FARBEN[i % len(FARBEN)]
        rr = vorn + rw(a, k, x)
        if e["form"] == "linie":
            d.line([P(0.06 * i, vorn), P(0.06 * i, rr)], fill=c, width=4)
            mx, my = P(0.06 * i, rr)
            d.line([(mx - 9, my), (mx + 9, my)], fill=c, width=4)
            continue
        else:
            bx = [px - rr * zp, py - rr * zp, px + rr * zp, py + rr * zp]
            d.arc(bx, -90 + e["von"], -90 + e["bis"], fill=c, width=4)
            wt = e["von"] if e["treffer"] == "anfang" else e["bis"]
            mx, my = P(rr * math.sin(math.radians(wt)), rr * math.cos(math.radians(wt)))
            for wi in (e["von"], e["bis"]):
                d.line([P(vorn * math.sin(math.radians(wi)), vorn * math.cos(math.radians(wi))),
                        P(rr * math.sin(math.radians(wi)), rr * math.cos(math.radians(wi)))], fill=c, width=1)
        d.ellipse([mx - 6, my - 6, mx + 6, my + 6], fill=c, outline=(0, 0, 0))
    # Punkt und Blickpfeil
    d.ellipse([px - 4, py - 4, px + 4, py + 4], fill=(0, 0, 0))
    tip = P(0, max(vorn, 0.3) + 0.25)
    d.line([(px, py), tip], fill=(0, 0, 0), width=2)
    d.polygon([tip, (tip[0] - 6, tip[1] + 10), (tip[0] + 6, tip[1] + 10)], fill=(0, 0, 0))
    # Text
    ty = oy + round(ZELLE_H_M * zp) + 2
    d.text((ox + 4, ty), name(k, w), fill=(0, 0, 0), font=schrift(15, True))
    fe = a.get("fern_je_art", {}).get(k)
    fern = "Fern %s %s m" % (fern_de(fe), zahl(a["schussweite_je"][fe])) if fe else "Fern –"
    if held:
        hv = list(a["hoehe_volk"].items())
        d.text((ox + 4, ty + 18), "Waffe %s · %s" % (waffe_de(k.split(":")[2]), fern), fill=(0, 0, 0), font=schrift(12))
        zl = ["Höhe " + " · ".join("%s %s" % (v, zahl(h)) for v, h in hv[:2]),
              " · ".join("%s %s" % (v, zahl(h)) for v, h in hv[2:4]),
              " · ".join("%s %s" % (v, zahl(h)) for v, h in hv[4:]) + " m · Frau × %s" % zahl(a["frau_faktor"])]
        for j, z in enumerate(zl):
            d.text((ox + 4, ty + 34 + 14 * j), z, fill=(0, 0, 0), font=schrift(11))
        ty += 44
    else:
        hoch = a.get("hoehe_je_art", {})
        hoehe = "Höhe %s m" % zahl(hoch[wie]) if wie in hoch else "Höhe –"
        d.text((ox + 4, ty + 18), "%s · %s" % (hoehe, fern), fill=(0, 0, 0), font=schrift(12))
    al = []
    for i, x in enumerate(a["angriffe_je_art"].get(k, [])):
        e = a["angriffsarten"][x]
        fo = "Linie" if e["form"] == "linie" else "Bogen %+d° bis %+d°, Treffer %s" % (e["von"], e["bis"], "Anfang" if e["treffer"] == "anfang" else "Ende")
        al.append((FARBEN[i % len(FARBEN)], "%s %s m" % (x, zahl(rw(a, k, x))), "  " + fo.replace("-", "−")))
    for j, (c, t1, t2) in enumerate(al):
        d.text((ox + 4, ty + 34 + 32 * j), t1, fill=c, font=schrift(12, True))
        d.text((ox + 4, ty + 50 + 32 * j), t2, fill=c, font=schrift(12))
    if not al:
        d.text((ox + 4, ty + 34), "kein Nahangriff", fill=(0, 0, 0), font=schrift(12))


def tafel(keys, w, titel, ziel, commit):
    z_px = BREITE // SPALTEN
    zp = z_px / ZELLE_M
    zeilen = math.ceil(len(keys) / SPALTEN)
    kopf = 92
    zh = round(ZELLE_H_M * zp) + TEXT_PX + (44 if keys[0].startswith(("held:", "soeldner:")) else 0)
    h = kopf + zeilen * zh
    im = Image.new("RGB", (BREITE, h), (250, 248, 242))
    d = ImageDraw.Draw(im)
    d.text((8, 6), "%s · Commit %s" % (titel, commit), fill=(0, 0, 0), font=schrift(18, True))
    d.text((8, 30), "Draufsicht, Blick nach oben, 1 m = %d px (Balken). Grau: Form; Strich: Vorderkante; hell: Sichtfeld %d°, "
           % (round(zp), w["arena"]["sicht_grad"]), fill=(0, 0, 0), font=schrift(12))
    d.text((8, 46), "gestrichelt: Kopf drehen +%d° (je Seite die Hälfte). Farbe: Angriff bis Vorderkante + Reichweite."
           % w["arena"]["kopf_drehen_grad"], fill=(0, 0, 0), font=schrift(12))
    d.line([(8, 72), (8 + zp, 72)], fill=(0, 0, 0), width=4)
    d.text((14 + zp, 63), "1 m   Linie: Querstrich = Ende der Reichweite, trifft das erste Ziel. Bogen: Punkt = Trefferwinkel (Anfang oder Ende).", fill=(0, 0, 0), font=schrift(12))
    for i, k in enumerate(keys):
        ox = (i % SPALTEN) * z_px
        oy = kopf + (i // SPALTEN) * zh
        d.rectangle([ox, oy, ox + z_px - 1, oy + zh - 1], outline=(200, 195, 180))
        zelle(d, ox, oy, zp, k, w, z_px)
    p = Path(ziel)
    im.quantize(48).save(p, "WEBP", lossless=True, method=6)
    print("TAFEL %s %d Figuren %dx%d px %d KB" % (p, len(keys), BREITE, h, p.stat().st_size // 1024))


def main(argv):
    ziel = Path(argv[0]) if argv else WURZEL / "docs/chefsache/bilder/2026-12"
    ziel.mkdir(parents=True, exist_ok=True)
    w = monsterwerte.fuelle(json.loads(WERTE.read_text(encoding="utf-8")))
    commit = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=WURZEL, capture_output=True, text=True).stdout.strip()
    kap = w["arena"]["kapsel_je_art"]
    held = sorted(k for k in kap if k.startswith(("held:", "soeldner:")))
    gegner = sorted([k for k in kap if k not in held] + list(w["arena"].get("kit_wie", {})))
    tafel(gegner, w, "2188.1 Gegner Kapitel 1", ziel / "2188-draufsicht-gegner.webp", commit)
    tafel(held, w, "2188.1 Held und Söldner je Waffe", ziel / "2188-draufsicht-held.webp", commit)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
