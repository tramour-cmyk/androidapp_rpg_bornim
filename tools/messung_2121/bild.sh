#!/bin/bash
# 2121 Bild: Bram und Gwenna im Dorf, Spielkamera (spiel.tscn, Spielshader, Tusche) in Handygröße 1080x2340, alt und modular, vorn und
# mit gehobenen Armen (godot/tests/modular_2121.gd --bild), dann bild_2121.py setzt sie nebeneinander. Aufruf im Spielrepo:
#   PROBE=2121 bash tools/messung_2121/bild.sh <ordner>
AUS=${1:-/tmp/bild2121}; mkdir -p "$AUS"
cd "$(git rev-parse --show-toplevel)/godot"
for art in alt modular; do
  timeout 400 xvfb-run -a ~/godot/godot --rendering-driver opengl3 --path . --resolution 1080x2340 -s res://tests/modular_2121.gd -- --bild --art=$art --aus="$AUS" 2>&1 | grep -E "^MODULAR2121|SCRIPT ERROR"
done
