#!/usr/bin/env python3
"""2170 Stufe 1 (5 d): Blatt in Handygröße (1080 x 2340), je Art von oben: Kapsel (grau), Ring nah (Kapsel + Reichweite, gold),
Ring mittel (Kapsel + Reichweite + Weg je Zug mit allen Kerben außer einer, rot); Zahlen nur aus werte.json „arena“ (2170).
Blick nach oben. Maßstab je Zelle, Balken 1 m. Aufruf: python3 tools/sim444/abstand_2170_bild.py <png> <commit>"""
import json, math, os, sys
from PIL import Image, ImageDraw, ImageFont

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HIER, ".."))
import monsterwerte     # 161 Schritt 4a: monster aus dem Figurenkatalog
W = monsterwerte.fuelle(json.load(open(os.path.join(HIER, "werte.json"), encoding="utf-8")))
A = W["arena"]
TG = W["kerbe"]["tempo_gegner"]
F = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FB = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"


def stadion(d, cx, cy, halb, r, quer, px, farbe, breite):
    # zwei Halbkreise um die Enden der Strecke, geschlossen (Kapsel mit Halbmesser r)
    pts = []
    for ende, a0 in ((halb, -90), (-halb, 90)):
        for i in range(37):
            a = math.radians(a0 + 5 * i)
            pts.append((ende + math.cos(a) * r, math.sin(a) * r))
    pts.append(pts[0])
    d.line([(cx + (x if quer else y) * px, cy + (y if quer else -x) * px) for x, y in pts], fill=farbe, width=breite, joint="curve")


def main(png, commit):
    breit, hoch = 1080, 2340
    img = Image.new("RGB", (breit, hoch), (18, 16, 14))
    d = ImageDraw.Draw(img)
    f0, f1, f2 = ImageFont.truetype(FB, 32), ImageFont.truetype(FB, 21), ImageFont.truetype(F, 17)
    s, k = A["schritt_m"], A["kerbe_weg_schritte"]
    d.text((24, 18), f"2170 Abstände je Art von oben · Commit {commit}", font=f0, fill=(230, 200, 120))
    d.text((24, 62), f"grau Kapsel · gold nah · rot mittel (frei + Kerben außer einer, je Kerbe {k} Schritte) · Schritt {s:.2f} m", font=f2, fill=(200, 200, 200))
    # Kerben je Art nach DESIGN-GLUT.md Regel 15 (Z. 67: „Gewöhnliche Gegner 2 Kerben, Bosse 3“), Held 3 (werte.json kerbe held/gegner/boss);
    # Boss = monster rolle (Figurenkatalog 161) „boss“. Große Schläge (Regel 9) ändern den Weg nicht.
    gl = W["kerbe"]
    held_w = {"longsword": "Langschwert", "quarterstaff": "Stab", "dagger": "Dolch"}
    zellen = []
    for art, kp in A["kapsel_je_art"].items():
        if ":" in art and art.split(":")[0] in ("held", "soeldner"):
            t = art.split(":")
            if t[0] != "held" or t[2] not in held_w or (t[2] == "quarterstaff" and t[1] != "WIZARD") or (t[2] == "dagger" and t[1] != "ROGUE"):
                continue
            rw = A["reichweite_je_angriff"][art]["Hieb"]["treffer"]
            tempo, kerben, name = "normal", gl["held"], "Held " + held_w[t[2]]
        else:
            basis = art.split(":")[0]
            boss = "boss" in W["monster"][basis].get("rolle", [])
            a = A["reichweite_je_angriff"].get(art, {})
            hn = next((h for h in ("Biss", "Hauer", "Hieb") if h in a), None)
            rw = None if hn is None else a[hn].get("treffer", a[hn].get("stand"))
            tempo, kerben, name = TG.get(basis, "normal"), gl["boss" if boss else "gegner"], art + (" (Boss)" if boss else "")
        zellen.append((name, kp, rw, tempo, kerben))
    sp, ze = 5, 5
    cw, ch = breit // sp, (hoch - 110) // ze
    for i, (name, kp, rw, tempo, kerben) in enumerate(zellen):
        x0, y0 = (i % sp) * cw, 110 + (i // sp) * ch
        d.rectangle((x0 + 4, y0 + 4, x0 + cw - 4, y0 + ch - 4), outline=(60, 55, 50))
        r, halb, quer = kp["r"], kp["laenge"] / 2, kp["achse"] == "quer"
        nah = max(0.0, rw or 0.0)
        weg = (A["weg_je_zug_schritte"][tempo] + (kerben - 1) * k) * s
        aussen = r + halb + nah + weg
        px = min(cw, ch - 120) * 0.46 / aussen
        cx, cy = x0 + cw / 2, y0 + 80 + (ch - 120) / 2
        stadion(d, cx, cy, halb, r + nah + weg, quer, px, (190, 50, 40), 3)
        stadion(d, cx, cy, halb, r + nah, quer, px, (230, 190, 80), 3)
        stadion(d, cx, cy, halb, r, quer, px, (170, 170, 170), 2)
        d.line([(cx, cy), (cx, cy - (r + (0 if quer else halb)) * px)], fill=(170, 170, 170), width=2)     # Blick
        fn = f1 if d.textlength(name, font=f1) < cw - 24 else ImageFont.truetype(FB, 16)
        d.text((x0 + 12, y0 + 10), name, font=fn, fill=(235, 235, 235))
        d.text((x0 + 12, y0 + 36), f"{tempo} · Kerben {kerben}", font=f2, fill=(200, 200, 200))
        d.text((x0 + 12, y0 + 56), f"nah {'–' if rw is None else f'{rw:.2f}'} m", font=f2, fill=(230, 190, 80))
        d.text((x0 + 12, y0 + ch - 30), f"mittel +{weg:.1f} m", font=f2, fill=(190, 50, 40))
        bx = x0 + cw - 52 - px
        bx = x0 + cw - 12 - px
        d.line([(bx, y0 + ch - 44), (bx + px, y0 + ch - 44)], fill=(200, 200, 200), width=3)
        d.text((bx - 36, y0 + ch - 54), "1 m", font=f2, fill=(200, 200, 200))
    img.save(png)
    print(f"{png}: {len(zellen)} Zellen")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
