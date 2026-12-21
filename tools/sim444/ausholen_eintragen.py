#!/usr/bin/env python3
# Chef 21.12. (Fund 1): trägt ein, an welcher Stelle der Bewegung „Hieb“ ein Gegner die Waffe oben hält (godot/tests/ausholen_mess.gd,
# Zeilen „AUSHOLEN <Modell[:Kit]> <von> <bis>“), nach werte.json arena.ausholen_je_art. Keine Zahl von Hand. Was die Messdatei nicht
# nennt, bleibt stehen.
# Aufruf im Repo: python3 tools/sim444/ausholen_eintragen.py Messdatei
import json, os, sys

WERTE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'werte.json')

d = lambda x: json.dumps(x, ensure_ascii=False, separators=(',', ':'))
A = json.load(open(WERTE, encoding='utf-8'))['arena']
alt = A.get('ausholen_je_art', {})
neu = {}
for z in open(sys.argv[1], encoding='utf-8', errors='replace'):
    if z.startswith('AUSHOLEN '):
        _, key, von, bis = z.split()
        neu[key] = [float(von), float(bis)]
if not neu:
    sys.exit('keine AUSHOLEN-Zeilen in ' + sys.argv[1])
alt.update(neu)

zeilen = open(WERTE, encoding='utf-8').read().split('\n')
ab = zeilen.index('  "arena": {')
kopf = '    "ausholen_je_art": {'
if kopf in zeilen:
    i = zeilen.index(kopf)
    del zeilen[i:zeilen.index('    },', i) + 1]
block = [kopf]
for n, k in enumerate(sorted(alt)):
    block.append('      %s: %s%s' % (d(k), d(alt[k]), ',' if n < len(alt) - 1 else ''))
zeilen[ab + 1:ab + 1] = block + ['    },']
open(WERTE, 'w', encoding='utf-8', newline='\n').write('\n'.join(zeilen))
json.load(open(WERTE, encoding='utf-8'))
print('ausholen_je_art: %d Einträge, neu gemessen: %s' % (len(alt), ', '.join('%s %s' % (k, neu[k]) for k in sorted(neu))))
