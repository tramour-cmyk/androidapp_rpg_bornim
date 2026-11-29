#!/bin/bash
# 1484 Beleglauf: Stand Build 286 (alt) und main (neu), je Messung je Ort und Ladeschritte Dorf, kalt (Shader-Ablage geleert)
D=${D:-/tmp}
for st in alt:/home/user/alt286 neu:/home/user/androidapp_rpg_bornim; do
  n=${st%%:*}; r=${st#*:}
  echo "== $n $(git -C $r log --oneline -1 | cut -c1-80)"
  cd $r/godot
  rm -rf ~/.cache/mesa_shader_cache
  timeout 400 xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/dorf_laden_1484.gd -- --laden1484 2>&1 | grep -E "LADEN1484|SCRIPT ERROR"
  echo "dorf_laden_1484 Exit ${PIPESTATUS[0]}"
  rm -rf ~/.cache/mesa_shader_cache
  timeout 400 xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/geraete_1484.gd -- --geraete1484=$D/beleg_$n.json 2>&1 | grep -E "GERAETE1484|FEHLER|SCRIPT ERROR" | cut -c1-260
done
python3 /home/user/androidapp_rpg_bornim/tools/bildrate.py --vergleich $D/beleg_alt.json $D/beleg_neu.json
