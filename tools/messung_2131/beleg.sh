#!/bin/bash
# 2131 Beleg: Bram und Rowena im Dorf, vorn im Stehen, Spielkamera Handy. alt = Arbeitskopie von main ($ALT, Code und Modelle main),
# neu = dieser Zweig (gleiche Modelle; der Weg liegt im Spielshader, toon.gdshader innen_hell). Dazu neu mit Rückseiten magenta (Lagen).
# Vorher: $ALT = git worktree von origin/main mit godot/daten (Kaufmodelle main) und Import. Aufruf im Spielrepo:
#   ALT=<worktree main> PROBE=2131 bash tools/messung_2131/beleg.sh <ordner> <commit alt> <commit neu> [ziel-ordner]
AUS=${1:-/tmp/beleg2131}; CA=$2; CN=$3; ZIEL=${4:-docs/chefsache/bilder}; mkdir -p "$AUS"
R=$(git rev-parse --show-toplevel)
G="timeout 400 xvfb-run -a $HOME/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 1080x2340 -s res://tests/bild_2131.gd --"
cp "$R/godot/tests/bild_2131.gd" "$ALT/godot/tests/bild_2131.gd"
(cd "$ALT/godot" && COMMIT=$CA $G --aus="$AUS" --art=alt 2>&1 | grep -E "^BILD2131|SCRIPT ERROR" | tee "$AUS/log.txt")
(cd "$R/godot" && COMMIT=$CN $G --aus="$AUS" --art=neu 2>&1 | grep -E "^BILD2131|SCRIPT ERROR" | tee -a "$AUS/log.txt")
(cd "$R/godot" && COMMIT=$CN $G --aus="$AUS" --art=lagen --rs=1 2>&1 | grep -E "^BILD2131|SCRIPT ERROR" | tee -a "$AUS/log.txt")
cd "$R"
for p in bram rowena; do python3 tools/messung_2131/bild_2131.py "$AUS" "$AUS/log.txt" $p "$ZIEL/2131-$p-vorn.webp" "$CA" "$CN"; done
python3 tools/messung_2131/bild_2131.py "$AUS" "$AUS/log.txt" bram docs/entwurf/2131-bram-lagen.webp "$CA" "$CN" neu,lagen
