#!/bin/bash
# Rücken-Umhang 552: baut die Umhänge je Tracht des Helden (50) (umhang_552.py, Eigenbau: Netz und Knochen entstehen im Skript, der gebaute Held wird nur
# vermessen) nach godot/figuren/umhang_<Tracht>.bin und trägt die Maße je Tracht in godot/daten/umhang.json („masse“) ein; die
# übrigen Zahlen dort (Feder, Fall, Schild, Stoff) bleiben. Braucht die gebauten Helden in godot/daten (held_*.bin, held-klassen.json).
# Neu bauen, wenn sich Körper oder Tracht des Helden ändern; danach tests/umhang_552.gd.
#   BLENDER=<blender> tools/blender348/v3/umhang_552.sh [Tracht …]
set -e
R="$(cd "$(dirname "$0")/../../.." && pwd)"
A="$(mktemp -d)"
"${BLENDER:-blender}" -b -P "$R/tools/blender348/v3/umhang_552.py" -- "$R/godot/daten" "$A" "$@" 2>&1 | grep -E "^BUILT|ALL_BUILT|Error|Traceback"
cp "$A"/umhang_*.bin "$R/godot/figuren/"
python - "$A/umhang_masse.json" "$R/godot/daten/umhang.json" "$@" <<'PY'
import json, sys
m = json.load(open(sys.argv[1], encoding='utf-8'))
k = json.load(open(sys.argv[2], encoding='utf-8'))
for v in m.values():
    for x in ('key', 'bones'): v.pop(x, None)
k['masse'] = dict(k.get('masse', {}), **m) if len(sys.argv) > 3 else m
open(sys.argv[2], 'w', encoding='utf-8', newline='\n').write(json.dumps(k, ensure_ascii=False, indent=1) + '\n')
PY
rm -rf "$A"
