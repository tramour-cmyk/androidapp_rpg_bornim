# Wetter · Build 316 · Testbuild Regen, Gewitter, Spuren (W3/W4)
Wetter · Quelle · 10.12.


Gegengelesen: Testfragen im Testbuild (Chef 09.12., 19:29); einen Prüfer gibt es nicht (CLAUDE.md 8).

Testbuild aus `claude/project-thread-ks44tx` (main und Quelles Zweig „Wetter und Spuren“). Neu: Regen, Ringe auf Wasser, Spritzer, Blitz und Donner aus dem gekauften Wetterpaket als Schalter im Testmodus; Regen setzt langsam ein und klingt langsam aus (Chef 10.12., 19:53); Fußspuren im nassen Boden, Blut, wo ein Gegner fiel.

Ein Weg: am A56 im Reiter „Test“ je Zeile → „Lage herstellen“, dann den Schalter „Wetter“ (Testmodus) reihum drücken: klar → Schauer → Regen → Gewitter. Grafik: „Menü → System → Grafik“ auf Mittel oder Hoch. Bilder/s: Menü → System → „Gerät zeigen …“.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 316.1 | Ort | W3 | Handy | Zeile 316.1 → „Lage herstellen“ (Dorf, Mittag); Wetter auf „Schauer“, eine Minute stehen, Ton an | Der Regen setzt langsam ein (gut eine halbe Minute) und bleibt leicht; Rauschen wird langsam lauter; Licht wird etwas grauer | Voller Regen von einer Sekunde auf die andere, oder er wird stärker als ein Schauer |
| 316.2 | Ort | W3 | Handy | Weiter wie 316.1; Wetter auf „Regen“, dann auf „Gewitter“, dann auf „klar“ (je eine Minute) | „Regen“ wird langsam heftig; nach „klar“ klingt er langsam aus und hört auf; auf Wasser Ringe, am Boden Spritzer; flüssig | Regen springt an oder hört schlagartig auf; Regen über schwarzem Nebel oder außerhalb der Karte; ruckelt |
| 316.3 | Ort | W3 | Handy | Zeile 316.3 → „Lage herstellen“ (Dorf, 23 Uhr); Wetter auf „Gewitter“, zwei Minuten stehen, Ton an | Nacht bleibt dunkel; Blitze schlagen sichtbar auf freiem Boden ein, nicht im Nebel, nicht in Häusern; Donner kommt 2 bis 4 s nach dem Blitz | Heller grauer Schleier über der Nacht; Licht ohne sichtbaren Blitz; Donner fehlt oder kommt gleichzeitig |
| 316.4 | Ort | W3 | Handy | In 316.2 oder 316.3 bei vollem Regen: Menü → System → „Gerät zeigen …“ → „Kopieren“ und den Text an den Chef; dann Wetter „klar“, noch einmal kopieren | Bilder/s mit Regen kaum unter denen ohne Regen | Deutlich weniger Bilder/s mit Regen |
| 316.5 | Ort | W4 | Handy | Zeile 316.5 → „Lage herstellen“ (Dorf, Mittag); Wetter auf „Regen“, eine Minute warten, dann „klar“; über Weg und Gras laufen | Im nassen Boden bleiben Stiefelabdrücke (links, rechts), nach etwa zwei Minuten verblassen sie; Dorfleute lassen auch Spuren | Keine Spuren, runde Flecken, Spuren auf Steinpflaster, Spuren bleiben ewig |
| 316.6 | Kampf | W4 | Handy | Zeile 316.6 → „Lage herstellen“ (Garrick, Tag); zu einem Rudel gehen, kämpfen, siegen | Zurück auf der Karte liegt dort, wo gekämpft wurde, frisches Blut, das langsam ausläuft und mit der Zeit dunkel wird | Kein Blut, Blut ploppt fertig auf, Blut an anderer Stelle |

## Lagen

- 316.1: ort=village:19:13:DOWN uhr=12:00 ruhig
- 316.3: ort=village:14:12:DOWN uhr=23:00 ruhig
- 316.5: ort=village:7:8:RIGHT uhr=12:00 ruhig
- 316.6: station=Garrick uhr=12:00

## Ergebnis
- 316.1 ✓
- 316.2 ✓
- 316.3 ✗ nicht machbar (Blitz fand mit Nebel nie einen Platz; behoben für 318)
- 316.4 ✓ (A56: Regen 28, klar 24 Bilder/s)
- 316.5 ✓
- 316.6 ✓

Chef 10.12., 21:43 im Chat (A56).
