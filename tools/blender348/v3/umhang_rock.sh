#!/bin/bash
# Rücken-Umhang 552: misst die Rocktiefe der Robenkörper im Stand (godot/tests/umhang_rock_552.gd) und trägt sie als
# masse.<Tracht>.rock_d in godot/daten/umhang.json ein (zweite Sperrfläche des Umhangs, skripte/umhang.gd). Nach jedem Bau der
# Umhänge (umhang_552.sh ersetzt die Maße) und wenn sich die Robe ändert neu laufen lassen; danach tests/umhang_552.gd.
#   GODOT=<godot> tools/blender348/v3/umhang_rock.sh
set -e
R="$(cd "$(dirname "$0")/../../.." && pwd)"
"${GODOT:-godot}" --headless --path "$R/godot" -s res://tests/umhang_rock_552.gd 2>&1 | grep -E "^ROCK552|^UMHANGROCK552" | python -c "
import json, sys
p = sys.argv[1]
k = json.load(open(p, encoding='utf-8'))
for z in sys.stdin:
    print(z.rstrip())
    t = z.split()
    if t[0] == 'ROCK552': k['masse'][t[1]]['rock_d'] = [float(t[2]), float(t[3])]
open(p, 'w', encoding='utf-8', newline='\n').write(json.dumps(k, ensure_ascii=False, indent=1) + '\n')
" "$R/godot/daten/umhang.json"
