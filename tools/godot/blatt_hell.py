#!/usr/bin/env python3
"""2124: Gesichterblatt (spiel.gd gesichter, 4 Spalten, je Quadrat 420 + 50 Punkte Name) auf Schwarz pruefen.
Je Quadrat die mittlere Helligkeit (0-255, ohne den Namensstreifen); unter GRENZE gilt es als schwarz.
Ergaenzt das Bild, ersetzt es nicht. Aufruf: python3 tools/godot/blatt_hell.py <leute_gesichter.png> [Anzahl]
Exit 0, wenn alle (bzw. die ersten Anzahl) Quadrate hell sind; sonst 1."""
import sys
from PIL import Image, ImageStat

KACHEL, NAME, SPALTEN = 420, 50, 4   # wie GESICHT_KACHEL, GESICHT_NAME in spiel.gd
GRENZE = 12.0                         # 04.11. (Lauf 41884248303) je Quadrat 47-76, schwarzes Blatt 30.11. (Lauf 46396978095) 0,0


def main() -> int:
    im = Image.open(sys.argv[1]).convert("L")
    zeilen = im.height // (KACHEL + NAME)
    n = int(sys.argv[2]) if len(sys.argv) > 2 else zeilen * SPALTEN
    schwarz = 0
    for i in range(n):
        x, y = (i % SPALTEN) * KACHEL, (i // SPALTEN) * (KACHEL + NAME)
        m = ImageStat.Stat(im.crop((x, y, x + KACHEL, y + KACHEL))).mean[0]
        dunkel = m < GRENZE
        schwarz += dunkel
        print(f"QUADRAT {i + 1:2d} Helligkeit {m:5.1f}" + (" SCHWARZ" if dunkel else ""))
    print(f"BLATTHELL {n - schwarz} hell, {schwarz} schwarz von {n}")
    return 1 if schwarz else 0


if __name__ == "__main__":
    sys.exit(main())
