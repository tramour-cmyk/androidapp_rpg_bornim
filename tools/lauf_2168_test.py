#!/usr/bin/env python3
"""2168 (Auftrag Sokrates 01.12., 11:01; Fund Disponent 10:38): Startsperre und Obergrenze zählen nur Fachkräfte, deren Sitzung
wirklich läuft (Sitzungsliste), keine Vorschläge, keine Leitung. Fall 10:36: Startsperre „Kampf 2154 Margit, Arbeitsplaner 1709 Nils“
ohne Sitzung hielt Platz 2 bis 10:57 frei; „Start Alter Ego, Kampf“ (10:24) las lauf.py als Rolle „Alter“ und zählte sie als Fachkraft."""
import datetime, os, sys, tempfile
H = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, H)
sys.argv = [sys.argv[0]]
import lauf, guthaben

fehler = 0
def pruefe(ok, was):
    global fehler
    if not ok:
        fehler += 1
        print("FEHLER", was)

PROTOKOLL = """## Protokoll
- 10:24 01.12.: Startsperre 10:24 Start Alter Ego, Kampf (lauf.py, Alter Ego Neustart Chef 10:23, Kampf 2157 Fenja)
- 10:25 01.12.: Startsperre 10:25 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2157 Erik)
- 10:36 01.12.: Startsperre 10:36 Start Kampf, Arbeitsplaner (lauf.py, Kampf 2154 Margit, Arbeitsplaner 1709 Nils)
- 10:37 01.12.: Startsperre 10:37 Start Wache (lauf.py)
"""
d = tempfile.mkdtemp()
open(os.path.join(d, "ARBEIT-BETRIEB.md"), "w", encoding="utf-8").write(PROTOKOLL)
lauf.DOCS = d
lauf.JETZT = datetime.datetime(2026, 12, 1, 10, 40, tzinfo=lauf.BERLIN)
J = lauf.JETZT

# Sitzungsliste 10:40: Fenja (Kampf 2157) und Alter Ego laufen; Margit (2154) und Nils (1709) wurden nie gestartet
def utc(h, m): return J.replace(hour=h, minute=m).astimezone(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
sp = os.path.join(d, "s.txt")
open(sp, "w", encoding="utf-8").write(
    "session_01 | working | %s | Kampf – 2157: Glut | - | %s | \n" % (utc(10, 39), utc(10, 25)) +
    "session_02 | working | %s | Alter Ego – Supervisor (01.12.) | - | %s | \n" % (utc(10, 39), utc(10, 24)) +
    "session_03 | working | %s | Arbeitsplaner – 2157: Auftrag | - | %s | \n" % (utc(10, 39), utc(10, 25)) +
    "# has_more: nein\n")

# 1. Leitung: „Start Alter Ego, Kampf“ ergibt die Rolle „Alter Ego“, nicht „Alter“
m = lauf.startmarken()
pruefe("Alter Ego" in m and "Alter" not in m, "Alter Ego als „Alter“ gelesen: %s" % sorted(m))

# 2. Fachkraft-Sperren (mit Rufnamen) sperren die Rolle nicht; Sperren ohne Rufnamen (Leitung, Wache) bleiben
try:
    weg = lauf.marken_fach_weg(m)
    pruefe("Kampf" not in m and "Arbeitsplaner" not in m, "Vorschlag sperrt die Rolle: %s" % sorted(m))
    pruefe("Wache" in m and "Alter Ego" in m, "Sperre ohne Rufnamen fehlt: %s" % sorted(m))
    pruefe(sorted(weg) == ["Arbeitsplaner", "Kampf"], "weg: %s" % weg)
except AttributeError as e:
    pruefe(False, "marken_fach_weg fehlt: %s" % e)

# 3. Obergrenze 2 (Chef 08:04): nur Fenja läuft, Platz 2 frei, Kampf darf starten
O = "- **2168 Laufsperre** (01.12., 08:04, Chef an Sokrates: „x“) → **Laufsperre: höchstens zwei Fachkräfte zugleich, spätestens 28.12., 20:00**\n"
b = guthaben.Bremse(J, "", archiv=O, protokoll=[], laufend=None)
pruefe(b.ober and b.ober["n"] == 2, "Obergrenze 2 nicht gelesen: %s" % b.ober)
m = lauf.startmarken()
if hasattr(lauf, "marken_fach_weg"): lauf.marken_fach_weg(m)
lauf.laufend_setzen(b, lauf.sitzungen_lesen([sp]), m, fertig=set())
pruefe(b.laufend == 1, "laufend %s statt 1 (nur Fenja): %s" % (b.laufend, b.namen))
zeile = {"nr": "2154", "bereich": "E Kampf", "eilt": True, "titel": "x", "stand": "startbar"}
pruefe(not b.ober_grund("Kampf", zeile), "Kampf 2154 angehalten: %s" % b.ober_grund("Kampf", zeile))

print("lauf_2168_test: %s" % ("gut" if not fehler else "%d Fehler" % fehler))
sys.exit(1 if fehler else 0)
