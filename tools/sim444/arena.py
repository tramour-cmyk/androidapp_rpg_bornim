#!/usr/bin/env python3
"""2170 Stufe 2 (Abstände A, Chef 01.12., 11:42; DESIGN-GEGNER.md 1 Punkte 1–8): die eine Ableitung von nah, mittel, fern und
gebunden. Dieselbe Rechnung steht in godot/regeln/arena.gd (abstand, wort, luecke_kapsel); godot/tests/abstand_2170_code.gd vergleicht
beide Zeile für Zeile mit der Ausgabe von `abstand_2170.py --paare`. Alle Zahlen aus werte.json „arena“, keine im Code.

  - Sicht: gemessen wird aus Sicht der Figur am Zug (Punkt 1), nur ihre eigene Reichweite zählt.
  - Lücke: Abstand der zwei Kapseln (Punkt 8), jede zum anderen gewandt.
  - nah: Lücke höchstens Reichweite des eigenen Hauptangriffs (Biss, Hauer, Hieb; unter 0 zählt 0; ohne Nahangriff nie nah).
  - mittel: Lücke höchstens Reichweite + Weg je Zug in Schritten × Schrittlänge; mit Kerben (Schalter „an“) je Kerbe außer einer
    „kerbe_weg_schritte“ dazu; gebunden: kein Weg, also nie mittel.
  - fern: darüber. Schussweite null: fern ohne Grenze (Frage 2170 b).
"""
import statistics

GLEICH = 0.001     # Rechengenauigkeit, keine Spielzahl
HAUPT = ["Biss", "Hauer", "Hieb"]


def _kits(A, tab, key):
    t = A[tab]
    if key in t:
        return [t[key]]
    return [t[k] for k in sorted(t) if k.startswith(key + ":")]


def kapsel(A, key):
    """Kapsel des Modells; eine Art mit Kits (Skelett, Wiedergänger) ohne Kit: Median je Maß über die Kits."""
    ks = _kits(A, "kapsel_je_art", key)
    if not ks:
        return None
    return {"r": statistics.median(k["r"] for k in ks), "laenge": statistics.median(k["laenge"] for k in ks),
            "achse": ks[0]["achse"], "vorn": statistics.median(k["vorn"] for k in ks)}


def reichweite(A, key, wert=None):
    """Reichweite des Hauptangriffs vor der eigenen Vorderkante. [wert] „treffer“ oder „stand“ (Schalter reichweite_wert, Frage 2170 f);
    fehlt der Wert, gilt der andere (Spinne, Egel ohne Kopfknochen nur „stand“; Held ohne „stand“). None: kein Nahangriff."""
    wert = wert or A.get("reichweite_wert", "treffer")
    anders = "stand" if wert == "treffer" else "treffer"
    vs = []
    for a in _kits(A, "reichweite_je_angriff", key):
        h = next((h for h in HAUPT if h in a), None)
        if h is None:
            continue
        e = a[h]
        v = e.get(wert, e.get(anders))
        if v is not None:
            vs.append(v)
    if not vs:
        return None
    return max(0.0, statistics.median(vs))


def weg_schritte(A, tempo, kerben=0, gebunden=False):
    """Weg je Zug in Schritten; [kerben] > 0: Kerbensystem an, jede Kerbe außer einer bringt kerbe_weg_schritte dazu."""
    if gebunden:
        return 0
    return int(A["weg_je_zug_schritte"][tempo]) + int(A["kerbe_weg_schritte"]) * max(0, kerben - 1)


def wort(reich, weg, schritt, luecke):
    if reich is not None and luecke <= reich + GLEICH:
        return "nah"
    if reich is not None and weg > 0 and luecke <= reich + weg * schritt + GLEICH:
        return "mittel"
    return "fern"


def luecke_gegenueber(A, key_f, key_t, d):
    """Lücke der zwei Kapseln, wenn die Punkte [d] m auseinander stehen und jede zum anderen gewandt ist."""
    return d - kapsel(A, key_f)["vorn"] - kapsel(A, key_t)["vorn"]
