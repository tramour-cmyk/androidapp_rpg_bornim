# Gemeinsamer Testbuild · Build 319 · Kampfort flüssig, Bodenleben, Rückenschild, Testbuild-Nummer
Kampf · Richard, Welt · Wilhelm, Figuren · Xanthippe, Bau · Quelle · 11.12.


Gegengelesen: Testfragen im Testbuild (Chef 09.12., 19:29); nur ein Testbuild zur Zeit (Chef 10.12., 22:15); jeder Build eine neue Nummer (Chef 11.12., 07:41); einen Prüfer gibt es nicht (CLAUDE.md 8).

Testbuild aus `claude/project-thread-ks44tx` (Quelle, Testbuild-Nummer a761e9419d), zusammengeführt mit Richard `claude/project-thread-11qspd` 19ba1e3b03 (Kegellicht aus, 3D 75 % im Waldkampf, Kampf messen), Wilhelm `claude/project-thread-e0iit3` a94bbcea06 (Bodenleben) und Xanthippe `claude/project-thread-8pai3k` 97cda1a7b3 (Rückenschild); nicht auf main (Sokrates 11.12., 11:33). Fragen aus `fragen-richard-kampfort.md`, `fragen-wilhelm-bodenleben.md` und von Xanthippe.

Vorher im Reiter „Test“ „Bildrate“ anschalten. Der Schalter „Bodenleben“ steht im Reiter „Test“ unter „Welt“ (an, aus, gilt gleich am Ort).

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 319.1 | Bau | 319 | Handy | App starten, Startbildschirm unter dem Firmenzeichen ansehen; dann Menü → System → „Gerät zeigen …“ | Unter dem Firmenzeichen steht „Build 319“, ohne 0.348…; in den Gerätedaten oben „Testbuild: Build 319“ | Nur eine Zahl wie 0.348.… oder eine andere Build-Nummer |
| 319.2 | Kampf | 4.1 | Handy | Zeile 319.2 → „Lage herstellen“ (Probekampf Krogg); einen Kampf spielen, Bildrate im Kampf ablesen | Im Kampf etwa 30 Bilder/s, kein Ruckeln (Build 318: 22) | Deutlich unter 30 Bilder/s oder es ruckelt |
| 319.3 | Kampf | 4.1 | Handy | Wie 319.2, vorher im Reiter „Test“ unter „Welt“ „Kampf messen“ antippen, dann rund 40 s nichts tippen; Bild von „Gerät zeigen“ | Zeile „alles an“ höchstens 33 ms Grafik; Zeile „3D in voller Auflösung“ zeigt, ob es auch mit 100 % reicht (dann zurück auf 100 %) | „alles an“ über 40 ms (die Zeilen zum Laub sagen dann, woran es liegt) |
| 319.4 | Kampf | 4.3 | Handy | Wie 319.2, den Kampfort ansehen | Bild wie in 318, nur etwas weicher; Schrift scharf | Bild verwaschen oder Linien flimmern |
| 319.5 | Welt | Bodenleben | Handy | Zeile 319.5 → „Lage herstellen“ (Garricks Lager im Flüsterwald, Mittag); mit zwei Fingern ganz herauszoomen (weiteste Sicht), 10 s stehen, „Bilder/s“ ablesen; dann im Reiter „Test“ „Bodenleben“ aus, zurück, wieder 10 s stehen und ablesen; beide Zahlen in die Antwort | Mit Bodenleben höchstens 2 Bilder/s weniger als ohne, kein Ruckeln | Mit Bodenleben mehr als 2 Bilder/s weniger, oder es ruckelt |
| 319.6 | Welt | Bodenleben | Handy | Wie 319.5 mit „Bodenleben“ an; zum Lagerfeuer gehen | Der Waldboden hat feine Flecken aus altem Laub und Moos, grau bis dunkelbraun; Kiesel, Zweige, Pilze am Waldrand; Krähen picken nahe dem Feuer und fliegen auf, wenn der Held kommt; ab und zu fällt ein Blatt | Flecken grob oder rostrot, etwas leuchtet ohne Licht, Krähen schweben, zucken oder fehlen |
| 319.7 | Welt | Bodenleben | Handy | Zeile 319.7 → „Lage herstellen“ (Dorf, Mittag); ganz herauszoomen, „Bilder/s“ ablesen, dann „Bodenleben“ aus und wieder ablesen | Mit Bodenleben höchstens 2 Bilder/s weniger; im Dorf Krähen, aber keine Kiesel, Zweige oder Pilze | Mehr als 2 Bilder/s weniger, oder Streu im Dorf |
| 319.8 | Figuren | Rückenschild | Handy | Ausrüstung öffnen, den Helden mit Schild drehen lassen | Der Schild liegt am Rücken an, ohne zu schweben | Der Schild schwebt neben dem Rücken oder steckt im Körper |

## Lagen

- 319.2: probe=KROGG
- 319.3: probe=KROGG
- 319.4: probe=KROGG
- 319.5: ort=forest:9:10:RIGHT uhr=12:00
- 319.6: ort=forest:9:10:RIGHT uhr=12:00
- 319.7: ort=village:11:7:DOWN uhr=12:00
