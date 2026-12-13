# mess.sh <stand> <herkunft wanderer|wache> <VOLK> <g> [name-zusatz] [weitere Schalter …]
s=$1; h=$2; v=$3; g=$4; z=${5:-}; shift 4; [ $# -gt 0 ] && shift
L=/home/user/log/m/$s; mkdir -p $L
if [ $h = wache ]; then A="--herkunft=Wachsoldat --stuecke=shield"; else A=""; fi
cd /home/user/g/$s/.. 
~/godot/godot --headless --path /home/user/g/$s -s res://tests/passform_mess.gd -- --volk=$v --g=$g $A "$@" > $L/${h}_${v}_${g}${z}.log 2>&1
