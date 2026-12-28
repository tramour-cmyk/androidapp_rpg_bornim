#!/usr/bin/env python3
"""App-Symbol des Store-Pakets (E5). Aufruf: symbol.py <1|2|3> [Ordner der Entwürfe]; danach tools/android/symbol/ committen.
Nur diese Nummer wählt den Entwurf: Das Skript schreibt immer dieselben vier Dateien, auf die das Preset „Android Release“ zeigt.
Die Entwürfe (von Gemini mit KI erzeugt, nichts aus dem Kaufrepo) liegen außerhalb des Repos, im Repo nur der gewählte. Der Ordner
liegt außerhalb von godot/, die Bilder kommen so nicht zusätzlich in die Spieldaten."""
import glob
import os
import sys

from PIL import Image

ENTWUERFE = "C:/Bornim/ergebnisse/e5_app_symbol"
# Datei im Repo -> (Ebene im Entwurf, Kantenlänge laut Godot, Durchsicht)
EBENEN = {"haupt_192": ("play_512", 192, "RGB"), "vordergrund_432": ("fg_1080", 432, "RGBA"),
          "hintergrund_432": ("bg_1080", 432, "RGB"), "einfarbig_432": ("mono_1080", 432, "RGBA")}


def main():
    ordner = sys.argv[2] if len(sys.argv) > 2 else ENTWUERFE
    ziel = os.path.join(os.path.dirname(os.path.abspath(__file__)), "symbol")
    os.makedirs(ziel, exist_ok=True)
    for name, (ebene, kante, art) in EBENEN.items():
        quelle, = glob.glob(os.path.join(ordner, "entwurf%d_*_%s.png" % (int(sys.argv[1]), ebene)))
        Image.open(quelle).convert(art).resize((kante, kante), Image.Resampling.LANCZOS).save(os.path.join(ziel, name + ".png"), optimize=True)
        print("%s.png aus %s" % (name, os.path.basename(quelle)))


if __name__ == "__main__":
    main()
