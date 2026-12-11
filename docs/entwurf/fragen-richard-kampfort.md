# Testfragen Kampfort Wald (Richard, 11.12.) – für den nächsten gemeinsamen Build

Stand: Zweig claude/project-thread-11qspd ab 7db6ada619 (Kegellicht aus, 3D 75 % im Waldkampf; Sokrates 11.12., 11:03, nach Chef 11:02 „dann folge ich deinem Rat“).
In die Prüfliste des Builds übernehmen, Nummern nach dem Build. Vorher im Reiter „Test“ „Bildrate“ anschalten.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| .1 | Kampf | 4.1 | Handy | Lage → „Lage herstellen“ (Probekampf Krogg); einen Kampf spielen, Bildrate im Kampf ablesen | Im Kampf etwa 30 Bilder/s, kein Ruckeln (Build 318: 22) | Deutlich unter 30 Bilder/s oder es ruckelt |
| .2 | Kampf | 4.1 | Handy | Wie .1, vorher im Reiter „Test“ unter „Welt“ „Kampf messen“ antippen, dann rund 40 s nichts tippen; Bild von „Gerät zeigen“ | Zeile „alles an“ höchstens 33 ms Grafik; Zeile „3D in voller Auflösung“ zeigt, ob es auch mit 100 % reicht (dann zurück auf 100 %) | „alles an“ über 40 ms (die Zeilen zum Laub sagen dann, woran es liegt) |
| .3 | Kampf | 4.3 | Handy | Wie .1, den Kampfort ansehen | Bild wie in 318, nur etwas weicher; Schrift scharf | Bild verwaschen oder Linien flimmern |

## Lagen

- .1: probe=KROGG
- .2: probe=KROGG
- .3: probe=KROGG

## Nachtrag 11.12., 13:40: ferne Kulisse (Stand ab Commit dieses Nachtrags)

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| .4 | Kampf | 4.1 | Handy | Lage probe=KROGG; im Reiter „Test“ unter „Welt“ „Kampf messen“, 40 s nichts tippen; Bild von „Gerät zeigen“ | „alles an“ höchstens 33 ms Grafik; Zeile „3D in voller Auflösung“ höchstens 33 ms (dann geht 75 % zurück auf 100 %) | „alles an“ über 33 ms |
| .5 | Kampf | 4.3 | Handy | Wie .4, den Wald hinten ansehen, auch beim Heranzoomen eines Schlags | Ferne Bäume wie vorher, kein Rand, kein Springen | Ferne Bäume fehlen, haben einen Rand oder springen beim Zoom |
