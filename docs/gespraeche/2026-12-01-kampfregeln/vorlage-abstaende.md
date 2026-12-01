# 2166 · Sollen die Abstände im Kampf Griff, nah, mittel und fern heißen und aus Reichweite und Schrittweite der Figur folgen?
Sokrates · 01.12., 11:22 · E Kampf · aus deinem Wort 11:19
Kurz: Abstand aus 2D-Lage, Umriss, Reichweite je Angriff und Weg je Zug; Wörter wie du sie sagst: nah, mittel, fern, dazu Griff als Zustand.
Beim Chef, weil: neue Richtung im Spielgefühl (Kampfregeln)

Geprüft an: DESIGN-GEGNER.md 10–12, DESIGN-GLUT.md 41–50, DESIGN-KAMPF.md 315–319, godot/regeln/arena.gd 74–89, godot/regeln/mars.gd 219–225 und 1654, tools/sim444/werte.json 18, 226, 313–325; Archiv 17.11., 22:33; 28.11., 14:15; 29.11., 17:50; 01.12., 03:10 (Faktenblatt Hilfsagent 11:20)

**Frage:** Du hast „Millimeterpapier“ gesagt, damit Figuren mit eigenem Umriss frei zueinander stehen und sich mit ihrem Angriff erreichen. Das ist so gebaut. Offen ist, was „nah“, „mittel“, „fern“ genau heißt. Die Regeltexte sagen heute nah, fern, weit; du sagst nah, mittel, fern. Dazu fehlen im Spiel drei Dinge: Gegner haben keine eigene Reichweite (arena.gd 75: 0), es gibt keine Schussweite (werte.json 318: null, also nie „weit“), und der Weg je Zug steht nur in Feldern (werte.json 18). Wie sollen die Abstände festgelegt werden?

**Votum:** „Abstände A“ (nach Gutachten 11:30, ersetzt Votum 11:22):
1. Gemessen wird immer aus Sicht der Figur, die am Zug ist. Der Wolf kann für den Helden „mittel“ sein und der Held für den Wolf „nah“.
2. **Nah:** mein Nahangriff reicht. Wer die längere Waffe hat, erreicht den anderen zuerst.
3. **Mittel:** Weg und Schlag gehen noch in diesem Zug. Ein schneller Wolf hat mehr „mittel“ als ein Untoter.
4. **Fern:** alles darüber; hier wirken Bogen und Zauber bis zu ihrer Schussweite. Fliehen heißt, den Rand der Arena erreichen.
5. **Gebunden:** ein Zustand statt eines Abstands. Griff, Netz, festgesaugter Egel und Liegen wirken gleich: kein Weg, bis man sich löst.
6. Der Weg zählt in Schritten fester Länge. So bleiben Kerben ganze Zahlen, und der Wachschuss löst je Schritt aus. Das Wort „Feld“ fällt weg.
7. Waffenlängen heißen kurz, normal, lang; „mittel“ ist nur noch ein Abstand.
8. Lange Tiere (Wolf, Krogg) rechnen mit ihrer echten Form, nicht mit einem Kreis.
9. Am Handy: beim Planen zwei Ringe am Boden um den Helden („Schlag reicht“, „Weg und Schlag reichen“), beim Antippen eines Gegners sein Ring; Bild dazu legen wir dir vor.
Zahlen (Schrittlänge, Reichweiten, Schussweiten) kommen aus Messung und Rechnung 444; Film vor main.

**Berührt:** 2166 Schritt 2 (Text, wartet darauf), DESIGN-GEGNER 1, DESIGN-GLUT 3 und 20, DESIGN-KAMPF 319, LISTE-GLOSSAR; Code danach: arena.gd (Gegnerreichweite, Schussweite), werte.json (Reichweite je Angriff, Weg je Zug), glut2.py und kerbe.gd (Stufen); 1589.2 (offene Frage Gegnerreichweite).

**Begründung:** Chef 11:19: „die Objekte auf dem 2D-Feld müssen halt sich zueinander positionieren können. Dadurch haben die eigenen Umriss und eine eigene Form. Und dann erreichen die sich auch mit ihrem Angriff“. Chef 29.11., 17:50: „Es gibt nur nah, mittel und fern.“ „Mittel = in einem Zug erreichbar“ nimmt dein Wort auf „je nachdem wie schnell man ist, kann man halt mehrere Felder überwinden“ (11:14).

**Sachverhalt:**
- Lage und Umriss je Figur gebaut (arena.gd 49–89); Nahreichweite Gruppe 0,75, Gegner 0 (arena.gd 74–75).
- Schussweite null, also kein „weit“ (werte.json 318); Reichweite je Angriff fehlt (werte.json 314, Frage 1589.2).
- Weg je Zug: schnell 2, normal 1, langsam 0 Felder (werte.json 18), keine Länge.
- Griff gebaut: mars.gd 219, 1654; werte.json 226.
- Kerben und Rechnung (kerbe.gd 17–19, glut2.py) rechnen mit Stufen 0, 1, 2.

**Auswertung:**
- **A (Empfehlung):** wie oben (Gutachten `gespraeche/2026-12-01-kampfregeln/gutachten-abstaende.md`); Text in 2166 Schritt 2, Zahlen danach als eigener Vorgang aus Messung und 444, Film vor main.
- **B:** Regeltexte bleiben bei nah, fern, weit mit festen Stufen; nur „Feld“ wird „Abstandsstufe“.
- **Stärkstes Gegenargument gegen A:** das Wort über dem Gegner kann wechseln, ohne dass sich jemand bewegt (etwa wenn ein Netz den Helden langsamer macht), und Ringe bringen Unruhe ins Hochformat. Entkräftet: der Wechsel ist ehrliche Information, und die Ringe erscheinen nur beim Planen.

**Folgerungen:** Bei A: Archiv, 2166 Schritt 2 schreibt es so; neuer Vorgang „Reichweiten und Weg je Zug messen“ nach dem Testbuild Kampf. Bei B: 2166 Schritt 2 wie bisher.

Antwort: Abstände A (Chef 01.12., 11:42: „Ja, und dann folge ich jetzt dem Votum.“)
