#!/usr/bin/env bash
# 1694-Ü96: der eine Bildlauf (PROBE=1694 bash tools/bild_faust_1694_lauf.sh <ausgabe>): neu Stehen und Gehen je Art, Langschwert 5
# neu, dann alt mit derselben Kamera (Ort, Drehung, Nahkamera aus dem neuen Lauf) in Arbeitsbäumen ALT_LS5 (0231d641b) und
# ALT_AXT (0d9cacdbd), je mit eigenen gebauten Modellen (bau_am_rechner.py --cache) und dem Bildskript dieses Stands; dann Blätter.
set -u
REPO=$(cd "$(dirname "$0")/.." && pwd)
B=${1:?Ausgabeordner}; ORT=${ORT:-20,9}; DREH=${DREH:-40}
ALT_LS5=${ALT_LS5:-/home/user/alt-ls5}; ALT_AXT=${ALT_AXT:-/home/user/alt-axt}
G="$HOME/godot/godot"
lauf() {   # <arbeitsbaum> <skript> <ordner> env…
  local wb=$1 sk=$2 o=$3; shift 3
  mkdir -p "$B/$o"
  (cd "$wb/godot" && env "$@" ORT=$ORT DREH=$DREH BILDER="$B/$o" timeout 900 xvfb-run -a "$G" --rendering-driver opengl3 --path . \
    --resolution 540x1170 -s "res://tests/$sk" -- bild1694 2>&1 | grep -E "SICHT1694|BILD1694|SCRIPT ERROR" > "$B/$o.txt")
  echo "$o: $(ls "$B/$o" | wc -l) Bilder, $(grep -c 'kein Bild' "$B/$o.txt") ohne Sicht"
}
nah_von() { grep -oE "BILD1694 $2 nah Seite . NAH=[^ ]+" "$B/$1.txt" | sed 's/.*NAH=//'; }
lauf "$REPO" bild_faust_1694.gd Stehen ALLE=1 BEW=Stehen
lauf "$REPO" bild_faust_1694.gd Gehen ALLE=1 BEW=Gehen
lauf "$REPO" bild_faust_1694.gd ls5 NUR_ART=longsword STUFE=5 SELTEN=UNCOMMON
for wb in "$ALT_LS5" "$ALT_AXT"; do cp "$REPO/godot/tests/bild_faust_1694.gd" "$wb/godot/tests/zz_bild1694_neu.gd"; done
lauf "$ALT_LS5" zz_bild1694_neu.gd ls5alt NUR_ART=longsword STUFE=5 SELTEN=UNCOMMON NAH="$(nah_von ls5 longsword-5)"
lauf "$ALT_AXT" zz_bild1694_neu.gd axtalt NUR_ART=greataxe NAH="$(nah_von Stehen greataxe-1)"
mkdir -p "$B/aus"
python3 "$REPO/tools/bild_faust_1694_montage.py" "$B" "$B/aus" "$(git -C "$REPO" rev-parse --short=9 HEAD)"
