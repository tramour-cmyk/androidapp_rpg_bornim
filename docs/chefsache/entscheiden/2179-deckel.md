# 2179 · Darf Nora mit neuem Deckel 5 $ die kleinen Drehungen und die Ratte beheben und den Film drehen?
Sokrates · 02.12., 22:09 · E Kampf · Deckel 4 $ erreicht (Nora 22:07)
Kurz: Drehschritte laufen jetzt ganz; ein neuer Testfehler (Ratte läuft weg) hält, Deckel ist erreicht.
Beim Chef, weil: Geld

Geprüft an: [Zweig claude/karin-2179-blick](https://github.com/tramour-cmyk/androidapp_rpg_bornim/tree/claude/karin-2179-blick) an eeb124a463

**Frage:** Nora hat die Ursache der Drehung auf der Stelle gefunden und behoben (die Drehschritte brachen nach 0,3–0,4 s ab, jetzt laufen sie ganz). Dabei ist ein Test neu rot geworden (eine Ratte läuft im Wegetest vom Helden weg). Ihr Deckel von 4 $ ist erreicht. Darf sie mit neuem Deckel 3 $ diesen Fehler beheben und dann den Film alt/neu drehen?

**Votum:** „2179 A“: neuer Deckel 5 $: auch Drehungen unter 25° mit Schritten, Ratte beheben, Film an dich.

**Berührt:** 2179 (Held und Gefährten richten sich im Kampf); 2199 (Drehen nur mit Schritten) wartet darauf.

**Begründung:** Dein Wort 21:37: „grundsätzlich muss es so sein. Drehen mit Schritten.“ Die Ursache ist belegt, der Rest ist ein einzelner Testfehler.

**Sachverhalt:**
- Probekämpfe blick_2179: 20 Kämpfe, 192 Wenden, 0 abgebrochen, 0 Bilder über 20° Drehung (Nora 22:07).
- Logiktest mit Kaufmodellen 201 gut, 2 rot: wolf_mess_438 (bekannt, auch auf main rot) und wege_15894 neu (Ratte „rückt −93° vom Helden weg“); mit dem Stand davor 0 Fehler.
- Noch nicht gebaut (Nora 22:08): Drehungen unter 25° laufen weiter ohne Schritte.
- 2179 kostet bisher 35,05 $.

**Auswertung:**
- **A (Empfehlung):** 5 $, Nora baut die kleinen Drehungen mit Schritten, stellt den Rattenfehler nach und behebt ihn, Logiktest mit und ohne Kaufmodelle, Film alt/neu.
- **B:** anhalten; 2179 bleibt auf dem Zweig, 2199 wartet weiter.
- **Stärkstes Gegenargument gegen A:** 2179 hat schon 35 $ gekostet. Entkräftet: Die Drehung ist gelöst und belegt; ohne A bleibt dein Grundsatz unerfüllt, und 2199 baut auf denselben Stellen.

**Folgerungen:** A: Nora weiter, Film an dich. B: Nora übergibt, Disponent archiviert.

## Abgleich

- `vorgang.py lehre suche Deckel 2179`: keine Treffer.
- Archiv deckel 2179: „2179 steckt fest, erstes: nachbessern“ (18:12, Deckel 5 $), „2179 nein: Drehung mit Schritten“ (21:33, Deckel 4 $), „2179: neue Drehung zu Kampfbeginn erst an den Chef“ (21:02), „1694 A: Rest mit Fable“, „1720 A, Nebel-Lösung ein Versuch“, „2180 bauen, Deckel 20 $“ (andere Vorgänge); nichts Abgelöstes.

Antwort: …
