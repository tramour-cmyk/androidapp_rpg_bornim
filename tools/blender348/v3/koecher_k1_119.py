#!/usr/bin/env python3
"""K1-119: Installiert den selbstgebauten Helden-Rueckenkoecher (voll & leer)
nach godot/daten/waffen/koecher_{voll,leer}.bin.

Reiner Eigenbau (0 Kaufmodelle, NICHT in kauf.txt, 0 Klassen-Cache-Invalidierung,
0 Kaufrepo-Upload). Garricks quiver.bin bleibt vollstaendig unveraendert.

Aufruf:
  python3 tools/blender348/v3/koecher_k1_119.py <godot/daten-ordner> [<weiterer-ordner> ...]
"""
import os
import shutil
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
ASSET_DIR = os.path.join(HIER, "koecher_k1_119")
PAARE = (
    ("KOECHER_VOLL.glb", "koecher_voll.bin"),
    ("KOECHER_LEER.glb", "koecher_leer.bin"),
)


def installiere(daten_dir):
    waffen_dir = os.path.join(daten_dir, "waffen")
    os.makedirs(waffen_dir, exist_ok=True)
    for src_name, dst_name in PAARE:
        src = os.path.join(ASSET_DIR, src_name)
        assert os.path.isfile(src), "Fehlt: %s" % src
        dst = os.path.join(waffen_dir, dst_name)
        tmp = dst + ".neu"
        shutil.copyfile(src, tmp)
        os.replace(tmp, dst)
        print("KOECHER K1-119: %s -> %s (%d B)" % (src_name, dst, os.path.getsize(dst)))


def main(argv):
    if not argv:
        sys.exit("Aufruf: koecher_k1_119.py <godot/daten-ordner>")
    installiere(argv[0])


if __name__ == "__main__":
    main(sys.argv[1:])
