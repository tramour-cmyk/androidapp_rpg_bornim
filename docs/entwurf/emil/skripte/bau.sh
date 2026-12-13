# bau.sh <stand> [VAR=wert …]  -> /home/user/st/<stand>; Skripte aus $SRC (Vorgabe Repo)
. /home/user/emil/env.sh; s=$1; shift
SRC=${SRC:-$REPO}; cd $SRC
for kv in "$@"; do export "$kv"; done
export TRACHTEN=${TRACHTEN:-WACHE,BAUER}
mkdir -p /home/user/st/$s
( time GANG=$RUNNER_TEMP/gang ZIEL=/home/user/st/$s Q=~/cc0 $REPO/bl/bin/python -I tools/blender348/v3/held_klassen.py ) > /home/user/log/b/$s.log 2>&1
echo "BAU $s Ende $?"; grep -c "^HELDVOLK held" /home/user/log/b/$s.log; grep -E "FEHLER|Traceback|HELD TRACHTEN OK" /home/user/log/b/$s.log | cut -c1-200 | head
