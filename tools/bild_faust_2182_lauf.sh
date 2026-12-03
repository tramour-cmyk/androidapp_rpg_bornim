#!/usr/bin/env bash
# 2182: der eine Bildlauf (PROBE=2182 bash tools/bild_faust_2182_lauf.sh <ausgabe> [arbeitsbaum alt]): neu (dieser Stand) und alt
# (Arbeitsbaum am Stand vor der Behebung, mit denselben gebauten Modellen) je Stehen, Gehen (sieben Waffen) und Hieb (alle Arten);
# alt mit der Kamera des neuen Laufs (kamera-<BEW>.json). Blätter danach: tools/bild_faust_2182_montage.py
set -u
REPO=$(cd "$(dirname "$0")/.." && pwd)
B=${1:?Ausgabeordner}; ALT=${2:-/home/user/alt-2182}; G="$HOME/godot/godot"
SIEBEN=staff,spear,greataxe,halberd,shortbow,longbow,light_crossbow
KAMPF=dagger,shortsword,scimitar,handaxe,longsword,staff,shortbow   # Arten mit Kampfmodell (kampf/daten/<art>.bin): nur die ändern sich
lauf() {   # <arbeitsbaum> <ordner> <BEW> <ARTEN> [kamera]
  mkdir -p "$B/$2"
  (cd "$1/godot" && env BILDER="$B/$2" BEW="$3" ARTEN="$4" KAMERA="${5:-}" timeout 2400 xvfb-run -a "$G" --rendering-driver opengl3 \
    --path . --resolution 540x1170 -s res://tests/bild_faust_2182.gd -- bild2182 2>&1 | grep -E "BILD2182|SCRIPT ERROR|Parse Error" >> "$B/$2.txt")
  echo "$2 $3: $(ls "$B/$2" | grep -c -- "-$3-spiel.png") Spielbilder"
}
cp "$REPO/godot/tests/bild_faust_2182.gd" "$REPO/godot/tests/faust_lage_2182.gd" "$ALT/godot/tests/"
for bew in Stehen Gehen; do
  lauf "$REPO" neu $bew $SIEBEN
  lauf "$ALT" alt $bew $SIEBEN "$B/neu/kamera-$bew.json"
done
lauf "$REPO" neu Hieb ""
lauf "$ALT" alt Hieb $KAMPF "$B/neu/kamera-Hieb.json"
