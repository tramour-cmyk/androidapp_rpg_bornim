# bild.sh <stand> <name> <bew> <zeit> <dreh> [weitere Schalter]
s=$1; n=$2; b=$3; z=$4; d=$5; shift 5
cd /home/user/g/$s && VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a -s "-screen 0 1080x2340x24" ~/godot/godot --path . --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 -s res://tests/passform_bild.gd -- --aus=/home/user/bild --name=${s}_$n --volk=DWARF --g=w --herkunft=Wanderer --stuecke=hood,chain_mail,cloak --statur=kraeftig --bew=$b --zeit=$z --dreh=$d --eigen=1 --weit=2.6 --blick=0.7 "$@" 2>&1 | grep -E "PASSBILD|SCRIPT ERROR" 
