#!/bin/bash
# 2097 (d): blende_2085.gd alt gegen neu, je kalt (Ablage des Treibers geleert) und warm, mit Kaufmodellen (bau_am_rechner.py --cache --laden).
# alt = Stand ohne 84e6424b5c (Uhren wie main), neu = Zweig. Fotos user://blende_2097_<art>_<ort>.png nach $2/<alt|neu>/. Aufruf: $1 Repo, $2 Ablage
R=$1; A=$2; U=~/.local/share/godot/app_userdata/Chroniken\ von\ Bornim
cd $R
lauf() {   # $1 alt|neu, $2 kalt|warm
  mkdir -p $A/$1; rm -f "$U"/blende_2097_*.png
  bash tools/messung_2085/lauf.sh $R $2 $A/$1/$2.log | grep -E "BLENDE2085 $2|Exit"
  cp "$U"/blende_2097_*.png $A/$1/ 2>/dev/null
}
for d in godot/kampf/kampfblende.gd godot/skripte/ortsblende.gd godot/skripte/zwischenbild.gd godot/skripte/hauptmenue.gd; do git show 1e1c78409c:$d > $d; done
lauf alt kalt; lauf alt warm
git checkout -- godot/kampf/kampfblende.gd godot/skripte/ortsblende.gd godot/skripte/zwischenbild.gd godot/skripte/hauptmenue.gd
lauf neu kalt; lauf neu warm
git status --short godot
