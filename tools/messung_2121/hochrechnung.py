#!/usr/bin/env python3
# 2121 (c): Hochrechnung aus beleglauf.txt auf alle Orte. Grundlage je Person: Beleglauf 2 aus 2086 (tools/messung_2086/tabelle.md, Spalte
# „neu“ = Stand 92fd32ddf7). Gewinn je Person aus der GANZZEIT (alt ganz − modular ganz; modular braucht auch mehr für Stoffe, Kopie,
# Bewegungen, Prüfer 14:08), als Anteil ihrer alten glTF-Zeit (lesen und bauen), damit er auf die Größe der Person in 2086 passt; dazu der
# ganze Grundkörper je Geschlecht (mit Stoffen und Mipmaps) einmal je Spielstart (im Dorf, danach Kopie), ebenso im Verhältnis. Lyra in der Höhle, Krogg, Grak, Grimfang,
# Tiere: unverändert (keine Kaufperson oder schon Kopie). Aufruf im Spielrepo: python3 tools/messung_2121/hochrechnung.py
import json, os, re
H = os.path.dirname(os.path.abspath(__file__))
z = {}
for l in open(os.path.join(H, 'beleglauf.txt')):
    m = re.match(r'MODULAR2121 (alt|modular) (\w+) (?:ganz \d+ ms )?(\{.*\})', l)
    if m: z[(m.group(1), m.group(2))] = json.loads(m.group(3))
gl = lambda t: t.get('glTF lesen', 0) + t.get('glTF-Bau', 0)
ganz = lambda t: sum(t.values())
spar = sum(ganz(z[('alt', p)]) - ganz(z[('modular', p)]) for p in ('bram', 'gwenna')) / sum(gl(z[('alt', p)]) for p in ('bram', 'gwenna'))
alt_m = gl(z[('alt', 'bram')]); alt_w = gl(z[('alt', 'gwenna')])
grund = {'M': ganz(z[('modular', 'grund_M')]) / alt_m, 'W': ganz(z[('modular', 'grund_W')]) / alt_w}   # ganzer Grundkörper im Verhältnis
print('Beleglauf (ms, Lavapipe): | Person | alt ganz | modular ganz | alt glTF lesen+Bau | modular glTF lesen+Bau |')
for p in ('bram', 'gwenna'):
    print('| %s | %.0f | %.0f | %.0f | %.0f |' % (p, ganz(z[('alt', p)]), ganz(z[('modular', p)]), gl(z[('alt', p)]), gl(z[('modular', p)])))
for g in 'MW': print('| Grundkörper %s (einmal je Spielstart) | – | %.0f | – | %.0f |' % (g, ganz(z[('modular', 'grund_' + g)]), gl(z[('modular', 'grund_' + g)])))
print('Gewinn ganz je Person = %.3f ihrer alten glTF-Zeit; Grundkörper ganz M %.2f, W %.2f davon' % (spar, grund['M'], grund['W']))
# 2086 tabelle neu
T = open(os.path.join(os.path.dirname(H), 'messung_2086', 'tabelle.md')).read()
kauf = {'jorin': 'M', 'pim': 'M', 'bram': 'M', 'liska': 'W', 'gwenna': 'W', 'rowena': 'W', 'borin': 'M', 'thessa': 'W', 'aldric': 'M',
        'osric': 'M', 'lyra_temple': 'W', 'garrick': 'M', 'morwen': 'W'}
ort_spar = {}
geladen = set()
for l in T.splitlines():
    c = [x.strip() for x in l.split('|')[1:-1]]
    if len(c) == 6 and c[1] in kauf:
        n = [float(x) for x in c[5].split('/')]
        g = n[1] + n[2]
        s = g * spar
        if kauf[c[1]] not in geladen:
            geladen.add(kauf[c[1]]); s -= grund[kauf[c[1]]] * g
        ort_spar[c[0]] = ort_spar.get(c[0], 0) + s
print('| Ort | heute (92fd32ddf7) Laden / Leute, Tiere / Anteil | modular geschätzt Laden / Leute, Tiere / Anteil |')
print('|---|---|---|')
for l in T.splitlines():
    c = [x.strip() for x in l.split('|')[1:-1]]
    if len(c) == 3 and '%' in c[2]:
        lad, lt, _ = [float(x.split()[0]) for x in c[2].split('/')]
        s = ort_spar.get(c[0], 0)
        print('| %s | %.0f / %.0f / %.1f %% | %.0f / %.0f / %.1f %% |' % (c[0], lad, lt, 100 * lt / lad, lad - s, lt - s, 100 * (lt - s) / (lad - s)))
