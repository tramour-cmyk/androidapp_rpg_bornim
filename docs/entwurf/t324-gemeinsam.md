# Testbuild · Build 324 · Prüfpunkte aus Build 322, dazu Garrick nach „Weiter“ und Leuchtfunke im Kampf
Kampf · Bruno, Anton, Ärger, Theodor · Welt · Ulrich, Dietrich · Figuren · Zeppelin, Otto · Licht · Paula · Bau · Otto · 14.12.

Gegengelesen: Testfragen im Testbuild (Chef 09.12., 19:29); nur ein Testbuild zur Zeit (Chef 10.12., 22:15); jeder Build eine neue Nummer (Chef 11.12., 07:41); Chef 14.12., 11:47: die noch offenen Testfragen aus Build 322 gehören dazu; Auftrag Sokrates 14.12., 11:48 (16 Punkte aus t322 samt Lagen und die zwei aus t323).

Testbuild aus `claude/project-thread-lbjflx`, gleicher Stand wie Build 323: main c0f03d3 (Spielcode wie Build 322) + Otto (Vorlader liest nur Bytes, c6c5b68, a1033bb) + Paula (Leuchtfunke im Kampf, 9ae5a42), zusammengeführt nur für diesen Bau. Die Zeilen 322.x sind die offenen Prüfpunkte aus Build 322 mit ihren Nummern und Lagen (Wortlaut docs/entwurf/t322-draufsicht.md); 324.1 und 324.2 sind neu.

