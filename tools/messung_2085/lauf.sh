#!/bin/bash
# 2085: blende_2085.gd an einem Stand, kalt (Ablage des Treibers geleert) oder warm; $1 Repo, $2 kalt|warm, $3 Log
cd $1/godot
[ "$2" = kalt ] && rm -rf ~/.cache/mesa_shader_cache
timeout 900 xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/blende_2085.gd -- --blende2085=$2 > $3 2>&1
echo "Exit $?"
grep -E "BLENDE2085|SCRIPT ERROR|Vulkan|Device" $3 | grep -v "^ERROR: Pages" | head -20
