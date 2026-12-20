#!/usr/bin/env python3
# (10) Chef 20.12., 17:11: trägt den gemessenen Schwung der Waffenhiebe (godot/tests/schwung_mess.gd, Zeilen „SCHWUNG <Modell[:Kit]> <JSON>“)
# nach werte.json arena.schwung_je_art ein, die Arme der Gegner (Zeilen „ARME …“) nach arena.arme_je_art, die Abwehr des Helden über die Zeit
# (Zeilen „WEHR …“, Chef 20.12. Kontakt Objekt gegen Objekt) nach arena.wehr_bahn_je_art. Keine Zahl von Hand. Was die Messdatei nicht nennt, bleibt stehen.
# Aufruf im Repo: python3 tools/sim444/schwung_eintragen.py Messdatei
import json, os, sys

WERTE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'werte.json')
MIT_KIT = ('Goblin:', 'Kobold:')     # je Nummer eine andere Ausrüstung (arena.kit_je_nr); die übrigen Arten unter ihrem Namen

d = lambda x: json.dumps(x, ensure_ascii=False, separators=(',', ':'))
A = json.load(open(WERTE, encoding='utf-8'))['arena']
alt = A.get('schwung_je_art', {})
arme = A.get('arme_je_art', {})
wehr = A.get('wehr_bahn_je_art', {})
neu = {}
for z in open(sys.argv[1], encoding='utf-8'):
    if z.startswith('SCHWUNG '):
        _, key, js = z.rstrip('\n').split(' ', 2)
        hiebe = json.loads(js)
        if not key.startswith('held:') and not key.startswith(MIT_KIT):
            key = key.split(':')[0]
            hiebe = {n: {'bahn': h['bahn'], 's': h['s']} for n, h in hiebe.items() if n == 'Hieb'}     # Schlagform steht in form_je_art
        neu[key] = hiebe
    elif z.startswith('WEHR '):
        _, key, js = z.rstrip('\n').split(' ', 2)
        wehr[key] = json.loads(js)
    elif z.startswith('ARME '):
        _, key, js = z.rstrip('\n').split(' ', 2)
        arme[key if key.startswith(MIT_KIT) else key.split(':')[0]] = json.loads(js)
if not neu:
    sys.exit('keine SCHWUNG-Zeilen in ' + sys.argv[1])
alt.update(neu)

zeilen = open(WERTE, encoding='utf-8').read().split('\n')
ab = zeilen.index('  "arena": {')
for name, was in (('schwung_je_art', alt), ('arme_je_art', arme), ('wehr_bahn_je_art', wehr)):
    kopf = '    "%s": {' % name
    if kopf in zeilen:
        i = zeilen.index(kopf)
        del zeilen[i:zeilen.index('    },', i) + 1]
    block = [kopf]
    for n, k in enumerate(sorted(was)):
        block.append('      %s: %s%s' % (d(k), d(was[k]), ',' if n < len(was) - 1 else ''))
    zeilen[ab + 1:ab + 1] = block + ['    },']
open(WERTE, 'w', encoding='utf-8', newline='\n').write('\n'.join(zeilen))
json.load(open(WERTE, encoding='utf-8'))
print('schwung_je_art: %d Einträge, neu gemessen: %s' % (len(alt), ', '.join(sorted(neu))))
