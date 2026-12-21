#!/usr/bin/env python3
# Chef 21.12. („Schild zur Waffe führen“): trägt ein, wie nah die Waffe eines Gegners im Bild dem Schild des Ziels kommt, je Hieb und
# Abwehrbewegung (godot/tests/schild_naehe_mess.gd, Zeilen „SCHILDNAEHE <Angreifer> <Ziel> <Hieb> <Abwehr> <m>“), nach werte.json
# arena.schild_naehe_je_art: der Mittelwert je Angreifer, Ziel, Hieb und Abwehr. Keine Zahl von Hand. Was die Messdateien nicht nennen,
# bleibt stehen.
# Aufruf im Repo: python3 tools/sim444/schild_naehe_eintragen.py Messdatei [Messdatei …]
import json, os, sys

WERTE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'werte.json')
STELLEN = 2     # Nachkommastellen der Mittelwerte (cm)

d = lambda x: json.dumps(x, ensure_ascii=False, separators=(',', ':'))
A = json.load(open(WERTE, encoding='utf-8'))['arena']
alt = A.get('schild_naehe_je_art', {})
werte = {}
for datei in sys.argv[1:]:
    for z in open(datei, encoding='utf-8', errors='replace'):
        if z.startswith('SCHILDNAEHE '):
            _, wer, ziel, hieb, wehr, m = z.split()
            werte.setdefault(wer, {}).setdefault(ziel, {}).setdefault(hieb, {}).setdefault(wehr, []).append(float(m))
if not werte:
    sys.exit('keine SCHILDNAEHE-Zeilen')
for wer in werte:
    for ziel in werte[wer]:
        for hieb in werte[wer][ziel]:
            neu = {w: round(sum(v) / len(v), STELLEN) for w, v in sorted(werte[wer][ziel][hieb].items())}
            alt.setdefault(wer, {}).setdefault(ziel, {}).setdefault(hieb, {}).update(neu)

zeilen = open(WERTE, encoding='utf-8').read().split('\n')
ab = zeilen.index('  "arena": {')
kopf = '    "schild_naehe_je_art": {'
if kopf in zeilen:
    i = zeilen.index(kopf)
    del zeilen[i:zeilen.index('    },', i) + 1]
block = [kopf]
for n, k in enumerate(sorted(alt)):
    block.append('      %s: %s%s' % (d(k), d(alt[k]), ',' if n < len(alt) - 1 else ''))
zeilen[ab + 1:ab + 1] = block + ['    },']
open(WERTE, 'w', encoding='utf-8', newline='\n').write('\n'.join(zeilen))
json.load(open(WERTE, encoding='utf-8'))
print('schild_naehe_je_art: %d Angreifer, neu gemessen: %s' % (len(alt), ', '.join(sorted(werte))))
for wer in sorted(werte):
    for ziel in werte[wer]:
        for hieb in sorted(werte[wer][ziel]):
            print('  %s %s: %s' % (wer, hieb, ', '.join('%s %.2f (%d)' % (w, sum(v) / len(v), len(v)) for w, v in sorted(werte[wer][ziel][hieb].items(), key=lambda x: sum(x[1]) / len(x[1])))))
