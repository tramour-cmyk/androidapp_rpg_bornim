#!/bin/bash
# 2065 Auftrag 5 (5): ein Filmlauf, wolf3 Seed 9, alt 69dacde2c gegen neu 5df06a6eb, Kaufmodelle, Spielkamera, Handygröße.
# Aufruf: PROBE=2065 M=<Bild im Durchgang 2> bash film_2065.sh
set -u
R=/home/user/androidapp_rpg_bornim
S=/tmp/claude-0/-home-user-androidapp-rpg-bornim/156899b1-d446-5d0e-951f-db77599dbd4f/scratchpad/film
mkdir -p $S
M=${M:?}
VOR=${VOR:-75}; NACH=${NACH:-60}        # Bilder vor und nach dem Moment (30/s)
BIS=$((M + NACH + 5)); AB=$((M - VOR - 30))
FONT=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
cd $R
lauf() {   # $1 Name
  SEED=9 DURCHGAENGE=2 BIS_D=2 BIS_N=$BIS FILM_AB=$AB FIGUR=wolf3 timeout 1500 xvfb-run -a ~/godot/godot --path godot \
    --rendering-driver opengl3 --resolution 540x1170 --write-movie $S/$1.avi --fixed-fps 30 -s res://tests/film_dreh_2065.gd \
    > $S/$1.log 2>&1
  echo "$1 exit $?"
}
git diff --quiet 5df06a6eb HEAD -- godot/kampf godot/regeln || { echo "Spielcode nicht 5df06a6eb"; exit 1; }
lauf neu
git show 69dacde2c:godot/kampf/figur.gd > godot/kampf/figur.gd
lauf alt
git checkout -- godot/kampf/figur.gd
git diff --stat
# Moment je Film vom Ende her (gezeichnet wird ab FILM_AB bis zum Schluss)
schnitt() {   # $1 Name -> $1.mp4 (VOR+NACH Bilder um M)
  local n=$(ffprobe -v error -count_frames -select_streams v:0 -show_entries stream=nb_read_frames -of csv=p=0 $S/$1.avi)
  local pm=$(grep "^DREHFILM 2 $M " $S/$1.log | head -1 | awk '{print $4}')
  local pe=$(grep "^DREHFILM 2 " $S/$1.log | tail -1 | awk '{print $4}')
  local i=$((n - 1 - (pe - pm)))
  echo "$1 Bilder $n Moment-Index $i (Prozessbild $pm, Ende $pe)"
  ffmpeg -v error -y -i $S/$1.avi -vf "select='between(n,$((i - VOR)),$((i + NACH - 1)))',setpts=N/30/TB" -an -r 30 $S/$1-cut.mp4
}
schnitt neu
schnitt alt
TXT="fontfile=$FONT:fontcolor=white:borderw=4:bordercolor=black:fontsize=34:x=(w-tw)/2"
ffmpeg -v error -y -i $S/alt-cut.mp4 -i $S/neu-cut.mp4 -filter_complex \
  "[0:v]drawtext=$TXT:y=h-150:text='ALT 69dacde2c',drawtext=$TXT:y=h-105:fontsize=28:text='wolf3 Seed 9'[a];\
   [1:v]drawtext=$TXT:y=h-150:text='NEU 5df06a6eb',drawtext=$TXT:y=h-105:fontsize=28:text='wolf3 Seed 9'[b];\
   [a][b]hstack,drawbox=x=538:y=0:w=4:h=ih:color=yellow@1:t=fill[c];[c]split=3[c1][c2][c3];[c1][c2][c3]concat=n=3:v=1:a=0[v]" \
  -map "[v]" -c:v libx264 -pix_fmt yuv420p -crf 20 $S/2065-alt-neu.mp4
ffprobe -v error -show_entries format=duration -of csv=p=0 $S/2065-alt-neu.mp4
# Einzelbilder zum eigenen Prüfen: jedes 10. Bild des Ausschnitts, je Seite
ffmpeg -v error -y -i $S/2065-alt-neu.mp4 -vf "select='lt(n,$((VOR + NACH)))*not(mod(n,10))',scale=540:-1,tile=5x3" -frames:v 1 $S/tafel.png
ffmpeg -v error -y -i $S/2065-alt-neu.mp4 -vf "select='eq(n,$((VOR + 45)))'" -frames:v 1 $S/gross.png
echo FERTIG
