# reihe.sh <datei mit Zeilen "stand herkunft VOLK g [zusatz schalter…]"> [parallel]
P=${2:-3}
grep -v '^#' $1 | grep . | xargs -P $P -L 1 /home/user/emil/mess.sh
echo "REIHE $1 FERTIG"
