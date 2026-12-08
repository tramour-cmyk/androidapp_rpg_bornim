#!/usr/bin/env python3
"""2170 Stufe 2 (Abstände A, Chef 01.12., 11:42; DESIGN-GEGNER.md 1 Punkte 1–8): die eine Ableitung von nah, mittel, fern und
gebunden. Dieselbe Rechnung steht in godot/regeln/arena.gd (abstand, wort, luecke_kapsel); godot/tests/abstand_2170_code.gd vergleicht
beide Zeile für Zeile mit der Ausgabe von `abstand_2170.py --paare`. Alle Zahlen aus werte.json „arena“, keine im Code.

  - Sicht: gemessen wird aus Sicht der Figur am Zug (Punkt 1), nur ihre eigene Reichweite zählt.
  - Lücke: Abstand der zwei Kapseln (Punkt 8), jede zum anderen gewandt.
  - nah: Lücke höchstens Reichweite des weitesten eigenen Nahangriffs (Regelzahl, 2188.2; ohne Nahangriff nie nah).
  - mittel: Lücke höchstens Reichweite + Weg je Zug in Schritten × Schrittlänge; mit Kerben (Schalter „an“) je Kerbe außer einer
    „kerbe_weg_schritte“ dazu; ohne Kerben weg_ohne_kerben_schritte (2188.2); gebunden: kein Weg, also nie mittel.
  - fern: darüber. Schussweite null: fern ohne Grenze (Frage 2170 b).
"""
import statistics

GLEICH = 0.001     # Rechengenauigkeit, keine Spielzahl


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


def angriffe(A, key):
    """2188.2 (b), Regelseite 3: Nahangriffe des Modells als Regelzahlen aus angriffe_je_art und angriffsarten; reichweite_je_figur geht
    vor; eine Art ohne Kit: ihre Tabellenzeile, fehlt sie, das erste Kit (wie godot/regeln/arena.gd angriffe_von)."""
    je = A["angriffe_je_art"]
    k = key
    if k not in je:
        ks = sorted(x for x in je if x.startswith(key + ":"))
        if not ks:
            return []
        k = ks[0]
    rjf = A.get("reichweite_je_figur", {})     # 2188.4: je Kit eigene Zahl, sonst die der Art
    eig = rjf.get(k, rjf.get(k if k.startswith(("held:", "soeldner:")) else k.split(":")[0], {}))
    out = []
    for n in je[k]:
        a = dict(A["angriffsarten"][n], name=n)
        if n in eig:
            a["reichweite"] = float(eig[n])
        out.append(a)
    return out


def reichweite(A, key):
    """Reichweite des Modells: der weiteste Nahangriff (Regelzahl, angriffe; eine Art ohne Kit: ihre Tabellenzeile in angriffe_je_art,
    Sokrates 02.12., 22:20, kein Median). None: keiner."""
    vs = [a["reichweite"] for a in angriffe(A, key)]
    return max(vs) if vs else None


def weg_schritte(A, tempo, kerben=0, gebunden=False):
    """Weg je Zug in Schritten; [kerben] > 0: Kerbensystem an, freier Weg und jede Kerbe außer einer bringt kerbe_weg_schritte dazu;
    ohne Kerben weg_ohne_kerben_schritte (Regelseite 2188, 4)."""
    if gebunden:
        return 0
    if kerben <= 0:
        return int(A["weg_ohne_kerben_schritte"][tempo])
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