Ein Weg: über den letzten Build installieren; am A56 im Reiter „Test“ zuerst „Bildrate“ anschalten, dann je Zeile → „Lage herstellen“. Die Draufsicht ist im Kampf die Raute links neben dem Würfel (golden = an). Bei 322.5 bis 322.7 ist eine Antwort auf eine Regelfrage gefragt, nicht nur ✓ oder ✗.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 322.1 | Bau | 2.16 | Handy | Über Build 323 installieren, App starten, Startbildschirm ansehen; danach ins Dorf | Unter dem Firmenzeichen steht „Build 324“; Leute und Held tragen sichtbare Kleidung | Andere Nummer oder 0.348.…; Kleidung oder Haut unsichtbar beim ersten Start |
| 322.2 | Kampf | 2.3 (6) | Handy | Zeile 322.2 → „Lage herstellen“ (Wölfe am Kampfort Felsen); im Kampf die Raute links neben dem Würfel antippen, ansehen, wieder antippen | Draufsicht: der Kampfplatz von oben, gedreht wie das Bild, die Reichweite des Helden als Punkte, Fels und Stamm zu erkennen; Raute golden, wenn an; aus geht es zurück ins Bild | Draufsicht falsch gedreht, Punkte fehlen oder stehen im Fels, Schalter nicht zu treffen, das ✗ verdeckt Wichtiges (bekannt: ✗ liegt über einer Ecke) |
| 322.3 | Kampf | 2.3 (6) | Handy | Wie 322.2; einen Wolf antippen, dann einen freien Platz, dann ✗; danach einen Wolf antippen und „Bestätigen“ (oder denselben Wolf ein zweites Mal); lange auf „Bestätigen“ und auf die Ziffern über den Figuren drücken | Jeder Tipp zeigt erst eine Vorschau: Kosten in Kerben, Rest, Chance, Weg, Geisterfigur, Ziel rot; erst „Bestätigen“ oder der zweite Tipp löst aus; ✗ oder ein Tipp daneben nimmt die Vorschau ohne Kosten; reicht es nicht, steht „reicht nicht“ und nichts lässt sich auslösen; die Hilfetexte passen zum neuen Ablauf | Ein Tipp löst sofort aus; Kosten stimmen nicht mit dem überein, was danach passiert; „reicht nicht“ trotzdem auslösbar; Wortlaut unklar (bitte den besseren Satz nennen) |
| 322.4 | Kampf | 4.1 | Handy | Wie 322.2 mit „Bildrate“ an; in mehreren Zügen die Draufsicht öffnen, auch gleich am Anfang eines Zugs | Kein spürbarer Ruckler beim Öffnen (am Rechner 36 ms für die Reichweite, am A56 ungemessen) | Beim ersten Öffnen je Zug hängt das Bild kurz |
| 322.5 | Kampf | offen.md 23 | Handy | Zeile 322.5 → „Lage herstellen“ (Kobolde); warten, bis ein Kobold fern stehen bleibt und lauert (Ansage); einen Platz direkt neben ihm antippen, „Bestätigen“ | Heute: wer frei zu einem Platz neben dem Lauernden geht, läuft NICHT in seinen Schlag (beim Heranrücken an einen Gegner schon). **Frage:** Soll er auch beim freien Gehen zuschlagen? Antwort „ja“ oder „nein“ | – |
| 322.6 | Kampf | offen.md 24 | Handy | Wie 322.2; erst einen Wolf antippen, den der Held in diesem Zug nicht erreicht; dann einen Platz neben genau diesem Wolf antippen | Heute: Tipp auf den Wolf = so weit heran wie möglich, Rest in Wehr, Bestätigen erlaubt; Tipp auf den Platz = gesperrt („reicht nicht“). **Frage:** Sollen beide Fälle gleich sein, und wenn ja, wie (heranrücken mit Wehr oder gesperrt)? | – |
| 322.7 | Kampf | offen.md 25 | Handy | Zeile 322.7 → „Lage herstellen“ (Wölfe in der Höhle, Lager; nur ein Ausgang); einen Platz hinten im Lager antippen, von dem kein Weg an den Wölfen vorbei hinausführt (Vermutung: dort am ehesten zu sehen, nicht ausprobiert) | Auf dem Kostenschild steht „nur per Durchbruch“. **Frage:** Wortlaut so lassen oder „Sackgasse“ (so heißt es in der Regel)? | Warnung erscheint nicht, obwohl der Platz eingeschlossen ist |
| 322.8 | Kampf | 2.3 (5) | Handy | Zeile 322.8 → „Lage herstellen“ (Wölfe am Kampfort Felsen); zwei, drei Züge spielen, einmal hinter den Fels gehen; dann „Flucht“ | Fels und Stamm stehen im Feld; Held und Wölfe laufen außen herum, nie hindurch; die Flucht läuft zu einem Rand, an dem der Wald weitergeht | Jemand läuft durch Fels oder Stamm; Flucht ins Dickicht oder auf der Stelle |
| 322.9 | Kampf | 4.4.3 | Handy | Zeile 322.9 → „Lage herstellen“ (Grimmzahn mit zwei Wölfen, Kampfort Lichtung); mehrere Runden spielen, auch wenn ein Wolf um den Helden herumläuft | Jeder Biss trifft sichtbar den Körper (oder Schild/Waffe), erst dann ruckt der Held; stürzt der Held nach hinten, sticht er sich nicht mit dem eigenen Schwert; Kampfmeldungen beim Fehlschlag nennen Ausweichen, Schild oder Waffe, nie „verfehlt“ oder „ins Leere“ | Biss in die Luft und der Held ruckt trotzdem; Klinge sticht durch den eigenen Körper; „verfehlt“ in der Meldung |
| 322.10 | Kampf | 4.1 | Handy | Wie 322.9 mit „Bildrate“ an; auf die Bisse achten | Kein Hänger beim Biss (die Rechnung des Bisses ist am Rechner von 0,4–0,9 s auf 20–75 ms gefallen, am Handy ungemessen) | Bild steht kurz, wenn ein Wolf beißt |
| 322.11 | Kampf | 4.1 | Handy | Im Reiter „Test“ unter „Welt“ „Kampf messen“ antippen, dann Zeile 322.11 → „Lage herstellen“ (Krogg in der Höhle, Halle); rund 60 s nichts tippen; Bildschirmfoto der Liste | „alles an“ unter etwa 25 ms Grafik (Build 321 vor der Änderung: 37 ms, mit 75 % 26 ms) | „alles an“ deutlich über 26 ms |
| 322.12 | Welt | O6 (509) | Handy | Zeile 322.12 → „Lage herstellen“ (Flüsterwald am Teich, Mittag); erst stehen, Teich ansehen; dann ans Ufer zum Frosch gehen; wieder ein paar Schritte weg | Bis zu drei Frösche am Ufer (atmen kaum sichtbar), bis zu zwei Libellen stehen und schießen über dem offenen Wasser; geht der Held nah heran, springt der Frosch mit Ringen ins Wasser, taucht auf, schwimmt zurück; nah schwirrt eine Libelle hörbar | Keine Libellen oder Frösche zu sehen; Frosch springt durch den Helden oder ins Gras; bekannt: Frosch und Libelle sehr klein, Beine beim Schwimmen zu weit aus dem Wasser, kein Platschen – bitte sagen, ob das stört |
| 322.13 | Welt | O6 (509) | Handy | Zeile 322.13 → „Lage herstellen“ (derselbe Teich, 23 Uhr); zuhören, langsam zum Teich gehen | Nachts rufen die Frösche im leisen Chor, je näher, desto lauter; die Libellen sind fort | Kein Chor; Libellen nachts noch da |
| 322.14 | Figuren | 2.16 | Handy | Zeile 322.14 → „Lage herstellen“ (Gasthaus vor Rowena); Rowena ansehen, auch wenn sie die Arme bewegt, nah heranzoomen | Hemd liegt am Oberarm an, kein Ballon; Achselkante ohne helle Fetzen | Helle, gezackte Fetzen an den Achseln (bekannter Fund vom Rechner) oder Ballon |
| 322.15 | Figuren | 2.16 | Handy | Zeile 322.15 → „Lage herstellen“ (Dorf vor Bram); dann zum Kramladen zu Thessa | Wie 322.14 | Wie 322.14 |
| 322.16 | Klang | 4.6 | Handy | Zeile 322.16 → „Lage herstellen“ (Dorf, Mittag), ein Stück lang hören; dann im Reiter „Test“ „Uhrzeit“ antippen, bis 23:00 steht, und bis zum nächsten Stück weiter hören; dasselbe im Wald | Tag und Nacht haben eigene Stücke; die Nachtmusik kommt erst mit dem nächsten Stück, nicht mitten im Stück (Regel DESIGN-ABNAHME „Aus dem Projektplan übernommen“ 3) | Gleiche Musik Tag und Nacht oder harter Schnitt mitten im Stück |
| 324.1 | Figuren | 2.16 | Handy | Im Flüsterwald bei Garrick am Feuer speichern (Spiel verlassen), App über „App-Info“ → „Stoppen erzwingen“ beenden, App starten, „Weiter“ | Garrick ganz zu sehen: Körper, Kapuze, Mantel, Stiefel, dazu Bogen und Köcher auf dem Rücken | Nur Bogen, Köcher oder Bart in der Luft; Garrick fehlt ganz |
| 324.2 | Licht | 4.3 | Handy | Zeile 324.2 → „Lage herstellen“ (Wald, nachts, Vorräte); in der Tasche den Leuchtfunken trinken, dann in einen Kampf gehen | Im Kampf leuchtet der Funke über dem Helden, der Held ist im Funkenlicht zu erkennen | Kein Funke im Kampf; Held im Dunkeln nicht zu erkennen |

