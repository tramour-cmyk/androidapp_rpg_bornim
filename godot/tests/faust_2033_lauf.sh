#!/bin/bash
# 2033: ein Beleglauf, alle Varianten: Thessa (Laden) und Morwen (Tiefer Wald) in Stehen, Bild 0, Spielkamera NAH in Handygröße.
# A wie im Spiel, O ohne Tusche, B Tusche-Lückenfilter (luecke 2), C Daumen 30 Grad weiter zur Faust (Pose).
# Aufruf im Repo: PROBE=2033 bash godot/tests/faust_2033_lauf.sh <Ausgabeordner>
set -u
AUS=${1:?Ausgabeordner}
mkdir -p "$AUS"
cd "$(dirname "$0")/.."
for wk in thessa:shop morwen:deep_forest; do
	wer=${wk%%:*}; karte=${wk#*:}
	for v in "A:" "O:--ohnetusche" "B:--luecke=2" "C:--daumen=-30"; do
		n=${v%%:*}; opt=${v#*:}
		timeout 300 xvfb-run -a -s "-screen 0 1080x2340x24" ~/godot/godot --rendering-driver opengl3 --path . --resolution 1080x2340 \
			-s res://tests/bild_2028.gd -- --aus="$AUS/$wer-$n.png" --wer=$wer --karte=$karte $opt 2>&1 | grep -E "^BILD2028|SCRIPT ERROR|SHADER ERROR"
	done
done
