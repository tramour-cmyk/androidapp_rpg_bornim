#!/usr/bin/env python3
"""lauf.py --kosten <Vorgang> <USD> <Sitzung> bucht in docs/KOSTEN-GEBUCHT.tsv, ohne eine andere Zeile zu verändern (Fund 28.12.: Zeilen
mit Bereich gingen beim Schreiben verloren). Läuft an einer Kopie der echten Datei. Aufruf: python3 tools/lauf_kosten_test.py"""
import os
import shutil
import sys
import tempfile

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import kostenbericht  # noqa: E402,F401  (setzt unter Windows die Zeitzonendaten)
import lauf  # noqa: E402

ECHT = os.path.join(HIER, "..", "docs", "KOSTEN-GEBUCHT.tsv")
fehler = 0


def pruefe(name, ist, soll):
    global fehler
    if ist != soll:
        fehler += 1
        print(f"ROT {name}: {ist!r} statt {soll!r}")


def buche(zeilen, usd, sid):
    """Zeilen in eine Kopie schreiben, buchen; zurück: Zeilen danach und der auf den Vorgang gebuchte Betrag"""
    auf_vorgang = []
    alt = lauf.DOCS, lauf._buchen
    with tempfile.TemporaryDirectory() as d:
        ziel = os.path.join(d, "KOSTEN-GEBUCHT.tsv")
        if zeilen is None:
            shutil.copy(ECHT, ziel)
        else:
            open(ziel, "w", encoding="utf-8", newline="\n").write("".join(z + "\n" for z in zeilen))
        lauf.DOCS, lauf._buchen = d, lambda nr, usd: auf_vorgang.append(usd)
        try:
            lauf.kosten_addieren("Betrieb", usd, sid)
        finally:
            lauf.DOCS, lauf._buchen = alt
        roh = open(ziel, "rb").read()
    pruefe("Zeilenende LF", b"\r" in roh, False)
    return roh.decode("utf-8").splitlines(), auf_vorgang


echt = open(ECHT, encoding="utf-8").read().splitlines()
neu, _ = buche(None, 1.5, "session_probe")
pruefe("echte Datei: verlorene Zeilen", len([z for z in echt if z not in neu]), 0)
pruefe("echte Datei: Reihenfolge gleich, nur die neue Zeile dazu", neu == echt + ["session_probe\t1.50"], True)

klein = ["session_b\t2.00", "session_a\t10.00\tE Kampf\t2026-12-22=10.00", "session_c\t3,00\tQ QS"]
neu, vorgang = buche(klein, 12, "session_a")
pruefe("vorhandene Sitzung: Betrag ersetzt, Bereich und Tage bleiben", neu, [klein[0], "session_a\t12.00\tE Kampf\t2026-12-22=10.00", klein[2]])
pruefe("vorhandene Sitzung: nur die Differenz auf den Vorgang", vorgang, [2.0])
pruefe("nichts Neues: Datei unverändert", buche(klein, 3, "session_c"), (klein, []))

print("lauf_kosten_test: " + ("grün" if not fehler else f"{fehler} Fehler"))
sys.exit(1 if fehler else 0)
