#!/bin/bash
# 2045 Beleg aus den Rohbildern von godot/tests/kutte_bild_2045.gd (ImageMagick, aus kutte_haut_bild_2031.sh): 2045-kutte.png.
#   oben je Spalte ein Fall (alt links, neu rechts): Erschaffung am Handy (540x1170, halb) mit rotem Pfeil neben der Figur auf die Stelle,
#   darunter vorn, Seite, Hieb-Endbild (Spielfigur, Toon-Licht, Tusche, Schatten); unten 5 Voelker x Mann/Frau neu (Erschaffung, vorn).
#   Schrift im schwarzen Rand: Volk, Figur, Stueck, Dreiecke, Commit.
# Aufruf: [K_PRUEF=<Pruefung>] tools/godot/kutte_bild_2045.sh <roh mit marken.txt> <ziel> <commit neu> <commit alt (main)>
set -e
R=$1; Z=$2; C=$3; M=$4
mkdir -p $Z
T=$(mktemp -d)
GOLD='#D4AF6A'
schild() {   # Bild, Text, Ausgabe[, Mindesthoehe]: Schrift im schwarzen Rand, nie beschnitten
  local w; w=$(identify -format %w "$1")
  convert -background black -fill "$GOLD" -pointsize 14 -size $((w - 12))x -gravity center caption:"$2" -bordercolor black -border 6x5 $T/cap.png
  local h; h=$(identify -format %h $T/cap.png)
  if [ -n "$4" ] && [ $h -lt $4 ]; then convert $T/cap.png -background black -gravity center -extent ${w}x$4 $T/cap.png; fi
  convert $T/cap.png "$1" -background black -gravity center -append "$3"
}
dreieck() { grep -a "^DREIECKE $1 " $R/marken.txt | tail -1 | awk '{print $3}'; }
spalte() {   # Fall, Titel, Mindesthoehe, Ansichten..., Ausgabe ist $T/sp_<fall>.png
  local f=$1 titel=$2 mh=$3; shift 3
  set -- $(grep -a "^MARKE ${f}_spiel.png " $R/marken.txt | tail -1 | cut -d' ' -f3,4) "$@"
  local kx=$1 ky=$2; shift 2
  convert $R/${f}_spiel.png -stroke red -strokewidth 4 -draw "line $((kx+130)),$((ky-40)) $((kx+60)),$((ky-6))" \
    -fill red -draw "polygon $((kx+48)),$((ky)) $((kx+66)),$((ky+4)) $((kx+62)),$((ky-14))" -resize 50% $T/s.png
  schild $T/s.png "$titel; Spielkamera (Handy 540x1170); $(dreieck $f) Dreiecke sichtbar; $([ "${f}" = kutte_alt ] && echo "$M" || echo "$C")" $T/a_$f.png $mh
  local teile=($T/a_$f.png)
  for an in "$@"; do
    convert $R/${f}_${an}.png -resize 270x $T/v.png
    case $an in hieb) lt="Hieb-Endbild";; stehen2) lt="Ruhe Stehen_2 (Bild 1/6)";; umhang) lt="mit Umhang, hinten seitlich";; seite) lt="Seite";; *) lt="$an";; esac
    schild $T/v.png "$lt" $T/b_${f}_$an.png
    teile+=($T/b_${f}_$an.png)
  done
  convert "${teile[@]}" -background black -gravity north -append $T/sp_$f.png
}
spalte kutte_alt "Mensch Mann Klosterschueler; alt: Novizenkutte (wie main)" 110 vorn seite hieb stehen2 umhang
spalte kutte_neu "Mensch Mann Klosterschueler; neu: Kutte MH_KUTTE (suits02 donitz_monk_robe + _hood)" 110 vorn seite hieb stehen2 umhang
convert $T/sp_kutte_alt.png $T/sp_kutte_neu.png -background black -gravity north +append $T/oben.png
unten=()
for v in "HUMAN Mensch" "ELF Elf" "DWARF Zwerg" "HALFLING Huegelvolk" "HALF_ORC Orkbluetiger"; do
  set -- $v
  for g in m w; do
    spalte traeger_${1}_$g "$2 $([ $g = m ] && echo Mann || echo Frau) Klosterschueler; neu: Kutte" 92 vorn
    unten+=($T/sp_traeger_${1}_$g.png)
  done
done
convert "${unten[@]:0:5}" -background black -gravity north +append $T/u1.png
convert "${unten[@]:5:5}" -background black -gravity north +append $T/u2.png
convert $T/oben.png $T/u1.png $T/u2.png -background black -gravity center -append $T/g0.png
w=$(identify -format %w $T/g0.png)
convert -background black -fill "$GOLD" -pointsize 13 -size $((w - 12))x -gravity west caption:"neu: Kutte 3.000 Dreiecke, Bild 1024x1024; Figur mit Kutte $(dreieck kutte_neu) Dreiecke sichtbar, alt Novizenkutte $(dreieck kutte_alt): Abweichung Modellregel 6 (hoechstens 6.000), kein Ausduennen (Pruefer 25.11., 18:08). Haar unter der Kapuze, Beine unter dem Rock, Arme der Tracht verdeckt. Unten alle Traeger von novice_habit, 5 Voelker x Mann/Frau, vorn. Pruefung kutte_2045: ${K_PRUEF:-?}. Lizenz CC0 (Donitz; Seite, Paketdatei, .mhclo). Commit neu $C, alt wie main $M" -bordercolor black -border 6x6 $T/fuss.png
convert $T/g0.png $T/fuss.png -background black -append $T/g1.png
schild $T/g1.png "2045 Kutte am Gegenstand novice_habit (Klosterschueler): oben Mensch Mann, links alt, rechts neu, vorn, Seite, Hieb-Endbild, Ruhe Stehen_2, mit Umhang; unten neu fuer 5 Voelker x Mann/Frau; Spiel-Shader mit Tusche und Schatten" $T/g2.png
convert $T/g2.png -bordercolor black -border 6 $Z/2045-kutte.png
echo "BILD $Z/2045-kutte.png $(identify -format %wx%h $Z/2045-kutte.png)"
rm -rf $T
