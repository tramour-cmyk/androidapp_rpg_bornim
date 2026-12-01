# Tagesbericht

Ein Bericht am Morgen (448, Chef 01.11., 11:09: „448 mach es so“), ersetzt den Stand zum Marktstart und das Dashboard. Die zehn Zeilen und die Tabelle je Rolle zählt `tools/tagesbericht.py`; Roadmap, Wer hinkt und Prioritäten schreibt Perikles. Täglich 7:30 (Sa, So 9:30); fehlt er um 10 Uhr (Sa, So 12 Uhr), meldet Ford.

## Zehn Zeilen

<!-- zahlen -->
**Stand 01.12., 07:37** (Werkzeug `tools/tagesbericht.py`)

| # | Kennzahl | heute | Bemerkung |
|---|---|---|---|
| 1 | Stufe | **Stufe 1 Kern spielbar**: 2 von 4 abgenommen, 2 gebaut, 0 in Arbeit | 41 Punkte in 6 Stufen: 3 abgenommen, 2 gebaut, 7 in Arbeit, 29 offen |
| 2 | Seit gestern | abgenommen **0**, gebaut **0**, von dir zurück **0** | Vorgänge erledigt 24 h / 7 Tage: 0 / 172, davon Spiel (Entwicklung, Gestaltung, Texte, Design) 0 / 30; neu 58 / 147 |
| 3 | Wo stehen wir | Oben in deiner Reihenfolge steht seit 30.11., 22:27 der Arena-Kampf mit Kerben vor allem anderen, nachts zwei Fachkräfte (Sokrates steuert, dein Wort 01.12., 06:02); seit dem letzten Bericht (30.11., 07:37) hast du 2071 (Arena, 11:58), 2125 (Held am Brunnen, 16:52), … (ganz unter „Eingaben“) | Themenblock oben, seit gestern abgenommen, als Nächstes (Routine Tagesbericht) |
| 4 | Wartet auf dich | nichts | ältestes: –; [Chefsache](chefsache/README.md) |
| 5 | Builds | Änderungen warten auf deinen Test: **0** (Tom 0, Jerry 0); wie wirksam die Läufe sind: Zeile 10 | bei dir zum Testen: kein Build; ein Build nimmt alle fertigen Zweige (317) |
| 6 | Fehler | **7** offen, davon 2 älter als drei Tage | offene Vorgänge des Spiels mit Fehler oder Befund im Titel, dazu jeder mit Build-Nummer (D55.3) |
| 7 | Geld | Woche unbekannt; gestern 659 $ Rechenwert, Spiel 56 %; **Bitte Bild der Nutzung** (Anteil der Woche in Prozent; solange die Niederlassung ruht, nur vom Account Max) | Rechenwert = Listenpreis der Sitzungen, kein echtes Geld (Abo pauschal) |
| 8 | Von dir zuerst gefunden | 2147 (Figurpunkte in der Arena), 30.11., 22:06: dein Hinweis „Vielleicht solltest du dir das Dokument mal durchlesen“; danach gilt „nah“ wieder nach DESIGN-GEGNER.md statt der neuen Festlegung von 21:47 (Vorgangsarchiv 30.11., 22:10); sonst kein neuer Fund am Spiel seit 07:37 (Vorgangsliste 01.12., 07:32). | Woche, zählt Diogenes montags |
| 9 | Größtes Risiko | die Kerbenrechnung weicht schon vor 2152 (Kerben auf die Arena) von glut2.py ab (52 Abweichungen am Startstand, Sieg über 3 Punkte in 11–12 von 192 Zellen); erst 2157 (glut2.py nachziehen, Deckel 15 $) zieht die Regeln nach, und verfehlt die Rechnung die Ziele der Stufe 0, kommt der Testbuild Kampf mit einem Befund zu dir statt fertig (Vorgang … (ganz unter „Eingaben“) |  |
| 10 | Läufe | 24 h **97 % grün** (840 von 863), **197 min in roten Läufen** (8 % der Laufzeit), **– Läufe je erledigtem Spielvorgang** (weiter unter der Tabelle) | alle Bau- und Testläufe ohne abgebrochene; je Spielvorgang = Läufe geteilt durch erledigte oder abgenommene Vorgänge des Spiels, ohne verworfene (1659) |
| 11 | Fristen | Testbitten über 5 Tage **0**; Fragen an dich ohne Antwort **0**; Vorgänge ohne Auftrag über 1 Tag **312** (26.1, 30, 39, 41.2, 45 …); unter „Unveröffentlicht“ **151** Einträge; letztes Release v0.1.867 vor **44 Tagen** | Testbitte 5 Tage (A13), Vorgang ohne Auftrag 1 Tag (A3, erst nach der Umstellung), Frage an dich ohne Frist (L-O16); Release nur auf dein Wort |
| 12 | Ausführlich | [Abnahmeliste und Stand](PROJEKTPLAN.md) |  |

- Zeile 10 (Läufe), weiter: 7 Tage 94 % grün (1176 von 1249), 728 min in roten Läufen (6 % der Laufzeit), 41,6 Läufe je erledigtem Spielvorgang; rot 24 h nach Team: sonstige 23; Buildzweige 24 h: **1 grün, 0 rot, 0 abgebrochen** (0 min Bauzeit verloren); rote Tests 48 h: dreh_2065 7×, dreh_1072 7×, wolf_mess_438 6×, reihe_1305 6×, wege_15894 3×, biss_2071 3×; APK-Läufe 24 h: **22**, Ø **30 min** (min 4, max 78), vorgerendert **20 von 22** (Ø 26 min, mit Neubau 68 min)

| Rolle | offen | davon Muss | startbar | erledigt 24 h | erledigt 7 Tage |
|---|---|---|---|---|---|
| Tom | 0 | 0 | 0 | 0 | 0 |
| Jerry | 0 | 0 | 0 | 0 | 0 |
| Homer | 0 | 0 | 0 | 0 | 0 |
| Sokrates | 0 | 0 | 0 | 0 | 0 |
| Perikles | 0 | 0 | 0 | 0 | 0 |
| Diogenes | 0 | 0 | 0 | 0 | 0 |
<!-- /zahlen -->

## Roadmap (447, von dir gebilligt 01.11. mit Stufe „Alle Systeme angelegt“; ohne Datum; jede Stufe ein Build, den du spielst; Stand 21.11., 20:37; seit 19.11. unverändert, weil das Spiel stand)

| Stufe | Was du spielen kannst | Punkte | Stand |
|---|---|---|---|
| **1 Kern spielbar** | Erschaffung nach dem BRS, Dorf und Wald, Kampf nach neuem Rechenmodell, Fertigkeiten durch Tun, Heldenstufe | 4 | 1.1 und 1.4 abgenommen (720, 09.11., 14:49); 1.2 Fertigkeiten gebaut (471 in t274 bestanden); 1.3 gebaut |
| **2 Kapitel 1 durchspielbar** | alle Orte bis Blutzahnhöhle, alle Quests, Bosse, Schleichen, Spähen, Rasten, je Herkunft eine Handlung | 17 | 2.14 abgenommen; 2.13, 2.15, 2.16 als Teilhaken gebilligt (1375); Builds 298, 299, 300 gestern getestet und freigegeben (298 um 14:42, 299 um 16:22, 300 heute 07:24 ohne den Wolfsbiss 760); kein Build bei dir |
| **3 Alle Systeme angelegt** | Lehrmeister, Meisterschaften, Ruf, Herstellen und Sammeln, Abnutzung, Tiere beruhigen, Chronik, Gegenstandskatalog | 8 | Gegenstandskatalog: Waffenstaffel am Helden gebaut (458.3), Langwaffen kürzer (1621, heute 07:37 A); Figurenkatalog Teil A gebilligt (649.2), Teil B ruht mit dem Kampf; Rest offen |
| **4 Kapitel 1 fertig** | Aussehen, Musik und Klang je Ort, Englisch, keine SRD-Namen, keine offenen Fehler | 10 | in Arbeit (unten); 4.8 keine SRD-Namen in Arbeit (870) |
| **5 marktreif** | Kapitel 1 im Play Store | 1 | Vorlauf: Firmennummer für das Play-Konto (D-U-N-S) beantragt, Umstellung des Kontos Wiedervorlage 24.11. (142.4); AAB des Godot-Builds ruht bis „Kampf passt“ (622) |
| **6 SRD im Code abgelöst** | nach dem Marktstart, für dich unsichtbar | 1 | – |

- **Kampf (Block 2):** die Ruhe bis heute 20:00 (dein Wort 17.11., 1605) ist abgelaufen, aber seit 20:06 gilt dein neues Wort „nur fertigmachen, dann Werkzeuge“; das neue Kampfsystem (1589) beginnt erst danach.
- **Stufe 2:** Build 300 liegt seit 19.11., 08:14 auf `main`, ohne den Wolfsbiss 760 (1724). Garrick (1535) ist bei Tom gebaut, das Bild steht aus; dafür hast du heute 20:31 einen Lauf freigegeben.
- **Stufe 3 und 4:** kein neuer Stand seit 19.11.; Thessas Spangen (1653) und Rowenas Schürze (1654) hast du am 19.11. gebilligt.

## Wer hinkt (21.11., 20:37)

- **Das Spiel stand seit 19.11., 08:30** (dein Wort: Stillstand bis Sa 20:00 nach dem Griff 1694, Guthaben aufgebraucht): kein Build, kein Spielcode. Build 300 liegt seit 19.11., 08:14 auf `main`, ohne den Wolfsbiss 760 (1724). Die Zeit ging in den Umbau zum Büro (1727) mit Sokrates.
- **Fehler 341 (Altbestand):** im Lehrenbuch R39–R42 (24.11., Sokrates); Wortlaut in Git.
- **Pflege:** die Vorratsprüfung zeigt 36 Funde, alle bei anderen Besitzern: meist mögliche Doppelungen unter den Systemvorgängen von Sokrates, dazu Toms Zweig 431 (Ausrüstung), der ganz in `main` steckt und mit 125,77 $ als festgefahren gilt. Die Besitzer räumen beim Übergeben auf.
- **Vollzug fehlt** zu vier Entscheiden, darunter der Wolfsbiss 760 (Stichtag heute 20:00); melden muss der Empfehler Sokrates.

## Wo du Prioritäten setzen kannst (21.11., 20:37)

1. **Wann wieder Spielarbeit?** Seit 20:06 gilt dein Wort: Tom nur Garrick (1535), Jerry nur das Build-Werkzeug (1765), Spike nur die Büro-Werkzeuge (1727), sonst nichts. Sag, ob die Teams am Montag mit dem neuen Kampfsystem (1589) anfangen oder erst nach dem Falltest des Büros.
2. **Blender-Probe** an deinem PC (1709, Garricks Flanke) steht für morgen, So 22.11.; gilt der Termin?

*Stärkstes Gegenargument zu 1:* Spielarbeit vor dem fertigen Büro verbraucht Guthaben in den alten Abläufen. *Wie es zu entkräften ist:* die Teams fangen nur das Kampfsystem an, das ohnehin ganz neu gebaut wird. Entscheiden kannst nur du.

## Wie das Projekt aufgebaut ist

- **Spiel:** Godot-Fassung (Ordner `godot/`), Regeln nach dem Bornimer Rollenspielsystem, BRS (`DESIGN-BRS.md`); alte Kotlin-Fassung ruht.
- **Leute:** Chef entscheidet und testet; Sokrates (Stab), Homer (Story), Perikles (Abläufe, dieser Bericht), Diogenes (Prüfer), Ford (startet Sitzungen); Tom und Jerry bauen, Spike und Tuffy helfen ihnen.
- **Ablauf:** jede Aufgabe ein Vorgang mit Nummer im Vorrat ihres Besitzers; was dich braucht, liegt in der Chefsache; Code kommt erst nach deinem Test auf `main`.

## Eingaben

Von Hand (Tagesbericht-Routine, 448), das Werkzeug übernimmt sie in die Zeilen 3, 8, 9.

- Wo stehen wir: Oben in deiner Reihenfolge steht seit 30.11., 22:27 der Arena-Kampf mit Kerben vor allem anderen, nachts zwei Fachkräfte (Sokrates steuert, dein Wort 01.12., 06:02); seit dem letzten Bericht (30.11., 07:37) hast du 2071 (Arena, 11:58), 2125 (Held am Brunnen, 16:52), 2127 (Fackelstiel, 16:54) und 2086 (Leute schneller, 20:17) per 👍 auf `main` genommen, dazu 2045 (Kutte), 1694 (Griff), 709 (Treffpunkt) und 1720 (Vordergrund) je mit A gebilligt und 2126 (Umhang) bis nach der Reihe ruhen lassen (05:41); als Nächstes 2065 (Prüfer-Ja 06:37, Testbitte an dich), dann 1588 (Wolf dreht zum Ziel), 2157 (glut2.py nachziehen) und der Testbuild Kampf (Vorgangsarchiv 30.11./01.12.; 2065-Ü21).
- Von dir zuerst gefunden: 2147 (Figurpunkte in der Arena), 30.11., 22:06: dein Hinweis „Vielleicht solltest du dir das Dokument mal durchlesen“; danach gilt „nah“ wieder nach DESIGN-GEGNER.md statt der neuen Festlegung von 21:47 (Vorgangsarchiv 30.11., 22:10); sonst kein neuer Fund am Spiel seit 07:37 (Vorgangsliste 01.12., 07:32).
- Größtes Risiko: die Kerbenrechnung weicht schon vor 2152 (Kerben auf die Arena) von glut2.py ab (52 Abweichungen am Startstand, Sieg über 3 Punkte in 11–12 von 192 Zellen); erst 2157 (glut2.py nachziehen, Deckel 15 $) zieht die Regeln nach, und verfehlt die Rechnung die Ziele der Stufe 0, kommt der Testbuild Kampf mit einem Befund zu dir statt fertig (Vorgang 2156 (Ursache Kerbenrechnung); Vorgangsarchiv 01.12., 06:25).
- Fehlt (01.12., 07:36): Zeile 7 Woche, weil kein Bild der Nutzung vorliegt; Zeile 2 zählt erledigt 24 h 0 und abgenommen 0, obwohl z. B. 2148, 2150, 2151, 2155 erledigt sind und du 2071, 2125, 2127, 2086 gebilligt hast, bekannt als 2016 und 2069; darum auch Zeile 10 „Läufe je Spielvorgang –“.
