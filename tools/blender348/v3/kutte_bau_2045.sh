#!/bin/bash
# 2045: Kutte fuer Mann und Frau aus den Quellen bauen (kleid_mh.py, dann kleid_mh_umhang.py) und nach godot/figuren legen.
# Quellen (CC0, nicht im Repo): suits02_cc0.zip (files.makehumancommunity.org/asset_packs/suits02/) nach <mh>/suits entpackt,
# MPFB 2.0.18 (extensions.blender.org/add-ons/mpfb) nach <mh>/mpfb_x entpackt. Braucht godot/daten (bau_am_rechner.py --cache --laden).
# NUR_UMHANG=1: nur Schritt 8 (Formschluessel unter_CLOAK) aus dem vorhandenen <arbeitsordner>/mh_kutte_<G>.glb.
# Aufruf: tools/blender348/v3/kutte_bau_2045.sh <mh> <arbeitsordner> [M|W ...]   (weitere Schalter als Umgebung, siehe kleid_mh.py)
set -e
MH=$1; A=$2; shift 2
mkdir -p $A
for g in ${@:-M W}; do
  cp godot/daten/held_KLOSTER_$g.bin $A/held_KLOSTER_$g.glb
  cp godot/daten/schrank_${g}_UMHANG.bin $A/schrank_${g}_UMHANG.glb
  [ -n "$NUR_UMHANG" ] || HELD=$A/held_KLOSTER_$g.glb HM08=$MH/mpfb_x/data/3dobjs/base.obj G=$g ZIEL=$A \
    STUECKE=$MH/suits/clothes/donitz_monk_robe/donitz_monk_robe.mhclo,$MH/suits/clothes/donitz_monk_robe_hood/donitz_monk_robe_hood.mhclo \
    bl/bin/python -I tools/blender348/v3/kleid_mh.py 2>&1 | grep -E "^(KOERPER|HM08|STUECK|FUTTER|HINAUS|VERDECKT|LAGEN|KAPUZE|KLEID_MH)|Traceback|Error:" || true
  KUTTE=$A/mh_kutte_$g.glb AUS=$A/fertig_$g.glb HELD=$A/held_KLOSTER_$g.glb UMHANG=$A/schrank_${g}_UMHANG.glb \
    bl/bin/python -I tools/blender348/v3/kleid_mh_umhang.py 2>&1 | grep -E "^(UMHANG|KLEID_MH_UMHANG)|Traceback|Error:" || true
  cp $A/fertig_$g.glb godot/figuren/mh_kutte_$g.glb
  cp $A/mh_kutte_$g.png godot/figuren/mh_kutte_${g}_mh_kutte_${g}.png
done
(cd godot && timeout 600 ~/godot/godot --headless --import > $A/import.log 2>&1 || true)
echo "KUTTE_BAU fertig"
