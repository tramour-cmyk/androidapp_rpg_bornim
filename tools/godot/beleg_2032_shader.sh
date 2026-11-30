#!/bin/bash
# 2032 Fassung 3 (Zita): ein Beleglauf alt gegen neu, Rückseite der Figurenkleidung in Kleidfarbe. alt = toon.gdshader (Gebiet, Kampf)
# und heldfigur.gd vom roten Stand ($1, Shader wie main), neu = Arbeitskopie; gleicher Kaufbau, gleiche Pose (Haltung 5526e5998 in beiden).
# Je Stand: guertel_2032 mit Fenster über alle Figuren (UMKREIS2032 gezeichnete Farbe), Bilder mit bild_2032.gd (Spielkamera Handy
# 1080x2340, Kamera.NAH, von vorn, Stehen Bild 0): Rowena (Schenke), ROBE_M mit Umhang an ihrem Platz, von vorn und um 40 Grad gedreht.
# Aufruf im Repo unter der Laufsperre: PROBE=2032 bash tools/godot/beleg_2032_shader.sh <roter Commit> <Ausgabeordner>
set -e
ROT=$1; A=$(realpath -m "${2:-/tmp/beleg_2032s}"); mkdir -p "$A"
R=$(git rev-parse --show-toplevel)
F="godot/shader/toon.gdshader godot/kampf/toon.gdshader godot/skripte/heldfigur.gd"
for f in $F; do n=$(echo $f | tr / _); cp "$R/$f" "$A/neu_$n"; git -C "$R" show $ROT:$f > "$A/alt_$n"; done
trap 'for f in $F; do cp "$A/neu_$(echo $f | tr / _)" "$R/$f"; done' EXIT
G="xvfb-run -a $HOME/godot/godot --rendering-driver opengl3 --path . --resolution 1080x2340"
for s in alt neu; do
  for f in $F; do cp "$A/${s}_$(echo $f | tr / _)" "$R/$f"; done
  cd "$R/godot"
  timeout 1500 $G -s res://tests/guertel_2032.gd 2>&1 | grep -E "^(FEHLER|UMKREIS2032|GUERTEL2032)|SCRIPT ERROR" > "$A/test_$s.txt" || true
  for b in "rowena:" "robe0:--robe=0" "robe40:--robe=40"; do
    timeout 300 $G -s res://tests/bild_2032.gd -- --aus="$A/${b%%:*}_$s.png" --wer=rowena --karte=inn ${b#*:} 2>&1 | grep -E "^BILD2028|SCRIPT ERROR" > "$A/${b%%:*}_$s.txt" || true
  done
done
