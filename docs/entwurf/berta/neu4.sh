#!/bin/bash
# Berta 12.12.: Prüflauf Frau und Elf (nur messen)
cd /home/user/androidapp_rpg_bornim
G="$HOME/godot/godot --headless --path godot -s res://tests/passform_mess.gd --"
L=/home/user/log/pass4
V="HUMAN DWARF HALFLING HALF_ORC ELF"
for v in $V; do $G --volk=$v --g=w > $L/wanderer_${v}_w.log 2>&1 & done; $G --volk=ELF --g=m > $L/wanderer_ELF_m.log 2>&1 & wait
for v in $V; do $G --volk=$v --g=w --herkunft=Wachsoldat --stuecke=shield > $L/wache_${v}_w.log 2>&1 & done; $G --volk=ELF --g=m --herkunft=Wachsoldat --stuecke=shield > $L/wache_ELF_m.log 2>&1 & wait
echo NEU_FERTIG