## Lagen

- 322.2: probe=WOLVES kerben kampfort=felsen
- 322.3: probe=WOLVES kerben kampfort=felsen
- 322.4: probe=WOLVES kerben kampfort=felsen
- 322.5: probe=KOBOLDS kerben kampfort=lichtung
- 322.6: probe=WOLVES kerben kampfort=felsen
- 322.7: probe=WOLVES kerben kampfort=hoehle:lager
- 322.8: probe=WOLVES kerben kampfort=felsen
- 322.9: probe=GRIMM kerben kampfort=lichtung
- 322.10: probe=GRIMM kerben kampfort=lichtung
- 322.11: probe=KROGG kampfort=hoehle:halle
- 322.12: ort=forest:9:30:UP uhr=12:00
- 322.13: ort=forest:9:30:UP uhr=23:00
- 322.14: ort=inn:1:4:UP uhr=12:00
- 322.15: ort=village:18:29:RIGHT uhr=12:00
- 322.16: ort=village:11:7:DOWN uhr=12:00
- 324.2: ort=forest:9:9 uhr=00:30 vorraete

## Ergebnis

Chef 14.12., 20:02 („Build 324 · Ergebnis“, Wortlaut):
- 322.1 ✓
- 322.2 ✓
- 322.3 ✓
- 322.4 ✓
- 322.5 ✗ blieb nie stehen... kamen immer ale auf mich zu
- 322.6 ✗ siehe Chat
- 322.7 ✗ konnte nicht getestet werden
- 322.8 ✓
- 322.9 ✓
- 322.10 ✓
- 322.11 ✓
- 322.12 ✓
- 322.13 ✓
- 322.14 ✓
- 322.15 ✓
- 322.16 ✓
- 324.1 ✓
- 324.2 ✓
