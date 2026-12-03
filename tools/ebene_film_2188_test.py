#!/usr/bin/env python3
"""Test zu tools/ebene_film_2188.py (2188.3): Ausgabe lesen, Seed nach der Regel wählen, jedes Bild aus seiner Zeile, rote
Markierung genau bei MARS-Treffer, dessen Urteil der Ebene (ebene=… in der MARS-Zeile) nicht ja ist, Zahl der roten gleich der
Zahl des Laufs, fehlender Kampf bricht ab. Aufruf: python3 tools/ebene_film_2188_test.py"""
import os
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ebene_film_2188 as film  # noqa: E402
from PIL import ImageFont  # noqa: E402

FIG = "modell=Wolf seite=FOES r=0.46 laenge=1.06 achse=laengs vorn=1.19 reich=0.40 form=linie von=0 bis=0"
HELD = "modell=held:FIGHTER:longsword seite=PARTY r=0.30 laenge=0.00 achse=kreis vorn=0.30 reich=1.10 form=linie von=0 bis=0"
ROT = (210, 30, 30)


def kampf(sd, flucht, urteil, wartet=False):
    z = ["KAMPF schluessel=WOLVES seed=%d name=Wolfsrudel ausgang=WON" % sd,
         "EBENE fall=kampf handlung=start figur=hero name=Ansgar x=-2.40 y=0.35 blick=0 " + HELD,
         "EBENE fall=kampf handlung=start figur=wolf1 name=Wolf_1 x=1.40 y=0.00 blick=180 " + FIG,
         "EBENE fall=kampf handlung=heranruecken figur=wolf1 name=Wolf_1 x=0.70 y=0.10 blick=180 " + FIG,
         "EBENE fall=kampf handlung=lage figur=wolf1 name=Wolf_1 x=0.70 y=0.10 blick=180 %s ziel=hero treffer=%s luecke=1.00" % (
             FIG, "ja" if urteil == "ja" else "nein"),
         "MARS runde=1 figur=wolf1 ziel=hero tat=- wurf=ja schaden=3 leben=hero:34/37,wolf1:29/29 ebene=" + urteil]
    if wartet:
        z.append("EBENE fall=kampf handlung=wartet figur=wolf1 name=Wolf_1 x=0.70 y=0.10 blick=180 " + FIG)
    if flucht:
        z += ["EBENE fall=kampf handlung=flucht figur=wolf1 name=Wolf_1 x=3.00 y=0.10 blick=0 " + FIG,
              "EBENE fall=kampf handlung=fort figur=wolf1 name=Wolf_1 x=5.50 y=0.10 blick=0 " + FIG]
    return z + ["ENDE schluessel=WOLVES seed=%d" % sd]


def hat_rot(bild):
    return any(bild.getpixel((x, y))[:3] == ROT for x in range(0, 720, 2) for y in range(60, 700, 2))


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
        f.write("\n".join(["COMMIT abc"] + kampf(1, False, "nein") + kampf(2, True, "ja") + kampf(3, True, "nein:keine_schussweite")
                          + kampf(4, False, "ja", wartet=True) + kampf(5, False, "ja")
                          + ["FILM2188 5 Kämpfe, Treffer MARS 5, davon Ebene trifft 3, MARS ohne Ebene 2, Fluchten 2, 0 Verstöße"]) + "\n")
    ks = film.kaempfe(p)
    ok(sorted(ks) == [("WOLVES", s) for s in range(1, 6)], "fünf Kämpfe gelesen: %s" % sorted(ks))
    sd, regel = film.waehle(ks, "WOLVES")
    ok(sd == 2 and "Flucht" in regel, "Regel: kleinster Seed mit Heranrücken, Angriff und Flucht ist 2, nicht %d (%s)" % (sd, regel))
    ohne = {k: v for k, v in ks.items() if k[1] in (1, 4, 5)}
    sd, regel = film.waehle(ohne, "WOLVES")
    ok(sd == 4 and "wartet" in regel, "ohne Flucht: Seed 4 hat mit wartet die meisten Arten, nicht %d (%s)" % (sd, regel))
    kopf, n_rot, soll = film.zaehlung(p, ks)
    ok((n_rot, soll, kopf.get("COMMIT")) == (2, 2, "COMMIT abc"), "rote Treffer 2 = Lauf 2, Commit: %s %s %s" % (n_rot, soll, kopf))
    f = ImageFont.load_default()
    bs = film.bilder(ks[("WOLVES", 1)], "WOLVES", 1, "abc", f, f, f)
    zeilen = [nr for _, nr in bs]
    ok(zeilen == [5, 7], "je Schritt und Angriff ein Bild mit seiner Zeile: %s" % zeilen)
    ok(hat_rot(bs[-1][0]), "MARS trifft, Ebene trifft nicht: rote Linie im Bild")
    bs3 = film.bilder(ks[("WOLVES", 3)], "WOLVES", 3, "abc", f, f, f)
    ok(hat_rot(bs3[1][0]), "MARS trifft, Zauber ohne Schussweite: rote Linie im Bild")
    bs2 = film.bilder(ks[("WOLVES", 2)], "WOLVES", 2, "abc", f, f, f)
    ok(not hat_rot(bs2[1][0]), "MARS und Ebene treffen: keine rote Linie")
    try:
        film.bilder(ks[("GOBLINS", 1)], "GOBLINS", 1, "abc", f, f, f)
        ok(False, "fehlender Kampf bricht nicht ab")
    except KeyError:
        pass
    print("EBENEFILM2188TEST %d Fehler" % fehler)
    sys.exit(1 if fehler else 0)


if __name__ == "__main__":
    main()
