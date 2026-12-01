#!/usr/bin/env python3
# 709 Schritt 2: Tabelle aus den Treffer-Zeilen von godot/tests/treffen_709.gd (TREFF_LOG=1), wie 709-schritt1.md (08:28).
# Luft: kleinste Lücke im Fenster > 0,05 m; zu tief: < -0,06 m und keine SS_-Bewegung (wie _bilanz). Gruppen der Luft: ruhe,
# ohnewaffe, blick (Gruppe im Test), am Schild (Gruppe platz, Schild <= 0,05 m), platz ohne Reichweite (übrige platz).
# Weg: hero/merc Heldenhieb; skel, zombie, gob, krogg, grak Gegnerhieb; sonst Biss / Tierausfall.
# Aufruf: python3 docs/entwurf/709-auswertung.py LOG …
import re
import sys
from collections import Counter, defaultdict

Z = re.compile(r"Treffer Bild (\d+) (\S+): (\S+) → (\S+), Lücke beim Aufschlag (-?[\d.]+) m, kleinste ±\d+ (-?[\d.]+) m "
               r"\(Schild (-?[\d.]+|inf)\) bei [+-]?\d+ Bildern, (\S*) \((.*?)\) Abstand (-?[\d.]+) Gruppe (\S+)")
HIEB = {"skel", "zombie", "gob", "krogg", "grak"}


def weg(a):
    k = re.sub(r"\d+$", "", a)
    return "Heldenhieb" if k in ("hero", "merc") else ("Gegnerhieb" if k in HIEB else "Biss"), k


n = 0
luft = 0
tief = 0
gruppe = Counter()
wegl = Counter()
wegr = Counter()
je = defaultdict(lambda: [0, 0, 0, 0.0, ""])
held = defaultdict(list)
for pfad in sys.argv[1:]:
    seed = re.search(r"(\d+)\D*$", pfad)
    for zeile in open(pfad, encoding="utf-8", errors="replace"):
        m = Z.search(zeile)
        if not m:
            continue
        bild, kampf, a, b, _beim, klein, schild, bew, _art, _ab, gr = m.groups()
        klein = float(klein)
        schild = float("inf") if schild == "inf" else float(schild)
        w, k = weg(a)
        n += 1
        je[k][0] += 1
        if klein < -0.06 and not bew.startswith("SS_"):
            tief += 1
            je[k][2] += 1
            if w == "Heldenhieb":
                held["zu tief"].append(f"{kampf} S{seed.group(1) if seed else '?'} B{bild} {a}→{b} {klein:.2f}")
        if klein <= 0.05:
            continue
        luft += 1
        je[k][1] += 1
        if klein > je[k][3]:
            je[k][3] = klein
            je[k][4] = f"{kampf} {a}→{b} B{bild}"
        g = gr if gr != "platz" else ("am Schild" if schild <= 0.05 else "platz ohne Reichweite")
        gruppe[g] += 1
        wegl[w] += 1
        if gr != "ruhe":
            wegr[w] += 1
        if w == "Heldenhieb" and gr != "ruhe":
            held[g].append(f"{kampf} S{seed.group(1) if seed else '?'} B{bild} {a}→{b} {klein:.2f} m ({bew})")
print(f"Summe {n} Treffer, {luft} Luft, {tief} zu tief")
for g in ["ruhe", "platz ohne Reichweite", "am Schild", "blick", "ohnewaffe"]:
    print(f"| {g} | {gruppe[g]} |")
print(f"| zu tief | {tief} |")
for w in ["Biss", "Heldenhieb", "Gegnerhieb"]:
    print(f"| {w} | Luft {wegl[w]} | ohne ruhe {wegr[w]} |")
for k, e in sorted(je.items(), key=lambda x: -x[1][1]):
    print(f"| {k} | {e[0]} | {e[1]} | {e[2]} | {e[3]:.2f} | {e[4]} |")
print("Heldenhieb ohne ruhe nach Gruppe:")
for g, l in held.items():
    print(f"  {g}: {len(l)}")
    for x in l:
        print("    " + x)
