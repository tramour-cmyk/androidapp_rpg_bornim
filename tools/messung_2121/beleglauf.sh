#!/bin/bash
# 2121 (c) Beleglauf: Bauzeit kalt je Probeperson (Bram, Gwenna), alt (Stand 92fd32ddf7: je Person eine gekleidete Datei) gegen modular
# (Grundkörper je Geschlecht, geteilte Teile, Kleid je Person; godot/tests/modular_2121.gd). Je Art ein frischer Prozess, Treiberablage
# geleert, Vulkan Lavapipe wie 2086 (nur das Verhältnis zählt). Vorher: bau_am_rechner.py --cache, zerlege.py nach godot/daten/modular_2121.
# Aufruf im Spielrepo: MESS=2121 bash tools/messung_2121/beleglauf.sh
cd "$(git rev-parse --show-toplevel)/godot"
echo "== Stand $(git log --oneline -1 | cut -c1-80)"
for art in ${ARTEN:-alt modular}; do
  rm -rf ~/.cache/mesa_shader_cache ~/.local/share/godot/app_userdata/*/shader_cache 2>/dev/null
  timeout 500 xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 \
    -s res://tests/modular_2121.gd -- --zeit --art=$art 2>&1 | grep -E "^MODULAR2121|SCRIPT ERROR|^Vulkan"
  echo "modular_2121 $art Exit ${PIPESTATUS[0]}"
done
