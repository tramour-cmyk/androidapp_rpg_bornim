#!/bin/bash
# 2029 Nachweis zum Prüfer (Fritz 30.11., 05:39, 2029-Ü41): Helm alt (Bild 2029-helm-eigen, 26.11., Stand 852829fe5, Kacheln 270 px
# unverkleinert aus eaff8bcb3) gegen neu (kopfteil_bild_2029.gd ARTEN=bart,nacken, Spalte A, auf 270 px), gleiche Kamera, gleiche Größe;
# darunter der Helm dreifach; unten je Bart ein Kopfausschnitt (bart alt = Bart_Breit „Langbart“, neu = Bart_Wikinger „Struppbart“).
# Aufruf im Hauptordner: bash tools/godot/kopfteil_nachweis_2029.sh <roh> <ziel> <commit des Laufs>
set -e
R=$1; Z=$2; C=$3
T=$(mktemp -d); mkdir -p $Z
GOLD='#D4AF6A'
git show eaff8bcb3:docs/chefsache/bilder/2029-helm-eigen.webp > $T/alt.webp
schild() {   # Bild, Text, Ausgabe
  convert -font DejaVu-Sans -background black -fill "$GOLD" -pointsize 14 -size 258x -gravity center caption:"$2" -bordercolor black -border 6x4 $T/cap.png
  convert $T/cap.png "$1" -background black -gravity center -append "$3"
}
convert $T/alt.webp -crop 270x270+276+1323 +repage $T/o_seite.png
convert $T/alt.webp -crop 270x270+276+1623 +repage $T/o_hinten.png
for v in seite hinten; do convert $R/nacken_A_$v.png -resize 270x270 $T/n_$v.png; done
declare -A BOX=([seite]="90x90+95+50" [hinten]="90x90+105+55")
z1=(); z2=()
for v in seite hinten; do
  for w in o n; do
    [ $w = o ] && txt="alt 26.11. (852829fe5), Kopf $v" || txt="neu ($C), Kopf $v"
    schild $T/${w}_$v.png "$txt" $T/a_${w}_$v.png; z1+=($T/a_${w}_$v.png)
    convert $T/${w}_$v.png -crop ${BOX[$v]} +repage -filter point -resize 300% $T/d.png
    schild $T/d.png "Helm dreifach, $([ $w = o ] && echo alt || echo neu), $v" $T/b_${w}_$v.png; z2+=($T/b_${w}_$v.png)
  done
done
z3=()
for f in "alt:Langbart" "neu:Struppbart"; do
  w=${f%%:*}; n=${f#*:}
  for v in vorn seite; do
    convert $R/bart_${w}_$v.png -resize 270x270 $T/v.png; schild $T/v.png "Zwerg Mann, $n, $v" $T/c_${w}_$v.png; z3+=($T/c_${w}_$v.png)
  done
done
convert "${z1[@]}" -background black +append $T/r1.png
convert "${z2[@]}" -background black +append $T/r2.png
convert "${z3[@]}" -background black +append $T/r3.png
convert $T/r1.png $T/r2.png $T/r3.png -background black -append $T/ganz0.png
w=$(identify -format %w $T/ganz0.png)
convert -font DejaVu-Sans -background black -fill "$GOLD" -pointsize 14 -size $((w - 12))x -gravity west caption:"Oben: Helm_Templer mit Haarkappe (A), Kopfausschnitt mit Spiel-Shader und Tusche, gleiche Kamera und Größe (270 px). alt: Kacheln aus 2029-helm-eigen (eaff8bcb3, WebP), neu: Lauf am Rechner mit Stand $C. Mitte: Helm dreifach (Bildpunkte vergrößert). Unten: Bart nach der Wahl, Langbart = Bart_Breit mit Schnauzbart, Struppbart = Bart_Wikinger mit Schnauzbart; Dreiecke Helm 800, Bart_Wikinger 799; Bild Helm 1024x704, Bart 1024x1024. Stand $C" -bordercolor black -border 6x6 $T/fuss.png
convert $T/ganz0.png $T/fuss.png -background black -append $T/ganz.png
convert -font DejaVu-Sans -background black -fill "$GOLD" -pointsize 16 -size ${w}x -gravity center caption:"2029 Nachweis: Helm alt gegen neu, Langbart und Struppbart" $T/kopf.png
convert $T/kopf.png $T/ganz.png -background black -append -bordercolor black -border 6 $Z/2029-nachweis.png
echo "BILD $Z/2029-nachweis.png"
rm -rf $T
