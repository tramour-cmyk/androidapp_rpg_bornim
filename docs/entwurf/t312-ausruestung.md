# Ausrüstung · Build 312 · Version folgt · Testbuild Zustandsbalken und Borins offene Liste (3.5)
E Ausrüstung · Ausrüstung (Handy 3.5) · 07.12., 20:05 · [APK bornim-0.348.700-build-312.apk (Lauf rot an bekannten Tests)](https://github.com/tramour-cmyk/androidapp_rpg_bornim/actions/runs/47913484055/artifacts/16108185555)

Rot, bekannt, nicht melden: biss_1284, biss_2071, wolf_mess_438, wege_15894; dreh_1072 und tod_ragdoll_1215 (zuständig Kampf)

Gegengelesen: Chef 07.12., 20:14 („Prüfliste 312 passt, ergänze 312.6 mit zustand=0 (Defekt)“); einen Prüfer gibt es nicht (CLAUDE.md 8).

Testbuild aus `claude/build-312`. Neu seit 308: Der Balken am Bild zeigt den Zustand nach Punkten (Länge 0 bis 100), die Farbe die Stufe: grau ab „Benutzt“, gelb bei „Beschädigt“, rot kurz vor kaputt. Er steht immer da, auch an makellosen Stücken (Chef 07.12., 17:09). Bei Borin bleibt die Liste nach einem geflickten Stück offen; danach erscheint sein Knopf wieder (Chef 07.12., 19:57).

Ein Weg: über Build 308 installieren; im Reiter „Test“ je Zeile → „Lage herstellen“. Fehlt Gold: Reiter „Test“ → „Gold“.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 312.1 | Ausrüstung | 3.5 | Handy | Zeile 312.1 → „Lage herstellen“ (alles Angelegte makellos, 100 von 100); Tasche öffnen | An Waffe und Rüstung ein voller grauer Balken unten am Bild; an Ringen und Amuletten keiner | Kein Balken, oder er ist nicht voll |
| 312.2 | Ausrüstung | 3.5 | Handy | Zeile 312.2 → „Lage herstellen“ (alles Angelegte bei 70 von 100); Tasche öffnen | Grauer Balken gut zwei Drittel lang, „Benutzt“ | Balken voll, leer oder farbig |
| 312.3 | Ausrüstung | 3.5 | Handy | Zeile 312.3 → „Lage herstellen“ (bei 30 von 100); Tasche öffnen | Gelber Balken knapp ein Drittel lang, „Beschädigt“ | Balken grau oder rot, oder so lang wie in 312.2 |
| 312.4 | Ausrüstung | 3.5 | Handy | Zeile 312.4 → „Lage herstellen“ (bei 5 von 100); Tasche öffnen | Roter, ganz kurzer Balken, „Beschädigt“ | Balken gelb oder lang |
| 312.5 | Ausrüstung | 3.5 | Handy | Zeile 312.5 → „Lage herstellen“ (vor dem Gasthaus, alles bei 30); hinein zu Borin, „Kannst du mein Zeug flicken?“, ein Stück nach dem anderen flicken | Nach jedem Stück bleibt die Liste offen, ohne das geflickte Stück; nach dem letzten sagt Borin einen Satz wie „Da. Wie neu. …“, darunter wieder „Kannst du mein Zeug flicken?“ und „Nicht jetzt“ | Die Liste geht nach einem Stück zu, oder nach dem letzten endet das Gespräch |
| 312.6 | Ausrüstung | 3.5 | Handy | Zeile 312.6 → „Lage herstellen“ (alles Angelegte bei 0 von 100); Tasche öffnen | Bilder grau, leere Spur mit rotem Rahmen statt Balken, „Defekt“ | Bilder farbig, ein Balken zu sehen, oder kein roter Rahmen |

## Lagen

- 312.1: station=Garrick zustand=100
- 312.2: station=Garrick zustand=70
- 312.3: station=Garrick zustand=30
- 312.4: station=Garrick zustand=5
- 312.5: ort=village:6:6:UP zustand=30
- 312.6: station=Garrick zustand=0

## Ergebnis

Chef 08.12., 07:06:
- 312.1 ✓
- 312.2 ✓
- 312.3 ✓
- 312.4 ✓
- 312.5 ✓
- 312.6 ✓
