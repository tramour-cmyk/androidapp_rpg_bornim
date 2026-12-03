#!/usr/bin/env python3
"""Test zu tools/ebene_film_2188.py (2188.3): Ausgabe lesen, Seed nach der Regel wählen, jedes Bild aus seiner Zeile, rote
Markierung nur bei MARS-Treffer ohne Ebene-Treffer, fehlender Kampf bricht ab. Aufruf: python3 tools/ebene_film_2188_test.py"""
import os
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ebene_film_2188 as film  # noqa: E402
from PIL import ImageFont  # noqa: E402

FIG = "modell=Wolf seite=FOES r=0.46 laenge=1.06 achse=laengs vorn=1.19 reich=0.40 form=linie von=0 bis=0"
HELD = "modell=held:FIGHTER:longsword seite=PARTY r=0.30 laenge=0.00 achse=kreis vorn=0.30 reich=1.10 form=linie von=0 bis=0"


def kampf(sd, flucht, ebene_trifft):
    z = ["KAMPF schluessel=WOLVES seed=%d name=Wolfsrudel ausgang=WON" % sd,
         "EBENE fall=kampf handlung=start figur=hero name=Ansgar x=-2.40 y=0.35 blick=0 " + HELD,
         "EBENE fall=kampf handlung=start figur=wolf1 name=Wolf_1 x=1.40 y=0.00 blick=180 " + FIG,
         "EBENE fall=kampf handlung=heranruecken figur=wolf1 name=Wolf_1 x=0.70 y=0.10 blick=180 " + FIG,
         "EBENE fall=kampf handlung=lage figur=wolf1 name=Wolf_1 x=0.70 y=0.10 blick=180 %s ziel=hero treffer=%s luecke=1.00" % (
             FIG, "ja" if ebene_trifft else "nein"),
         "MARS runde=1 figur=wolf1 ziel=hero tat=- wurf=ja schaden=3 leben=hero:34/37,wolf1:29/29"]
    if flucht:
        z += ["EBENE fall=kampf handlung=flucht figur=wolf1 name=Wolf_1 x=3.00 y=0.10 blick=0 " + FIG,
              "EBENE fall=kampf handlung=fort figur=wolf1 name=Wolf_1 x=5.50 y=0.10 blick=0 " + FIG]
    return z + ["ENDE schluessel=WOLVES seed=%d" % sd]


def main():
    fehler = 0

    def ok(b, was):
        nonlocal fehler
        if not b:
            fehler += 1
            print("FALSCH " + was)

    d = tempfile.mkdtemp()
    p = os.path.join(d, "a.txt")
    with open(p, "w", encoding="utf-8") as f:
        f.write("\n".join(kampf(1, False, False) + kampf(2, True, True) + kampf(3, True, False)) + "\n")
    ks = film.kaempfe(p)
    ok(sorted(ks) == [("WOLVES", 1), ("WOLVES", 2), ("WOLVES", 3)], "drei Kämpfe gelesen: %s" % sorted(ks))
    sd, regel = film.waehle(ks, "WOLVES")
    ok(sd == 2 and "Flucht" in regel, "Regel: kleinster Seed mit Heranrücken, Angriff und Flucht ist 2, nicht %d (%s)" % (sd, regel))
    f = ImageFont.load_default()
    bs = film.bilder(ks[("WOLVES", 1)], "WOLVES", 1, "abc", f, f, f)
    zeilen = [nr for _, nr in bs]
    ok(zeilen == [4, 6], "je Schritt und Angriff ein Bild mit seiner Zeile: %s" % zeilen)
    rot = bs[-1][0].getpixel((0, 0)) is not None and any(
        bs[-1][0].getpixel((x, y))[:3] == (210, 30, 30) for x in range(0, 720, 2) for y in range(60, 700, 2))
    ok(rot, "MARS trifft, Ebene trifft nicht: rote Linie im Bild")
    bs2 = film.bilder(ks[("WOLVES", 2)], "WOLVES", 2, "abc", f, f, f)
    rot2 = any(bs2[1][0].getpixel((x, y))[:3] == (210, 30, 30) for x in range(0, 720, 2) for y in range(60, 700, 2))
    ok(not rot2, "MARS und Ebene treffen: keine rote Linie")
    try:
        film.bilder(ks[("GOBLINS", 1)], "GOBLINS", 1, "abc", f, f, f)
        ok(False, "fehlender Kampf bricht nicht ab")
    except KeyError:
        pass
    print("EBENEFILM2188TEST %d Fehler" % fehler)
    sys.exit(1 if fehler else 0)


if __name__ == "__main__":
    main()
