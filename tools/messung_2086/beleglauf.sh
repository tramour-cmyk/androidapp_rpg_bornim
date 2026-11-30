#!/bin/bash
# 2086 (d) Beleglauf: leute_laden_2086 kalt (Treiberablage geleert) für alt (nur Messpunkte) und neu (geteilt), dann leute_gleich_2086.
# Mit Kaufmodellen (bau_am_rechner.py --cache, dazu Schritt „Dorftiere bauen“), Vulkan Lavapipe (mesa-vulkan-drivers).
# alt = Skripte aus $ALT im selben Baum (Daten gleich). Aufruf im Spielrepo: MESS=2086 bash tools/messung_2086/beleglauf.sh
ALT=${ALT:-76ce496d5}
cd "$(git rev-parse --show-toplevel)"
lauf() {
  echo "== $1 $(git log --oneline -1 $2 | cut -c1-100)"
  rm -rf ~/.cache/mesa_shader_cache
  (cd godot && timeout 580 xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/leute_laden_2086.gd -- --leute2086 2>&1 | grep -E "^LEUTE2086|SCRIPT ERROR|^Vulkan"; echo "leute_laden_2086 Exit ${PIPESTATUS[0]}")
}
git checkout $ALT -- godot/skripte
lauf alt $ALT
git checkout HEAD -- godot/skripte
lauf neu HEAD
(cd godot && timeout 500 xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . -s res://tests/leute_gleich_2086.gd 2>&1 | grep -E "^GLEICH2086|SCRIPT ERROR"; echo "leute_gleich_2086 Exit ${PIPESTATUS[0]}")
