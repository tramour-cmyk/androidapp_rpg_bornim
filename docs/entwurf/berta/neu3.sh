#!/bin/bash
cd /home/user/androidapp_rpg_bornim
G="$HOME/godot/godot --headless --path godot -s res://tests/passform_mess.gd --"
L=/home/user/log/pass3
V="HUMAN DWARF HALFLING HALF_ORC"
for v in $V; do $G --volk=$v > $L/wanderer_$v.log 2>&1 & done; wait
for v in $V; do $G --volk=$v --herkunft=Wachsoldat --stuecke=shield > $L/wache_$v.log 2>&1 & done; wait
echo NEU_FERTIG
