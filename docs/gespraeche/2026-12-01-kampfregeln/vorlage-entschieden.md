# 2166 · Sollen die elf Widersprüche in den Kampfregeln so aufgelöst werden, wie Ruth vorschlägt?
Sokrates · 01.12., 11:05 · E Kampf · aus deinem Wort 10:35
Kurz: 11 Chefworte beißen sich (Absetzen, Rückweg, Platztausch, Stillstehen, Bogen, Blickrichtung, Täuschen, Ring, Flucht); Votum: alle nach Vorschlag, Abgeleitetes 12–26 entscheide ich.
Beim Chef, weil: neue Richtung im Spielgefühl (Kampfregeln aus Chefworten)

Geprüft an: `docs/gespraeche/2026-12-01-kampfregeln/fundliste.md` (Ruth 11:03), Stichproben Sokrates an main 11:04 (GEGNER 49, KAMPF F7 und 359, mars.gd 2096–2102 und 2528–2537)

**Frage:** Ruth hat Gegnerregeln, Kerbenregeln und Kampfregeln ganz gelesen und 26 Stellen gefunden, die keinen Sinn ergeben oder sich widersprechen. Elf davon sind deine eigenen Worte aus verschiedenen Tagen, die sich gegenseitig ausschließen oder gegen deinen Maßstab von 10:35 laufen („flüssig, wie ein vernünftiger Kampf“). Die übrigen 15 sind abgeleitet (Zahlen, Felder statt Meter, Namen, alte Verweise). Sollen die elf so aufgelöst werden?

**Votum:** „2166 A“: alle elf so, in Worten fürs Spiel:
1. Ein Gegner bleibt nach seinem Biss am Helden dran; zurück geht er nur mit Grund (getroffen, großer Schlag des Helden angesagt, Platz machen). Kein Hin und Her mehr.
2. Geht er zurück: kurz rückwärts oder schräg, längere Wege halb gedreht mit Blick zum Gegner.
3. Das gilt für den Helden genauso.
4. Platztausch nur mit Grund und nacheinander (dein Wort 17.11.), nicht jede Runde (863, 10.11.).
5. Wer wartet, darf sich ein wenig bewegen (zurechtrücken, einkreisen, zurückweichen); nur kein Herumlaufen ohne Grund.
6. Um eine Figur herumgehen ist erlaubt; verboten ist nur der unnötige Umweg.
7. Ein Gegner schaut zu seinem Ziel, nicht immer zum Helden (wichtig mit Gefährten).
8. Täuschen nur so: großer Schlag angesagt, kleiner geführt; nie ein großer ohne Ansage.
9. Mehr als zwei große Schläge in einer Runde gibt es nicht (statt „dritter ohne Ring“).
10. Fliehen kostet alle übrigen Kerben, ist also immer möglich.
11. Ein Rudel ohne Anführer flieht ab der Hälfte, angesagt; dass es im Spiel heute sofort flieht, ist ein Fehler.

Antwortform: „2166 A“, „2166 B“ oder je Nummer anders („2166 A, aber 4 B“).

**Berührt:** DESIGN-GEGNER 4–8, DESIGN-GLUT 3, 5, 12, 20, DESIGN-KAMPF F3, F7, F9; Code arena.gd (Rückweg, Umgehen), mars.gd (Platztausch 863, Rudelflucht); 1588 (läuft, nicht betroffen), 709, 2165, 1589.5.

**Begründung:** Dein Wort 10:35: „es muss halt passen, es muss flüssig ausschauen, es muss aussehen wie ein vernünftiger Kampf … Links antäuschen, rechts zuschlagen.“ Die Gruppe 1–7 erzeugt genau das Gegenteil: Gegner laufen nach jedem Biss zurück und wieder vor, gehen lange rückwärts, warten statt um jemanden herumzugehen, stehen beim Warten wie Statuen. Daher kamen die Neins im Film (R106).

**Sachverhalt:**
- 1 Absetzen gegen „bleibt im Handgemenge“ (GEGNER 49 gegen KAMPF F7 Z. 34, Chef 17.11. und 717 C).
- 2, 3 Rückweg: Gegner „kein langes Rückwärtsgehen“, Held „geht rückwärts heim“ (F7 gegen F9, 784 A).
- 4 Platztausch: jede Runde, gleichzeitig (863, 10.11.; Code mars.gd 2098) gegen „nur aus gutem Grund, nacheinander“ (17.11.).
- 5 F3 lässt Wartende stillstehen; 6 „kein Bogen“ verbietet Umgehen; 7 „Gesicht zum Helden“ falsch, wenn Gefährten mitkämpfen.
- 8 „nie unangesagt groß“ gegen Täuschen „oder umgekehrt“; 9 „jeder große Schlag hat den Ring“ gegen „höchstens zwei Ringe“; 10 „Flucht immer zur Wahl“ gegen „kostet alle 3 Kerben“; 11 Rudelflucht im Code sofort statt nach Hälfte und Ansage (mars.gd 2528–2537).

**Auswertung:**
- **A (Empfehlung):** Regeln nach Vorschlag; eine Fachkraft schreibt die drei Dateien um (nur Text, Deckel 15 $), Code-Angleichung (Rückweg, Umgehen, Platztausch, Rudelflucht) danach je als Vorgang mit Film für dich, nach dem Testbuild Kampf.
- **B:** Du gehst die elf einzeln durch (Liste oben, je Punkt A oder anders).
- **Stärkstes Gegenargument gegen A:** Elf Regeln auf einmal ändern, ohne sie im Spiel gesehen zu haben. Entkräftet: jetzt ändert sich nur der Text; jede Bewegung siehst du am Film, bevor Code auf main kommt.

**Folgerungen:** Bei A: Archiveintrag, Auftrag an Regeln (Text), 12–26 entscheide ich nach Vorschlag und trage es ein (du kannst zurückdrehen); Code-Vorgänge nach dem Testbuild Kampf. Bei B: ich lege dir die elf einzeln vor.

Antwort: 2166 A, alle elf (Chef 01.12., 11:12; Zusätze zu 1 und 5, Archiv)
