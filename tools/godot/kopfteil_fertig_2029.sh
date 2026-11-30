#!/bin/bash
# 2029 Beleg „2029-fertig“ (Auftrag 29.11., 18:09): ein Lauf am Rechner. Oben drei Ausschnitte der Erschaffung (kopfteil_fertig_2029.gd:
# Elf Mann „Wallend“, Zwerg Mann „Langbart“, „Struppbart“, Handy 540x1170, Pfeil auf den Knopf), unten Wachsoldat mit helmet
# (kopfteil_bild_2029.gd ARTEN=nacken, Spalte A: Spielkamera, Kopf vorn, Seite, hinten, Pfeil auf den Helm). Vorher godot --headless --import.
# Aufruf im Hauptordner: bash tools/godot/kopfteil_fertig_2029.sh <ziel> "<Text Dreiecke und Bildgroesse>"
set -e
Z=$1; DV=$2
G=${GODOT:-$HOME/godot/godot}
C=$(git rev-parse --short=9 HEAD)
R=${ROH:-$(mktemp -d)}; T=$(mktemp -d)
mkdir -p $Z
GOLD='#D4AF6A'
if [ -z "$ROH" ]; then   # ROH=<ordner>: nur neu zusammensetzen
(cd godot && $G --headless --import >/dev/null 2>&1) || true
lauf() {   # Skript, Ausgabe-Log, weitere Umgebung
  (cd godot && env AUS=$R $3 xvfb-run -a -s "-screen 0 540x1170x24" $G --path . --rendering-method mobile --resolution 540x1170 \
    -s res://tests/$1 2>&1 | tee $R/$2.log | grep -a "^MARKE" >> $R/marken.txt) || true
  grep -a "^BILD\|^WORT\|^FALSCH\|KOPFTEIL" $R/$2.log
}
lauf kopfteil_fertig_2029.gd knopf ""
lauf kopfteil_bild_2029.gd nacken ARTEN=nacken
fi
schild() {   # Bild, Text, Ausgabe
  local w; w=$(identify -format %w "$1")
  convert -font DejaVu-Sans -background black -fill "$GOLD" -pointsize 15 -size $((w - 12))x -gravity center caption:"$2" -bordercolor black -border 6x5 $T/cap.png
  convert $T/cap.png "$1" -background black -gravity center -append "$3"
}
pfeil() {   # Bild, x, y (Spitze), Ausgabe: Pfeil von rechts unten
  local x=$2 y=$3
  convert "$1" -stroke red -strokewidth 4 -draw "line $((x+80)),$((y+60)) $((x+14)),$((y+10))" \
    -fill red -draw "polygon $((x+4)),$((y+2)) $((x+26)),$((y+6)) $((x+12)),$((y+22))" "$4"
}
oben=()
for f in "wallend:Elf Mann, Frisur „Wallend“" "langbart:Zwerg Mann, Bart „Langbart“" "struppbart:Zwerg Mann, Bart „Struppbart“"; do
  k=${f%%:*}; txt=${f#*:}
  set -- $(grep -a "^MARKE ${k}_spiel.png knopf " $R/marken.txt | tail -1); kx=$4; ky=$5; kb=$6; kh=$7
  pfeil $R/${k}_spiel.png $((kx + kb - 10)) $((ky + kh / 2)) $T/p.png
  convert $T/p.png -resize 50% $T/h.png
  schild $T/h.png "Erschaffung (Handy 540x1170, halb): $txt" $T/s_$k.png
  oben+=($T/s_$k.png)
done
set -- $(grep -a "^MARKE nacken_A_spiel.png kopf " $R/marken.txt | tail -1); hx=$4; hy=$5
pfeil $R/nacken_A_spiel.png $((hx + 20)) $hy $T/p.png
convert $T/p.png -resize 50% $T/h.png; schild $T/h.png "Spielkamera (Handy, halb): Wachsoldat mit helmet" $T/u_sp.png
unten=($T/u_sp.png)
for an in vorn seite hinten; do
  convert $R/nacken_A_${an}.png -resize 270x270 $T/v.png; schild $T/v.png "Kopf $an" $T/u_$an.png; unten+=($T/u_$an.png)
done
convert "${oben[@]}" -background black -gravity north +append $T/z1.png
convert "${unten[@]}" -background black -gravity north +append $T/z2.png
convert $T/z1.png $T/z2.png -background black -gravity center -append $T/ganz0.png
w=$(identify -format %w $T/ganz0.png)
convert -font DejaVu-Sans -background black -fill "$GOLD" -pointsize 14 -size $((w - 12))x -gravity west caption:"Oben: Knopftext aus STORY-SPIEL [2040.frisur] Vorschlag 1 (Chef 29.11., 14:16 „2040 A“), Kopfteil gewaehlt. Unten: Gegenstand helmet = Helm_Templer (Netz MakeHuman hats02, CC0 nach Chef 29.11., 17:27 „2029 A“; Bild eigen), darunter kurze Haarkappe Hair_Buzzed. $DV. Stand $C" -bordercolor black -border 6x6 $T/fuss.png
convert $T/ganz0.png $T/fuss.png -background black -append $T/ganz.png
schild $T/ganz.png "2029 fertig: drei Kopfteile mit Wort, Templerhelm mit Haarkappe; Spiel-Shader mit Tusche" $T/g.png
convert $T/g.png -bordercolor black -border 6 $Z/2029-fertig.png
echo "BILD $Z/2029-fertig.png"
echo "ROH $R"
rm -rf $T
