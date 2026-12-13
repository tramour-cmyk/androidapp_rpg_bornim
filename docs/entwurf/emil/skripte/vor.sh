# einmal: Texturen (OUT/tex) und Waffengang (GANG)
. /home/user/emil/env.sh; cd $REPO; mkdir -p $OUT
bl/bin/python -I tools/blender348/v3/tex.py > /home/user/log/b/tex.log 2>&1 || { tail -20 /home/user/log/b/tex.log; exit 1; }
U=$(find $KAUF -path '*Unreal-Godot*' -name UAL1.glb | sort | head -1); [ -n "$U" ] || U=$(find ~/cc0 -name UAL1_Standard.glb | sort | head -1)
KAUF=$KAUF ZIEL=$U OUT=$RUNNER_TEMP/gang BL=$REPO/bl/bin/python bl/bin/python -I tools/blender348/v3/waffengang.py > /home/user/log/b/gang.log 2>&1 || { tail -20 /home/user/log/b/gang.log; exit 1; }
echo VOR_FERTIG
