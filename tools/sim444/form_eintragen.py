#!/usr/bin/env python3
# 2.3 Vorstoß B (Chef 10.12., 06:09): trägt die Körperformen aus der Messung (godot/tests/mass_2188.gd, Zeilen „FORMJ <Schlüssel>
# <JSON>“ in tools/sim444/mass_2188_mess.txt) nach werte.json arena.form_je_art ein. Keine Zahl von Hand.
# Aufruf im Repo: python3 tools/sim444/form_eintragen.py [Messdatei]
import json, os, sys

HIER = os.path.dirname(os.path.abspath(__file__))
MESS = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HIER, 'mass_2188_mess.txt')
WERTE = os.path.join(HIER, 'werte.json')

formen = {}
for z in open(MESS, encoding='utf-8'):
    if z.startswith('FORMJ '):
        _, rest = z.rstrip('\n').split(' ', 1)
        key, js = rest[:rest.index(' {')], rest[rest.index(' {') + 1:]     # Schlüssel mit Leerzeichen kommen nicht vor, Bindestrich schon
        formen.setdefault(key, json.loads(js))
if not formen:
    sys.exit('keine FORMJ-Zeilen in ' + MESS)

HINWEIS = ('Vorstoß B (Chef 10.12., 06:09): Körperform je Figur für die Ebene, gemessen mit godot/tests/mass_2188.gd (Zeilen FORMJ in '
           'tools/sim444/mass_2188_mess.txt), eingetragen mit tools/sim444/form_eintragen.py, nie von Hand. Kapseln [vor, seit, hoch, vor, seit, hoch, r] '
           'in m im eigenen Raum (vor = Blickrichtung, seit = eigenes +x, hoch über dem Boden). koerper: Körper als Ziel in der Kampfhaltung (Rumpf, '
           'Kopf, Schenkel); kampf, abwehr: Schild und Waffe je Haltung (abwehr: Schild vorgestoßen); angriffe: je Angriffsbewegung das Bild mit der '
           'weitesten Spitze: spitze (Klinge oder Kopf, Kiefer, Zunge), leib (eigener Körper mit Schild), biss (Biss oder Hieb), t (s der Bewegung). '
           '438a (11.12.): glieder: Unterschenkel und Arme des Menschen (ohne Schildarm); wehr: je Abwehrbewegung im Bild des Kontakts (t) '
           'koerper, glieder, schild, waffe, nur Bewegungen, in denen Schild und Waffe nicht in der eigenen Haut stecken; ebene.gd vorstoss '
           'wählt daraus die Abwehr zum Treffer und zum Fehlangriff')

# werte.json ist von Hand gesetzt (eine Zeile je Schlüssel): nur die beiden Zeilen im Abschnitt arena ersetzen, sonst nichts anfassen
zeilen = open(WERTE, encoding='utf-8').read().split('\n')
ab = zeilen.index('  "arena": {')
bis = next(i for i in range(ab, len(zeilen)) if zeilen[i] == '  },')
kopf = [z for z in zeilen[ab:bis] if not z.startswith('    "_form_je_art"')]
if any(z.startswith('    "form_je_art"') for z in kopf):     # alten Block samt seinen Zeilen entfernen
    i = next(i for i, z in enumerate(kopf) if z.startswith('    "form_je_art"'))
    j = next(j for j in range(i, len(kopf)) if kopf[j].rstrip(',') == '    }')
    del kopf[i:j + 1]
if kopf[-1].endswith(','):
    kopf[-1] = kopf[-1][:-1]
neu = ['    "_form_je_art": ' + json.dumps(HINWEIS, ensure_ascii=False) + ',', '    "form_je_art": {']
keys = sorted(formen)
for n, k in enumerate(keys):
    neu.append('      %s: %s%s' % (json.dumps(k, ensure_ascii=False), json.dumps(formen[k], ensure_ascii=False, separators=(', ', ': ')), ',' if n < len(keys) - 1 else ''))
neu.append('    }')
kopf[-1] += ','
zeilen[ab:bis] = kopf + neu
open(WERTE, 'w', encoding='utf-8').write('\n'.join(zeilen))
json.load(open(WERTE, encoding='utf-8'))
print('form_je_art: %d Figuren' % len(formen))
