#!/usr/bin/env python3
"""App-Symbol des Store-Pakets (E5). Aufruf: symbol.py <a|b|c> [Ordner der Entwürfe]; danach tools/android/symbol/ committen.
Nur dieser Buchstabe wählt den Entwurf (gewählt: a, Tor mit Wanderer, vereinfacht; Chef 28.12.): Das Skript schreibt immer
dieselben vier Dateien, auf die das Preset „Android Release“ zeigt. Die Entwürfe (von Gemini mit KI erzeugt, nichts aus dem
Kaufrepo) liegen außerhalb des Repos, im Repo nur der gewählte. Der Ordner tools/android/symbol liegt außerhalb von godot/, die
Bilder kommen so nicht zusätzlich in die Spieldaten."""
import glob
import os
import sys

from PIL import Image

ENTWUERFE = "C:/Bornim/ergebnisse/e5_app_symbol_v2"
# Datei im Repo -> (Ebene im Entwurf, Kantenlänge laut Godot, Durchsicht)
EBENEN = {"haupt_192": ("play_512", 192, "RGB"), "vordergrund_432": ("fg_1080", 432, "RGBA"),
          "hintergrund_432": ("bg_1080", 432, "RGB"), "einfarbig_432": ("mono_1080", 432, "RGBA")}


def main():
    ordner = sys.argv[2] if len(sys.argv) > 2 else ENTWUERFE
    ziel = os.path.join(os.path.dirname(os.path.abspath(__file__)), "symbol")
    os.makedirs(ziel, exist_ok=True)
    for name, (ebene, kante, art) in EBENEN.items():
        quelle, = glob.glob(os.path.join(ordner, "variante_%s_*_%s.png" % (sys.argv[1], ebene)))
        Image.open(quelle).convert(art).resize((kante, kante), Image.Resampling.LANCZOS).save(os.path.join(ziel, name + ".png"), optimize=True)
        print("%s.png aus %s" % (name, os.path.basename(quelle)))


if __name__ == "__main__":
    main()
