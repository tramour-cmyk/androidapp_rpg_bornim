# Gemeinsamer Testbuild · Build 320 · Kampfort mit ferner Kulisse, Bodenleben billiger, Garrick späht, Hemd der Leute
Kampf · Richard, Welt · Wilhelm und Ulrich, Figuren · Zacharias, Bau · Wilhelm · 11.12.


Gegengelesen: Testfragen im Testbuild (Chef 09.12., 19:29); nur ein Testbuild zur Zeit (Chef 10.12., 22:15); jeder Build eine neue Nummer (Chef 11.12., 07:41); einen Prüfer gibt es nicht (CLAUDE.md 8).

Testbuild aus `claude/wilhelm-build-320` (main 3dab25e78a), zusammengeführt mit Wilhelm `claude/project-thread-e0iit3` 8d93b76d6e (Bodenleben, Flecken gebacken, Schalter reihum), Richard `claude/project-thread-11qspd` 0941ab946a (ferne Kulisse im Kampfort Wald), Ulrich `claude/project-thread-um0bpz` 81bd961eeb (Garrick späht mit Schritten) und Zacharias `claude/project-thread-1k3613` 2c6fa3d3e4 (Hemd der Leute am Oberarm); nicht auf main (Sokrates 11.12., 14:39).

Vorher im Reiter „Test“ „Bildrate“ anschalten. Der Schalter „Bodenleben“ im Reiter „Test“ unter „Welt“ schaltet reihum: an, ohne Boden, ohne Streu, ohne Krähen und Laub, aus (gilt gleich am Ort).

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 320.1 | Bau | 320 | Handy | App starten, Startbildschirm unter dem Firmenzeichen ansehen | Unter dem Firmenzeichen steht „Build 320“ | Eine andere Nummer oder 0.348.… |
| 320.2 | Kampf | 4.1 | Handy | Zeile 320.2 → „Lage herstellen“ (Probekampf Krogg); im Reiter „Test“ unter „Welt“ „Kampf messen“, 40 s nichts tippen; Bild von „Gerät zeigen“ | „alles an“ höchstens 33 ms Grafik; Zeile „ohne ferne Kulisse“ zeigt, was die Kulisse kostet; Zeile „3D in voller Auflösung“ höchstens 33 ms (dann geht 75 % zurück auf 100 %) | „alles an“ über 33 ms |
| 320.3 | Kampf | 4.3 | Handy | Wie 320.2, einen Kampf spielen, den Wald hinten ansehen, auch beim Heranzoomen eines Schlags | Ferne Bäume wie vorher, kein Rand, kein Springen | Ferne Bäume fehlen, haben einen Rand oder springen beim Zoom |
| 320.4 | Welt | Bodenleben | Handy | Zeile 320.4 → „Lage herstellen“ (Garricks Lager, Mittag); mit zwei Fingern ganz herauszoomen, 10 s stehen, „Bilder/s“ ablesen; dann im Reiter „Test“ „Bodenleben“ antippen, bis „ohne Boden“ steht, zurück, 10 s stehen, ablesen; ebenso „ohne Streu“, „ohne Krähen und Laub“, „aus“; alle fünf Zahlen in die Antwort | „an“ höchstens 1 Bild/s unter „aus“ (Build 319: 20/21 an, 22/23 aus) | „an“ 2 oder mehr Bilder/s unter „aus“ (die Zahlen dazwischen zeigen, welcher Teil kostet) |
| 320.5 | Welt | Bodenleben | Handy | Zeile 320.5 → „Lage herstellen“ (Dorf, Mittag); umsehen, auf Wegränder, Pflaster und Mauerfüße achten | Einzelne Blätter sammeln sich an Wegrändern, Mauerfüßen und in Pflasterecken, in der Wegmitte wenig; dunkles Moos am Fuß der Häuser; drei Krähen picken am Weg und fliegen auf, wenn der Held kommt | Kein Unterschied zu Build 319, Laub wie Konfetti, Moos grell, etwas leuchtet ohne Licht |
| 320.6 | Welt | W9 | Handy | Zeile 320.6 → „Lage herstellen“ (Garricks Lager, Mittag); etwa eine Minute Garrick zusehen, nicht zu nah herangehen | Garrick späht: dreht sich mit Schritten höchstens eine Vierteldrehung vom Feuer weg, schaut, dreht gemächlich zurück; dazwischen andere Ruhebewegungen | Garrick dreht sich den Rücken zu, ruckt herum oder macht immer dieselbe Bewegung (Füße rutschen nach dem Drehen: bekannter Fund 416.8) |
| 320.7 | Figuren | 2.16 | Handy | Zeile 320.7 → „Lage herstellen“ (Gasthaus vor Rowena); Rowena ansehen, auch wenn sie die Arme bewegt | Das Hemd liegt am Oberarm an, kein Ballon unter der Achsel (Falten an der Achsel bleiben) | Das Hemd bläht sich am Oberarm |
| 320.8 | Figuren | 2.16 | Handy | Zeile 320.8 → „Lage herstellen“ (Dorf vor Bram); Bram ansehen | Wie 320.7 | Wie 320.7 |
| 320.9 | Figuren | 2.16 | Handy | Zeile 320.9 → „Lage herstellen“ (Kramladen vor Thessa); Thessa ansehen | Wie 320.7 | Wie 320.7 |

## Lagen

- 320.2: probe=KROGG
- 320.3: probe=KROGG
- 320.4: ort=forest:9:10:RIGHT uhr=12:00
- 320.5: ort=village:11:7:DOWN uhr=12:00
- 320.6: ort=forest:9:10:RIGHT uhr=12:00
- 320.7: ort=inn:1:4:UP uhr=12:00
- 320.8: ort=village:18:29:RIGHT uhr=12:00
- 320.9: ort=shop:4:4:UP uhr=12:00
