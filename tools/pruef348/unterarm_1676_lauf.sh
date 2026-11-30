#!/bin/bash
# 1676: ein Beleglauf alt (main) gegen neu, Wachsoldat (M), Fälle schank, axt (Bild 3/6) und hinten (Bild 0/6), unterarm_bild_1676.gd.
# Alt: die Heldmodelle von main (held*, schrank*, bewegungen*), vorher nach ALT kopiert; neu: godot/daten wie gebaut.
# Aufruf im Repo: PROBE=1676 bash tools/pruef348/unterarm_1676_lauf.sh <ALT-Ordner> <Ausgabeordner> <commit alt> <commit neu> [m|w]
set -e
ALT=$1; AUS=$2; C_ALT=$3; C_NEU=$4; G=${5:-m}
GODOT=${GODOT_BIN:-$HOME/godot/godot}
mkdir -p "$AUS"; NEU=$(mktemp -d)
cp -p godot/daten/held* godot/daten/schrank* godot/daten/bewegungen* "$NEU"/
: > "$AUS/stellen.txt"
zurueck() { cp -p "$NEU"/* godot/daten/; }
trap zurueck EXIT
for seite in alt neu; do
  if [ $seite = alt ]; then cp -p "$ALT"/* godot/daten/; else zurueck; fi
  for fall in schank axt hinten; do
    nr=3; [ $fall = hinten ] && nr=0
    xvfb-run -a "$GODOT" --path godot --rendering-driver opengl3 --resolution 540x1170 --fixed-fps 30 \
      -s res://tests/unterarm_bild_1676.gd -- --fall=$fall --g=$G --bild=$nr --aus="$AUS/${seite}_$fall.png" 2>&1 \
      | grep -E "^(WELT1676|STELLE1676|BILD|FEHLER)" | sed "s/^/$seite /" | tee -a "$AUS/stellen.txt"
  done
done
FIG="Wachsoldat $(echo $G | tr mw MW)"
python3 tools/pruef348/unterarm_1676_blatt.py "$AUS" "$C_ALT" "$C_NEU" "$FIG"
