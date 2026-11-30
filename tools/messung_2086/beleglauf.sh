#!/bin/bash
# 2086 (d) Beleglauf: leute_laden_2086 kalt (Treiberablage geleert) für alt (nur Messpunkte) und neu (geteilt), dann leute_gleich_2086
# am Stand (grün) und als Gegenprobe mit absichtlich falscher Farbe und Haltung (rot). Mit Kaufmodellen und Dorftieren, Vulkan Lavapipe.
# alt = Skripte aus $ALT im selben Baum (Daten gleich). Aufruf im Spielrepo: MESS=2086 bash tools/messung_2086/beleglauf.sh
# Bauserver: godot.yml mit leute=ja (Schritt „Leute laden 2086“); Tabelle danach: python3 tools/messung_2086/tabelle.py <Log>
ALT=${ALT:-76ce496d5}
GB=${GODOT_BIN:-$HOME/godot/godot}   # nicht GODOT: godot.yml setzt GODOT=4.7.2 (Lauf 46426684675: Exit 127)
export VK_ICD_FILENAMES=${VK_ICD_FILENAMES:-/usr/share/vulkan/icd.d/lvp_icd.json}
cd "$(git rev-parse --show-toplevel)"
lauf() {
  echo "== $1 $(git log --oneline -1 $2 | cut -c1-100)"
  rm -rf ~/.cache/mesa_shader_cache
  (cd godot && timeout 580 xvfb-run -a $GB --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/leute_laden_2086.gd -- --leute2086 --roh 2>&1 | grep -E "^LEUTE2086|SCRIPT ERROR|^Vulkan"; echo "leute_laden_2086 $1 Exit ${PIPESTATUS[0]}")
}
git checkout $ALT -- godot/skripte
lauf alt $ALT
git checkout HEAD -- godot/skripte
lauf neu HEAD
for f in "" --falsch_farbe --falsch_haltung; do
  echo "== leute_gleich_2086 ${f:-am Stand}"
  (cd godot && timeout 500 $GB --headless --path . -s res://tests/leute_gleich_2086.gd -- $f 2>&1 | grep -E "^GLEICH2086|SCRIPT ERROR" | cut -c1-260; echo "leute_gleich_2086 ${f:-am Stand} Exit ${PIPESTATUS[0]}")
done
