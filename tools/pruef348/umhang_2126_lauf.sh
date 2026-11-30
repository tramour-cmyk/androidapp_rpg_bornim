#!/bin/bash
# 2126: der eine Beleglauf Umhang alt (wie main, --alt) gegen neu, Spielkamera in Handygröße, je Volk der schlechteste Fall an main
# (umhang_2126_faelle.json). Aufruf im Repo: PROBE=2126 bash tools/pruef348/umhang_2126_lauf.sh <Ausgabeordner>
set -u
REPO=$(cd "$(dirname "$0")/../.." && pwd)
O=${1:-/tmp/umhang2126}; mkdir -p "$O"
C=$(git -C "$REPO" rev-parse --short=9 HEAD)
cd "$REPO/godot"
python3 "$REPO/tools/pruef348/umhang_2126_bild.py" --befehle > "$O/befehle.txt"
while read -r n args; do
  for st in alt neu; do
    extra=""; [ $st = alt ] && extra="--alt"
    timeout 600 xvfb-run -a -s "-screen 0 1080x2340x24" ${GODOT:-$HOME/godot/godot} --path . --rendering-driver opengl3 --resolution 540x1170 --fixed-fps 30 \
      -s res://tests/umhang_bild_2126.gd -- $args $extra --aus="$O/$n-$st.png" > "$O/$n-$st.log" 2>&1 < /dev/null
    echo "$n $st: $(grep -E "SCRIPT ERROR|WELT2126|KAMPF2126|HANG2126" "$O/$n-$st.log" | cut -c1-200 | tr '\n' ' ')"
  done
done < "$O/befehle.txt"
python3 "$REPO/tools/pruef348/umhang_2126_bild.py" --setzen "$O" "$C"
