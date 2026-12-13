# inst.sh <stand> [quelle-godot] -> /home/user/g/<stand> (Kopie des Godot-Ordners mit den Modellen des Stands)
s=$1; Q=${2:-/home/user/androidapp_rpg_bornim/godot}; Z=/home/user/g/$s; K=/home/user/st/$s
rm -rf $Z; cp -al $Q $Z; D=$Z/daten
for f in $K/held_*.glb $K/schrank_*.glb; do [ -f "$f" ] || continue; n=$(basename $f .glb); cp --remove-destination $f $D/$n.bin; done
for n in haare haare_w bewegungen; do cp --remove-destination $K/$n.glb $D/$n.bin; done
cp --remove-destination $K/held-klassen.json $D/
cp --remove-destination /home/user/androidapp_rpg_bornim/tools/sim444/werte.json $D/ 2>/dev/null
echo "INST $s $(ls $D/held_*.bin | wc -l) Helden, $(ls $D/schrank_*.bin 2>/dev/null | wc -l) Schrankteile"
