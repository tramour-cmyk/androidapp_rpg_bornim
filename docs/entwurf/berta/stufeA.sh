#!/bin/bash
# Stufe 2 A: tex, held3, rig je zweimal frisch (a, b); danach rig zweimal auf demselben held3-Ergebnis (c, d)
cd /home/user/androidapp_rpg_bornim
export KARTEN=$PWD/godot/daten/karten.json KAUF=/home/user/bornim-kaufmodelle RUNNER_TEMP=/home/user/rt
for x in a b; do
  export OUT=/home/user/s2/$x; mkdir -p $OUT
  for s in tex held3; do ( time bl/bin/python -I tools/blender348/v3/$s.py ) > $OUT/$s.log 2>&1 || echo "FEHLER $x $s"; done
  mkdir -p /home/user/s2/nach_held3_$x && cp -a $OUT/. /home/user/s2/nach_held3_$x/
  ( time bl/bin/python -I tools/blender348/v3/rig.py ) > $OUT/rig.log 2>&1 || echo "FEHLER $x rig"
done
for x in c d; do
  export OUT=/home/user/s2/$x; mkdir -p $OUT; cp -a /home/user/s2/nach_held3_a/. $OUT/
  ( time bl/bin/python -I tools/blender348/v3/rig.py ) > $OUT/rig.log 2>&1 || echo "FEHLER $x rig"
done
echo STUFE_A_FERTIG
