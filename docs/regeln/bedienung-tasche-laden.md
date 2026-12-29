# Bedienung: Tasche, Laden, „Weiter“ und Ladeblende

**Ort:** Diese Regeln standen bisher im Projektplan und sind am 13.12. nach `docs/regeln/` übernommen (Thread Christian; Sokrates 13.12., 22:50: „Übernimm dort den Chef-Wortlaut aus dem Plan wörtlich mit Datum, ohne etwas umzuformulieren.“). Der Wortlaut ist unverändert aus dem Plan kopiert; im Plan steht nur noch ein Verweis. Ersetzt ein späteres Chefwort einen Satz, wird der alte Satz als „ersetzt durch …“ markiert, nicht umformuliert (Chef 13.12., 21:52). Offene Fragen: `docs/regeln/offen.md`. Das BRS dazu: `docs/DESIGN-BRS.md`.

## 1. Wegwerfen, Mehrfachauswahl, Last im Laden (Chef 11.12.)

Chef 11.12., 06:30: „wenn wir noch einen Wegwerfknopf hätten … Multi-Auswahl … und dann wegwerfen … im Laden … auf einmal verkaufen“; 06:37: Last beim Kaufen und Verkaufen; 06:39: „das Gewicht fehlt auch grundsätzlich bei den Items“): Tasche und Laden „Verkaufen“ mit „Auswählen“, Kästchen, „× Wegwerfen (n)“ bzw. „Verkaufen (n) · x G“, eine Rückfrage; Vorrat einzeln wegwerfen mit Mengenwahl ab 1; Questdinge (art KEY) nie weg, Einzelstücke nicht in der Auswahl (einzeln wie bisher); Last oben im Laden, Gewicht je Gegenstand, „Last vorher → nachher“ in Rückfragen und Mengenkästen

## 2. „Weiter“ im Hauptmenü (Chef 07.12.)

(2) sofort beim Tippen: „Weiter“ leuchtet golden, die übrigen Knöpfe sind gesperrt, Überblendung in Schwarz mit Ortsname und glimmender Glut bis der Ort steht

## 3. Laden aus der Liste (Plan 4.1, Chef 10.12., 17:56)

**Erledigt (Thread Nordpol):** Chef 10.12., 17:56 im Chat „Ja, zu 1.“ (Rat Sokrates 17:56: Liste bekommt die Ladeblende mit Ortsbild); „Laden“ in den Spielständen nimmt denselben Weg wie „Weiter“ (`hauptmenue.gd` `aus_liste`, `blende_und_laden`).

## 4. Ladeblende (Plan 4.1)

Ladeblende mit Ortsbild auch bei Rückkehr nach Android-Beenden, neuem Spiel nach dem Vorspann, Niederlage und Morgen an anderem Ort; Türen: siehe unten.

Geändert Chef 26.12. (im Chat auf „Sollen beim Wechsel zu Fuß in ein anderes Gebiet die Ladebilder gezeigt werden, während Haustüren im Dorf schwarz bleiben, ja oder nein?“: „Ja, dann Haustüren nicht.“): Beim Wechsel zu Fuß in ein anderes Gebiet (Dorf, Flüsterwald, Tiefer Wald, Höhle) steht das Ladebild des Ziels mit Name und Satz, passend zur Ankunftsstelle und Tageszeit. Haustüren im Dorf (Schenke, Laden, Tempel, Haus des Ältesten) bleiben kurz schwarz. Was Haustür ist, steht in den Daten (`intro.json` `blende.dorf`, `Ortsblende.haustuer`); Test `godot/tests/ladebild_wechsel.gd`.

Geändert Chef 29.12., 15:11 (im Chat, Testbuild 335): „neuen Charakter angelegt, lande natürlich in der Schenke. So, jetzt gehe ich aus der Schenke raus, dann habe ich ewig lang ein schwarzes Bild. Dann irgendwann kommt mal der Ladebildschirm, der ist aber dann nur ganz kurz da … dass dann der Ladebildschirm kommt, der dann eine Zeit lang da ist, bis alles erledigt ist und ich dann draußen bin und nicht erst einen schwarzen Bildschirm anglotze.“ Durch eine Haustür hinaus ins Dorf steht das Ladebild des Dorfs sofort nach dem Abblenden, bis das Dorf steht. Hinein in Schenke, Laden, Tempel und Haus des Ältesten bleibt es kurz schwarz. Welcher Ort an Haustüren ein Ladebild bekommt, steht in `godot/daten/ladebild.json` `haustuer` (`Ladebild.beim_wechsel`).

## 5. Stapelpreis und Rückkauf im Laden (Entscheid Sokrates, kein Chefwort)

Entscheid Sokrates 14.12., 08:41, Bedienung, kein Chefwort: Es bleibt, wie es ist: Einzelpreis in der Liste, Rückkauf ohne Fenster (Last nur oben). Quelle der Frage: Plan, Eintrag „Wegwerfen, Mehrfachauswahl, Last im Laden“ (Thread Viktor), Abnahme Chef 11.12., 07:08.
