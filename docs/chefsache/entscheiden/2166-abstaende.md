# 2166 · Sollen die Abstände im Kampf Griff, nah, mittel und fern heißen und aus Reichweite und Schrittweite der Figur folgen?
Sokrates · 01.12., 11:22 · E Kampf · aus deinem Wort 11:19
Kurz: Abstand aus 2D-Lage, Umriss, Reichweite je Angriff und Weg je Zug; Wörter wie du sie sagst: nah, mittel, fern, dazu Griff als Zustand.
Beim Chef, weil: neue Richtung im Spielgefühl (Kampfregeln)

Geprüft an: DESIGN-GEGNER.md 10–12, DESIGN-GLUT.md 41–50, DESIGN-KAMPF.md 315–319, godot/regeln/arena.gd 74–89, godot/regeln/mars.gd 219–225 und 1654, tools/sim444/werte.json 18, 226, 313–325; Archiv 17.11., 22:33; 28.11., 14:15; 29.11., 17:50; 01.12., 03:10 (Faktenblatt Hilfsagent 11:20)

**Frage:** Du hast „Millimeterpapier“ gesagt, damit Figuren mit eigenem Umriss frei zueinander stehen und sich mit ihrem Angriff erreichen. Das ist so gebaut. Offen ist, was „nah“, „mittel“, „fern“ genau heißt. Die Regeltexte sagen heute nah, fern, weit; du sagst nah, mittel, fern. Dazu fehlen im Spiel drei Dinge: Gegner haben keine eigene Reichweite (arena.gd 75: 0), es gibt keine Schussweite (werte.json 318: null, also nie „weit“), und der Weg je Zug steht nur in Feldern (werte.json 18). Wie sollen die Abstände festgelegt werden?

**Votum:** „Abstände A“:
1. **Griff** (Körper an Körper): kein Abstand, sondern ein Zustand aus „nah“. Gebaut ist er schon (Handlung Griff, Faustkampf ab 25: Gegriffener kann nicht weg).
2. **Nah:** Mein Angriff erreicht ihn oder seiner mich. Jeder Angriff bekommt seine Reichweite: Faust kurz, Schwert mittel, Speer und vorgestreckter Wolfsbiss lang. Wer die längere Waffe hat, ist zuerst „nah“.
3. **Mittel:** nicht nah, aber in einem Zug heranzukommen. Das hängt von der Figur ab: Ein Wolf hat mehr „mittel“ als ein Untoter. Wurf, Bogen und Zauber wirken gut.
4. **Fern:** mehr als ein Zug weg. Nur Bogen und Zauber mit Reichweite; noch weiter heißt fliehen.
5. „Feld“ verschwindet aus den Regeln; gerechnet wird in der 2D-Lage. Zahlen (Reichweiten, Weg je Zug, Schussweite) kommen aus Messung an den Modellen und der Rechnung 444, nicht geschätzt.

**Berührt:** 2166 Schritt 2 (Text, wartet darauf), DESIGN-GEGNER 1, DESIGN-GLUT 3 und 20, DESIGN-KAMPF 319, LISTE-GLOSSAR; Code danach: arena.gd (Gegnerreichweite, Schussweite), werte.json (Reichweite je Angriff, Weg je Zug), glut2.py und kerbe.gd (Stufen); 1589.2 (offene Frage Gegnerreichweite).

**Begründung:** Chef 11:19: „die Objekte auf dem 2D-Feld müssen halt sich zueinander positionieren können. Dadurch haben die eigenen Umriss und eine eigene Form. Und dann erreichen die sich auch mit ihrem Angriff“. Chef 29.11., 17:50: „Es gibt nur nah, mittel und fern.“ „Mittel = in einem Zug erreichbar“ nimmt dein Wort auf „je nachdem wie schnell man ist, kann man halt mehrere Felder überwinden“ (11:14).

**Sachverhalt:**
- Lage und Umriss je Figur gebaut (arena.gd 49–89); Nahreichweite Gruppe 0,75, Gegner 0 (arena.gd 74–75).
- Schussweite null, also kein „weit“ (werte.json 318); Reichweite je Angriff fehlt (werte.json 314, Frage 1589.2).
- Weg je Zug: schnell 2, normal 1, langsam 0 Felder (werte.json 18), keine Länge.
- Griff gebaut: mars.gd 219, 1654; werte.json 226.
- Kerben und Rechnung (kerbe.gd 17–19, glut2.py) rechnen mit Stufen 0, 1, 2.

**Auswertung:**
- **A (Empfehlung):** Griff, nah, mittel, fern wie oben; Text in 2166 Schritt 2, Zahlen danach als eigener Vorgang aus Messung und 444, Film vor main.
- **B:** Regeltexte bleiben bei nah, fern, weit mit festen Stufen; nur „Feld“ wird „Abstandsstufe“.
- **Stärkstes Gegenargument gegen A:** „mittel“ je Figur verschieden ist schwerer zu lesen als feste Stufen. Entkräftet: der Spieler sieht nur das Wort über dem Gegner; das Spiel rechnet es aus, und genau so fühlt sich ein schneller Wolf richtig an.

**Folgerungen:** Bei A: Archiv, 2166 Schritt 2 schreibt es so; neuer Vorgang „Reichweiten und Weg je Zug messen“ nach dem Testbuild Kampf. Bei B: 2166 Schritt 2 wie bisher.

Antwort: …
