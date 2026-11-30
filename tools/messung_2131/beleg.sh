#!/bin/bash
# 2131 Beleglauf: Bram und Rowena im Dorf, vorn im Stehen, alt (Modelle von main) gegen neu (Modelle vom Zweig), ein Befehl.
# Vorher: godot/daten = Bau des Zweigs, $ALT = Kopie von godot/daten am Stand main. Aufruf im Spielrepo:
#   ALT=<ordner daten main> PROBE=2131 bash tools/messung_2131/beleg.sh <ordner> <commit alt> <commit neu>
AUS=${1:-/tmp/beleg2131}; CA=$2; CN=$3; mkdir -p "$AUS"
R=$(git rev-parse --show-toplevel); cd "$R/godot"
mv daten daten_neu && cp -a "$ALT" daten
timeout 400 xvfb-run -a ~/godot/godot --rendering-driver opengl3 --path . --resolution 1080x2340 -s res://tests/bild_2131.gd -- --aus="$AUS" --art=alt 2>&1 | grep -E "^BILD2131|SCRIPT ERROR" | tee "$AUS/log.txt"
rm -rf daten && mv daten_neu daten
timeout 400 xvfb-run -a ~/godot/godot --rendering-driver opengl3 --path . --resolution 1080x2340 -s res://tests/bild_2131.gd -- --aus="$AUS" --art=neu 2>&1 | grep -E "^BILD2131|SCRIPT ERROR" | tee -a "$AUS/log.txt"
cd "$R"
for p in bram rowena; do python3 tools/messung_2131/bild_2131.py "$AUS" "$AUS/log.txt" $p docs/chefsache/bilder/2131-$p-vorn.webp "$CA" "$CN"; done
