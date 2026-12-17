"""161 Schritt 4a: Monsterwerte nur im Figurenkatalog (Handquelle tools/figuren/figuren.json, je Kennung).

Die Handquelle trägt „werte“ (Werte je Kennung, früher werte.json „monster“ je Art), „kennungen“ (Art, Name, Gruppe, Karte)
und „monsterregeln“ (Sonder, Typ, Gift, Immun). fuelle(w) baut daraus die drei Blöcke in der alten Form zurück in ein geladenes
werte.json (monster nach Art-Name über kennungen.art), damit alle Leser (Simulation, Werkzeuge) unverändert bleiben. Das Spiel
macht dasselbe in godot/regeln/brs.gd lade() aus daten/figuren.json „monsterwerte“ (tools/figuren.py --katalog).
"""
import json
from pathlib import Path

QUELLE = Path(__file__).resolve().parent / "figuren" / "figuren.json"
BLOECKE = ("monster", "kennungen", "monsterregeln")


def bloecke(q=None):
    """Die drei Blöcke in der Form von werte.json aus der Handquelle [q] (geladen) oder der Datei."""
    if q is None:
        q = json.loads(QUELLE.read_text(encoding="utf-8"))
    ken = q["kennungen"]
    monster = {(k if k.startswith("_") else ken[k]["art"]): v for k, v in q["werte"].items()}
    return {"monster": monster, "kennungen": ken, "monsterregeln": q["monsterregeln"]}


def fuelle(w, q=None):
    """Trägt die drei Blöcke in das geladene werte.json [w] ein (nur, wo sie fehlen); gibt w zurück."""
    for n, v in bloecke(q).items():
        w.setdefault(n, v)
    return w
