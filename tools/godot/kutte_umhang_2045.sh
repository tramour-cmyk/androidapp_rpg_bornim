#!/bin/bash
# 2045-Ü8 (Pruefer 29.11., 18:45), 2045-Ü12 (Pruefer 30.11., 08:25: vorher = Felder neu des Bilds vorher, Mann und Frau): 2045-kutte-umhang.png aus den Rohbildern von kutte_bild_2045.gd mit NUR=umhang (ImageMagick).
#   je Zeile Mensch Mann bzw. Frau mit Umhang, hinten seitlich (Stehen_2 3/6): alt (Novizenkutte), vorher (Feld neu aus
#   2045-kutte-umhang.png an <commit vorher>, gleiche Kamera, nur Mann), neu; dazu nah am Ruecken (Guertelhoehe) alt und neu.
#   Roter Pfeil neben der Figur auf die Stelle der Strickspitzen (Bild vorher), Schrift im schwarzen Rand.
# Aufruf: tools/godot/kutte_umhang_2045.sh <roh> <ziel> <commit neu> <commit alt (main)> <commit bild vorher> <commit vorher>
set -e
R=$1; Z=$2; C=$3; M=$4; BV=$5; CV=$6
T=$(mktemp -d)
GOLD='#D4AF6A'
schild() {   # Bild, Text, Ausgabe: Schrift im Rand ueber dem Bild, nie beschnitten, gleiche Hoehe je Zeile (64)
  local w; w=$(identify -format %w "$1")
  convert -background black -fill "$GOLD" -pointsize 14 -size $((w - 12))x -gravity center caption:"$2" -bordercolor black -border 6x5 \
    -gravity center -extent ${w}x64 $T/cap.png
  convert $T/cap.png "$1" -background black -gravity center -append "$3"
}
pfeil() {   # Bild, x, y (Spitze), Ausgabe: Pfeil von links unten
  convert "$1" -stroke red -strokewidth 4 -draw "line $(($2-70)),$(($3+40)) $(($2-14)),$(($3+8))" \
    -fill red -draw "polygon $(($2)),$(($3)) $(($2-22)),$(($3+2)) $(($2-12)),$(($3+16))" "$4"
}
git show $BV:docs/chefsache/bilder/2045-kutte-umhang.png > $T/alt_bild.png
# Felder „neu“ des Bilds vorher (Spalte 3, 400x600): Mann oben, Frau unten
convert $T/alt_bild.png -crop 400x600+806+102 +repage $T/vorher_m.png
convert $T/alt_bild.png -crop 400x600+806+766 +repage $T/vorher_w.png
for g in m w; do
  G=$([ $g = m ] && echo Mann || echo Frau)
  # Pfeil auf die Stelle des Pruefers 30.11., 08:25: Mann Punkte am oberen Ruecken, Frau Balken und Keil vorn unten am Umhangrand
  if [ $g = m ]; then px=118; py=168; st="Punkte am oberen Ruecken"; else px=128; py=388; st="Balken und Keil unten am Umhangrand"; fi
  pfeil $R/umhang_alt_${g}_umhang.png $px $py $T/a.png;  schild $T/a.png "Mensch $G Klosterschueler, alt: Novizenkutte + Umhang; wie main $M" $T/1.png
  pfeil $T/vorher_$g.png $px $py $T/v.png;               schild $T/v.png "Mensch $G, vorher: Kutte + Umhang ($CV, Bild $BV); $st; zweiter Pfeil aus dem Bild vorher" $T/2.png
  pfeil $R/umhang_neu_${g}_umhang.png $px $py $T/n.png;  schild $T/n.png "Mensch $G, neu: Kutte + Umhang, Ecken aus der Messliste unter der Haut; $C" $T/3.png
  pfeil $R/umhang_alt_${g}_umhangnah.png 124 307 $T/an.png; schild $T/an.png "Mensch $G, alt, nah: Ruecken auf Guertelhoehe; $M" $T/4.png
  pfeil $R/umhang_neu_${g}_umhangnah.png 124 307 $T/nn.png; schild $T/nn.png "Mensch $G, neu, nah: Ruecken auf Guertelhoehe, kein Strick vor dem Umhang; $C" $T/5.png
  convert $T/1.png $T/2.png $T/3.png $T/4.png $T/5.png -background black -gravity north +append $T/z_$g.png
done
convert $T/z_m.png $T/z_w.png -background black -append $T/g0.png
w=$(identify -format %w $T/g0.png)
convert -background black -fill "$GOLD" -pointsize 13 -size $((w - 12))x -gravity west caption:"Spielkamera wie Bild 2045-kutte (400x600 je Feld, Spiel-Shader mit Tusche und Schatten), Ruhe Stehen_2 3/6, hinten seitlich 145 Grad; nah: gleiche Richtung, 1,5 m, Mitte 1,0 m. Kutte 2.999 Dreiecke (unveraendert, nur Formschluessel unter_CLOAK neu: Strick hinten unter die Kutte; Ecken, die in Stehen, Stehen_2, Gehen vor dem Umhang lagen, unter die Haut: M 97, W 99); Figur ohne Umhang 13.821 neu gegen 24.819 alt (Bild 2045-kutte). Commit neu $C, alt wie main $M" -bordercolor black -border 6x6 $T/fuss.png
convert $T/g0.png $T/fuss.png -background black -append $T/g1.png
convert -background black -fill "$GOLD" -pointsize 15 -size $((w - 12))x -gravity center caption:"2045-Ue12 Kutte mit Umhang: oben Mensch Mann, unten Mensch Frau; alt, vorher, neu, dazu nah am Ruecken alt und neu; Pfeil oben: Stelle des Pruefers 30.11., 08:25, Pfeil nah: Strick" -bordercolor black -border 6x6 $T/kopf.png
convert $T/kopf.png $T/g1.png -background black -append -bordercolor black -border 6 $Z/2045-kutte-umhang.png
echo "BILD $Z/2045-kutte-umhang.png $(identify -format %wx%h $Z/2045-kutte-umhang.png)"
rm -rf $T
