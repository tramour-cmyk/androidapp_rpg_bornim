#!/bin/bash
cd /home/user/androidapp_rpg_bornim
G="$HOME/godot/godot --headless --path godot -s res://tests/passform_mess.gd --"
L=/home/user/log/pass2
V="HUMAN DWARF HALFLING HALF_ORC"
for v in $V; do $G --volk=$v > $L/wanderer_$v.log 2>&1 & done; wait
for v in $V; do $G --volk=$v --herkunft=Wachsoldat --stuecke=shield > $L/wache_$v.log 2>&1 & done; wait
$G --dehnung=1 --volk=HUMAN,DWARF,HALFLING,HALF_ORC --statur=normal --bew=Stehen > $L/dehnung_wanderer.log 2>&1 &
$G --dehnung=1 --herkunft=Wachsoldat --stuecke=shield --volk=HUMAN,DWARF,HALFLING,HALF_ORC --statur=normal --bew=Stehen > $L/dehnung_wache.log 2>&1 &
wait
for n in basis pose formen; do a=""; [ $n = pose ] && a="--schildpose=Rennen"; [ $n = formen ] && a="--schildformen=1"
 $G --volk=HUMAN,DWARF --statur=schlank,normal,kraeftig --bew=Stehen,Rennen $a > $L/probe_schild_$n.log 2>&1 & done
$G --volk=HUMAN,DWARF --statur=normal --bew=Stehen,Gehen,Rennen,Hocken > $L/probe_arm_basis.log 2>&1 &
wait
$G --volk=HUMAN,DWARF --statur=normal --bew=Stehen,Gehen,Rennen,Hocken --armruhe=1 > $L/probe_arm_armruhe.log 2>&1
echo NEU_FERTIG
