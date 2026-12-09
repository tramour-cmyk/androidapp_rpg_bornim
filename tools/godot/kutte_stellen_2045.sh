#!/bin/bash
# 2045 (Projektplan 4.4): Blatt aus den Rohbildern von godot/tests/kutte_stellen_2045.gd (ImageMagick): je Zeile Mann, Mann mit Umhang,
# Frau, Frau mit Umhang; je Spalte Stehen, Stehen_2, Gehen, Hieb; roter Punkt je durchstechender Ecke (durchstich_1631), Zahl und
# Grenze (durchstich_1631.json, nur Stehen und Stehen_2 haben eine) im schwarzen Rand.
# Aufruf: tools/godot/kutte_stellen_2045.sh <roh> <STELLEN-Zeilen.txt> <ziel.png> <Titel>
set -e
R=$1; Z=$2; A=$3; TITEL=$4
T=$(mktemp -d)
GOLD='#D4AF6A'
zeilen=()
for f in "KLOSTER_M:Mann" "KLOSTER_M+Umhang:Mann mit Umhang" "KLOSTER_W:Frau" "KLOSTER_W+Umhang:Frau mit Umhang"; do
  n=${f%%:*}; t=${f#*:}; sp=()
  for b in Stehen Stehen_2 Gehen Hieb; do
    z=$(grep -a "^STELLEN $n $b:" "$Z" | tail -1)
    d=$(echo "$z" | sed 's/.*durch \([0-9]*\).*/\1/'); an=$(echo "$z" | sed 's/.*Ansicht \([0-9]*\).*/\1/')
    g=$(python3 -c "import json,sys;j=json.load(open('godot/tests/durchstich_1631.json'));e=j.get(sys.argv[1],{}).get(sys.argv[2]);print('Grenze %d+%d'%(e['durch'],max(2,-(-e['durch']*2//100))) if e else 'ohne Grenze')" "$n" "$b")
    case $an in 0) at=vorn;; 90) at="von links";; 180) at=hinten;; *) at="von rechts";; esac
    convert -background black -fill "$GOLD" -pointsize 15 -size 388x -gravity center caption:"$t, $b ($at): $d Ecken ($g)" -bordercolor black -border 6x5 -gravity center -extent 400x52 $T/c.png
    convert $T/c.png "$R/${n/+/_}_$b.png" -background black -append $T/${n}_$b.png
    sp+=($T/${n}_$b.png)
  done
  convert "${sp[@]}" -background black +append $T/z_$n.png
  zeilen+=($T/z_$n.png)
done
convert "${zeilen[@]}" -background black -append $T/g.png
w=$(identify -format %w $T/g.png)
convert -background black -fill "$GOLD" -pointsize 17 -size $((w - 12))x -gravity center caption:"$TITEL" -bordercolor black -border 6x6 $T/k.png
convert $T/k.png $T/g.png -background black -append -bordercolor black -border 6 "$A"
echo "BILD $A $(identify -format %wx%h "$A")"
rm -rf $T
