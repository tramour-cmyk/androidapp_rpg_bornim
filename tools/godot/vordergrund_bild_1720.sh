#!/bin/bash
# 1720 Bild alt | A | B je Stelle aus dem Artefakt des Laufs (bilder/vorn1720/<schalter>/<stelle>.png, tests/vordergrund_1720.gd).
# Spielkamera 540x1170 (halb), Vordergrundflaeche rot umrandet: wo sich alt und B (ausgeblendet) unterscheiden.
# Je Stelle ein Bild <ziel>/1720-<stelle>.webp. Aufruf: tools/godot/vordergrund_bild_1720.sh <ordner vorn1720> <ziel> <commit> <lauf>
set -e
R=$1; Z=$2; C=$3; L=$4
T=$(mktemp -d); mkdir -p $Z
GOLD='#D4AF6A'
NAMEN=("wald_11_19:Wald 11/19" "tiefwald_9_12:Tiefer Wald 9/12" "hoehle_krogg:Höhle Krogg" "hoehle_10_9:Höhle 10/9, Fackel"
  "dorf_12_12:Dorf 12/12" "dorf_blatt_19_15:Dorf, Kamera 19/15, Held 25/9")
zahl() { awk 'NR==1{printf "%d von %d Bodenpunkten in Sicht schwarz", $1, $2}' "$1"; }
reihen=()
for e in "${NAMEN[@]}"; do
  s=${e%%:*}; ort=${e#*:}
  [ -f $R/alt/$s.png ] || continue
  # Vordergrund: Unterschied alt gegen B ueber 12 %, geglaettet, als roter Rand
  convert $R/alt/$s.png $R/vorn_B/$s.png -compose difference -composite -colorspace gray -threshold 12% \
    -morphology open disk:2 -morphology close disk:6 $T/maske.png
  convert $T/maske.png -morphology edge disk:2 -fill red -opaque white -transparent black $T/rand.png
  zeile=()
  for v in alt:alt vorn_A:A vorn_B:B; do
    d=${v%%:*}; n=${v#*:}
    convert $R/$d/$s.png $T/rand.png -composite -resize 50% $T/k.png
    convert -background black -fill "$GOLD" -pointsize 13 -size 258x -gravity center \
      caption:"$ort · $n · $(zahl $R/$d/$s.txt)" -bordercolor black -border 6x4 $T/cap.png
    convert $T/cap.png $T/k.png -background black -gravity center -append $T/${s}_$n.png
    zeile+=($T/${s}_$n.png)
  done
  convert "${zeile[@]}" -background black -bordercolor black -border 3x3 +append $T/r.png
  w=$(identify -format %w $T/r.png)
  convert -background black -fill "$GOLD" -pointsize 12 -size $((w - 12))x -gravity west \
    caption:"1720 Vordergrund, $ort. alt: wie main; A: dunkel durchscheinend (Deckkraft 0,5 wie die Durchsicht der Häuser); B: ausgeblendet. Rot umrandet: Vordergrundfläche (alt gegen B verschieden). Spielkamera 540x1170, mittags, ohne Bedienleiste. Stand $C, Lauf $L." \
    -bordercolor black -border 6x6 $T/fuss.png
  convert $T/r.png $T/fuss.png -background black -append -quality 75 $Z/1720-$s.webp
done
ls -l $Z
