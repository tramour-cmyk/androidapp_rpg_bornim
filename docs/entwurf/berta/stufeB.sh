#!/bin/bash
# Stufe 2 B: auf demselben held3-rig (c) held_klassen (mit kauf_kleid) zweimal; danach held_voelker zweimal auf demselben Menschenmodell
cd /home/user/androidapp_rpg_bornim
export KAUF=/home/user/bornim-kaufmodelle RUNNER_TEMP=/home/user/rt Q=$HOME/cc0
while ! grep -q STUFE_A_FERTIG /home/user/s2/stufeA.log; do sleep 10; done
for x in kl1 kl2; do
  ( time TRACHTEN=WACHE GESCHLECHT=M VOELKER= SCHRANK=0 OUT=/home/user/s2/c ZIEL=/home/user/s2/$x bl/bin/python -I tools/blender348/v3/held_klassen.py ) > /home/user/s2/$x.log 2>&1 || echo "FEHLER $x"
done
for x in v1 v2; do
  mkdir -p /home/user/s2/$x; cp /home/user/s2/kl1/held_WACHE_M.glb /home/user/s2/kl1/held-klassen.json /home/user/s2/$x/
  ( time VOELKER_NUR=1 VOELKER=zwerg,huegel TRACHTEN=WACHE GESCHLECHT=M OUT=/home/user/s2/c ZIEL=/home/user/s2/$x bl/bin/python -I tools/blender348/v3/held_klassen.py ) > /home/user/s2/$x.log 2>&1 || echo "FEHLER $x"
done
echo STUFE_B_FERTIG
